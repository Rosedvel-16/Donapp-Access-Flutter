import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/cards.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/reservation_dialogs.dart';

class MisReservasScreen extends StatelessWidget {
  const MisReservasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final reservas = AppState.instance.misReservas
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
                    'Mis Reservas',
                    style: TextStyle(color: AppColors.primaryFixed, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: reservas.isEmpty
                      ? const Center(
                          child: Text(
                            'Aún no tienes reservas activas.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 16, bottom: 20),
                          itemCount: reservas.length,
                          itemBuilder: (_, i) => _ReservaClienteCard(reserva: reservas[i]),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ReservaClienteCard extends StatefulWidget {
  const _ReservaClienteCard({required this.reserva});
  final Reserva reserva;

  @override
  State<_ReservaClienteCard> createState() => _ReservaClienteCardState();
}

class _ReservaClienteCardState extends State<_ReservaClienteCard> {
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

  Color get _estadoColor => switch (_reserva.estado) {
        ReservaEstado.activa => AppColors.primaryFixed,
        ReservaEstado.completada => AppColors.success,
        ReservaEstado.cancelada => AppColors.textMuted,
      };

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
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, color: _estadoColor, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _reserva.productoNombre,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _estadoColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_reserva.estadoLabel, style: TextStyle(color: _estadoColor, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('${_reserva.cantidad}x · ${_reserva.tiendaNombre}', style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(timerText, style: const TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
                    const Text('Tiempo restante para recoger', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ],
                ),
              ),
              if (_reserva.estado == ReservaEstado.activa)
                ElevatedButton(
                  onPressed: () => showQrReservaDialog(context, _reserva),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, foregroundColor: AppColors.bg),
                  child: const Text('Ver Código QR'),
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

class TodasTiendasScreen extends StatelessWidget {
  const TodasTiendasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final tiendas = AppState.instance.tiendas;
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            leading: const DonappBackButton(),
            title: const Text('Bodegas existentes'),
            centerTitle: true,
          ),
          body: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: tiendas.length,
            itemBuilder: (_, i) {
              final t = tiendas[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StoreCard(
                  tienda: t,
                  onTap: () {
                    AppState.instance.recordTiendaVisit(t.id);
                    context.push('/client/store/${t.id}');
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class TodasOfertasScreen extends StatelessWidget {
  const TodasOfertasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final ofertas = AppState.instance.ofertas;
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            leading: const DonappBackButton(),
            title: const Text('Ofertas Relámpago'),
            centerTitle: true,
          ),
          body: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: ofertas.length,
            itemBuilder: (_, i) {
              final o = ofertas[i];
              return OfferCard(
                oferta: o,
                compact: false,
                onTap: () {
                  AppState.instance.recordOfertaView(o);
                  context.push('/client/store/${o.tiendaId ?? 't1'}');
                },
                onReserve: () => confirmarReservaOferta(context, o),
              );
            },
          ),
        );
      },
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nombres;
  late final TextEditingController _apellidos;
  late final TextEditingController _telefono;
  late final TextEditingController _dni;
  late final TextEditingController _correo;

  @override
  void initState() {
    super.initState();
    final s = AuthService.instance.session!;
    _nombres = TextEditingController(text: s.nombre);
    _apellidos = TextEditingController(text: s.apellidos);
    _telefono = TextEditingController(text: s.telefono);
    _dni = TextEditingController(text: s.dni);
    _correo = TextEditingController(text: s.email);
  }

  @override
  void dispose() {
    _nombres.dispose();
    _apellidos.dispose();
    _telefono.dispose();
    _dni.dispose();
    _correo.dispose();
    super.dispose();
  }

  void _guardar() {
    AuthService.instance.updateProfile(
      nombre: _nombres.text.trim(),
      apellidos: _apellidos.text.trim(),
      telefono: _telefono.text.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil actualizado')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final session = AuthService.instance.session;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const DonappBackButton(),
                  const SizedBox(width: 8),
                  const Text('Editar Perfil', style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 32),
              Center(child: AvatarCircle(letter: session?.avatarLetter ?? 'U', size: 72)),
              const SizedBox(height: 32),
              DonappTextField(label: 'Nombres', controller: _nombres),
              const SizedBox(height: 16),
              DonappTextField(label: 'Apellidos', controller: _apellidos),
              const SizedBox(height: 16),
              DonappTextField(label: 'Teléfono', controller: _telefono, keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
              const Text('Campos no editables', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 8),
              Opacity(
                opacity: 0.5,
                child: DonappTextField(label: 'DNI', controller: _dni, enabled: false),
              ),
              const SizedBox(height: 12),
              Opacity(
                opacity: 0.5,
                child: DonappTextField(label: 'Correo electrónico', controller: _correo, enabled: false),
              ),
              const SizedBox(height: 32),
              DonappPrimaryButton(label: 'Guardar Cambios', onPressed: _guardar),
            ],
          ),
        ),
      ),
    );
  }
}

class ValorarAppSection extends StatelessWidget {
  const ValorarAppSection({super.key});

  static const _formUrl = 'https://forms.gle/demo-donapp-valoracion';

  Future<void> _openForm(BuildContext context) async {
    final uri = Uri.parse(_formUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el formulario (demo)')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      color: AppColors.surface,
      child: Column(
        children: [
          const Text('¡Valorar nuestra App!', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _openForm(context),
            child: QrImageView(
              data: _formUrl,
              size: 120,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text('Toca el código para abrir el formulario', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}
