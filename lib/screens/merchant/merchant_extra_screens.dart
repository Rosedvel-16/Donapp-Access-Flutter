import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../data/mock_data.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/reservation_dialogs.dart';

class MerchantReservationsScreen extends StatelessWidget {
  const MerchantReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final reservas = AppState.instance.reservasComerciante
            .where((r) => r.estado != ReservaEstado.cancelada)
            .toList();

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Text(
                    'Reservas del Negocio',
                    style: TextStyle(color: AppColors.primaryFixed, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: OutlinedButton.icon(
                    onPressed: () => _showEscanearQr(context),
                    icon: const Icon(Icons.qr_code_scanner, color: AppColors.primaryFixed),
                    label: const Text('Escanear QR de reserva (demo)', style: TextStyle(color: AppColors.primaryFixed)),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primaryFixed)),
                  ),
                ),
                Expanded(
                  child: reservas.isEmpty
                      ? const Center(
                          child: Text(
                            'No hay reservas pendientes.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 16, bottom: 20),
                          itemCount: reservas.length,
                          itemBuilder: (_, i) => _ReservaComercianteCard(reserva: reservas[i]),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showEscanearQr(BuildContext context) async {
    final reservasActivas = AppState.instance.reservasComerciante
        .where((r) => r.estado == ReservaEstado.activa)
        .toList();
    if (reservasActivas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay reservas activas para escanear')),
      );
      return;
    }

    final id = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bg,
        title: const Text('Simular escaneo QR'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: reservasActivas
              .map(
                (r) => ListTile(
                  title: Text(r.productoNombre, style: const TextStyle(color: AppColors.textPrimary)),
                  subtitle: Text(r.clienteNombre, style: const TextStyle(color: AppColors.textSecondary)),
                  onTap: () => Navigator.pop(ctx, r.id),
                ),
              )
              .toList(),
        ),
      ),
    );

    if (id == null || !context.mounted) return;
    final reserva = reservasActivas.firstWhere((r) => r.id == id);
    final ok = await showConfirmarEntregaDialog(context, reserva);
    if (ok == true && context.mounted) {
      AppState.instance.marcarReservaEntregada(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entrega confirmada exitosamente')),
      );
    }
  }
}

class _ReservaComercianteCard extends StatefulWidget {
  const _ReservaComercianteCard({required this.reserva});
  final Reserva reserva;

  @override
  State<_ReservaComercianteCard> createState() => _ReservaComercianteCardState();
}

class _ReservaComercianteCardState extends State<_ReservaComercianteCard> {
  Timer? _timer;
  late Reserva _reserva;

  @override
  void initState() {
    super.initState();
    _reserva = widget.reserva;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final updated = AppState.instance.reservas.firstWhere(
        (r) => r.id == _reserva.id,
        orElse: () => _reserva,
      );
      setState(() => _reserva = updated);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _entregar() async {
    final ok = await showConfirmarEntregaDialog(context, _reserva);
    if (ok == true && mounted) {
      AppState.instance.marcarReservaEntregada(_reserva.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entrega confirmada')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final restante = _reserva.tiempoRestante;
    final timerText = _reserva.estado == ReservaEstado.activa
        ? formatReservaTimer(restante)
        : _reserva.estadoLabel;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _reserva.productoNombre,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Text(_reserva.estadoLabel, style: const TextStyle(color: AppColors.primaryFixed, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Cliente: ${_reserva.clienteNombre}', style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(timerText, style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
              const Spacer(),
              if (_reserva.estado == ReservaEstado.activa)
                ElevatedButton(
                  onPressed: _entregar,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryFixed, foregroundColor: AppColors.bg),
                  child: const Text('Entregar'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: _reserva.progresoTiempo,
            color: AppColors.primaryFixed,
            backgroundColor: AppColors.surfaceVariant,
          ),
        ],
      ),
    );
  }
}

class EditStoreScreen extends StatefulWidget {
  const EditStoreScreen({super.key});

  @override
  State<EditStoreScreen> createState() => _EditStoreScreenState();
}

class _EditStoreScreenState extends State<EditStoreScreen> {
  late final TextEditingController _nombre;
  late final TextEditingController _horario;
  late final TextEditingController _direccion;
  late final TextEditingController _referencia;
  LatLng _mapCenter = LatLng(MockData.trujilloLat, MockData.trujilloLng);

  @override
  void initState() {
    super.initState();
    final s = AuthService.instance.session!;
    _nombre = TextEditingController(text: s.nombreTienda);
    _horario = TextEditingController(text: s.horarioTienda);
    _direccion = TextEditingController(text: s.direccionTienda);
    _referencia = TextEditingController(text: s.referenciaTienda);
    final tienda = AppState.instance.tiendas.firstWhere(
      (t) => t.id == 't2',
      orElse: () => AppState.instance.tiendas.first,
    );
    _mapCenter = LatLng(tienda.lat, tienda.lng);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _horario.dispose();
    _direccion.dispose();
    _referencia.dispose();
    super.dispose();
  }

  void _guardar() {
    AppState.instance.updateTienda(
      't2',
      nombre: _nombre.text.trim(),
      direccion: _direccion.text.trim(),
      horario: _horario.text.trim(),
      referencia: _referencia.text.trim(),
      lat: _mapCenter.latitude,
      lng: _mapCenter.longitude,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tienda actualizada')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const DonappBackButton(),
        title: const Text('Editar Tienda'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Imagen de referencia', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_photo_alternate_outlined, color: AppColors.primaryFixed, size: 40),
                  TextButton(onPressed: () {}, child: const Text('Subir Foto (demo)')),
                ],
              ),
            ),
            const SizedBox(height: 16),
            DonappTextField(label: 'Nombre de la Tienda', controller: _nombre),
            const SizedBox(height: 12),
            DonappTextField(label: 'Horario (Ej: 08:00 - 18:00)', controller: _horario),
            const SizedBox(height: 12),
            DonappTextField(label: 'Dirección', controller: _direccion),
            const SizedBox(height: 12),
            DonappTextField(label: 'Referencia (Ej: Frente al parque)', controller: _referencia),
            const SizedBox(height: 16),
            const Text('Ubicación GPS', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 220,
              child: Stack(
                children: [
                  FlutterMap(
                    options: MapOptions(
                      initialCenter: _mapCenter,
                      initialZoom: 15,
                      onPositionChanged: (pos, _) {
                        setState(() => _mapCenter = pos.center);
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.grupo3.donapp_access',
                      ),
                    ],
                  ),
                  const Center(
                    child: Icon(Icons.location_on, color: AppColors.primaryFixed, size: 48),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        color: const Color(0xCC202020),
                        child: const Text(
                          'Mueve el mapa para ajustar la ubicación',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: AppColors.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tu dirección aparecerá aquí...', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  Text(_direccion.text, style: const TextStyle(color: AppColors.textPrimary)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => setState(() => _mapCenter = LatLng(MockData.trujilloLat, MockData.trujilloLng)),
              icon: const Icon(Icons.my_location, color: AppColors.primaryFixed),
              label: const Text('Usar mi ubicación actual', style: TextStyle(color: AppColors.primaryFixed)),
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 52), side: const BorderSide(color: AppColors.primaryFixed)),
            ),
            const SizedBox(height: 24),
            DonappPrimaryButton(label: 'GUARDAR CAMBIOS', onPressed: _guardar),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class PublishLoteStep1Screen extends StatefulWidget {
  const PublishLoteStep1Screen({super.key});

  @override
  State<PublishLoteStep1Screen> createState() => _PublishLoteStep1ScreenState();
}

class _PublishLoteStep1ScreenState extends State<PublishLoteStep1Screen> {
  final _productoNuevo = TextEditingController(text: 'Pan integral');
  String _catalogoSeleccionado = MockData.productosCatalogo.first;

  @override
  void dispose() {
    _productoNuevo.dispose();
    super.dispose();
  }

  void _continuar(String producto) {
    final draft = AppState.instance.publishDraft;
    draft.producto = producto.trim();
    draft.categoriaId = AppState.instance.categoriaForProduct(draft.producto);
    context.push('/merchant/publish/step2');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(leading: const DonappBackButton(), title: const Text('Publicar lote')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Publicar lote', style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            const Text('Paso 1 de 2 · Producto', style: TextStyle(color: AppColors.primaryFixed, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const Text('¿Tu producto ya está en el catálogo?', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _catalogoSeleccionado,
              dropdownColor: AppColors.surface,
              decoration: const InputDecoration(filled: true, fillColor: AppColors.surface),
              items: MockData.productosCatalogo
                  .map((p) => DropdownMenuItem(value: p, child: Text(p, style: const TextStyle(color: AppColors.textPrimary))))
                  .toList(),
              onChanged: (v) => setState(() => _catalogoSeleccionado = v ?? _catalogoSeleccionado),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _continuar(_catalogoSeleccionado),
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48), side: const BorderSide(color: AppColors.primaryFixed)),
              child: const Text('Usar este producto', style: TextStyle(color: AppColors.primaryFixed, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 24),
            const Center(child: Text('—  o  —', style: TextStyle(color: AppColors.textSecondary))),
            const SizedBox(height: 24),
            const Text('Registrar producto nuevo', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            DonappTextField(label: 'Nombre del producto', controller: _productoNuevo),
            const SizedBox(height: 16),
            DonappPrimaryButton(
              label: 'Continuar al paso 2',
              onPressed: () => _continuar(_productoNuevo.text),
            ),
          ],
        ),
      ),
    );
  }
}

class PublishLoteStep2Screen extends StatefulWidget {
  const PublishLoteStep2Screen({super.key});

  @override
  State<PublishLoteStep2Screen> createState() => _PublishLoteStep2ScreenState();
}

class _PublishLoteStep2ScreenState extends State<PublishLoteStep2Screen> {
  final _precioNormal = TextEditingController(text: '5.00');
  final _precioOferta = TextEditingController(text: '2.50');
  final _cantidad = TextEditingController(text: '20');
  String _fechaVencimiento = '2026-06-20';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _fechaVencimiento =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  void _publicar() {
    final draft = AppState.instance.publishDraft;
    AppState.instance.publishLote(
      producto: draft.producto,
      precioNormal: double.tryParse(_precioNormal.text) ?? 0,
      precioOferta: double.tryParse(_precioOferta.text),
      cantidad: int.tryParse(_cantidad.text) ?? 0,
      fechaVencimiento: _fechaVencimiento,
      categoriaId: draft.categoriaId,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lote publicado — visible en ofertas del cliente')),
    );
    context.go('/merchant');
  }

  @override
  Widget build(BuildContext context) {
    final producto = AppState.instance.publishDraft.producto;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(leading: const DonappBackButton(), title: const Text('Publicar lote')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Publicar lote', style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            const Text('Paso 2 de 2 · Producto', style: TextStyle(color: AppColors.primaryFixed, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Producto: $producto', style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.inputStroke),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo, color: AppColors.primaryFixed, size: 40),
                  Text('Agregar imagen (demo)', style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            DonappTextField(label: 'Cantidad', controller: _cantidad, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today, color: AppColors.primaryFixed),
              label: Text('Vencimiento: $_fechaVencimiento', style: const TextStyle(color: AppColors.primaryFixed)),
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48), side: const BorderSide(color: AppColors.primaryFixed)),
            ),
            const SizedBox(height: 12),
            DonappTextField(label: 'Precio normal (S/)', controller: _precioNormal, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            DonappTextField(label: 'Precio oferta (S/)', controller: _precioOferta, keyboardType: TextInputType.number),
            const SizedBox(height: 24),
            DonappPrimaryButton(label: 'Publicar oferta', onPressed: _publicar),
          ],
        ),
      ),
    );
  }
}
