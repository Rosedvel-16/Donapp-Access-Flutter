import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/cards.dart';
import '../../widgets/common_widgets.dart';

class MerchantShell extends StatefulWidget {
  const MerchantShell({super.key, required this.child});

  final Widget child;

  @override
  State<MerchantShell> createState() => _MerchantShellState();
}

class _MerchantShellState extends State<MerchantShell> {
  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = location == '/merchant/profile' ? 1 : 0;

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) {
          if (i == 0) context.go('/merchant');
          if (i == 1) context.go('/merchant/profile');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Negocio'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AuthService.instance.session;
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final lotesActivos = state.lotes.where((l) => l.estado == 'en_oferta').toList();

        return Scaffold(
          backgroundColor: const Color(0xFF1A1A1A),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primaryFixed,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.store, color: AppColors.bg),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(session?.nombreTienda ?? 'Mi Bodega', style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
                            const Text('Panel de comerciante', style: TextStyle(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _MetricCard(title: 'Clientes alcanzados', value: '${state.clientesAlcanzados}', subtitle: 'Notificados hoy', subtitleColor: AppColors.blue)),
                      const SizedBox(width: 16),
                      Expanded(child: _MetricCard(title: '% Ofertas activas', value: '${lotesActivos.length}', subtitle: 'En este momento')),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text('ACCIONES RÁPIDAS', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  DonappPrimaryButton(
                    label: '+ Nueva Oferta',
                    onPressed: () => context.push('/merchant/publish'),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('OFERTAS ACTIVAS', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: () => context.push('/merchant/inventory'),
                        child: const Text('Ver todas', style: TextStyle(color: AppColors.primaryFixed, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (lotesActivos.isEmpty)
                    const Text('No hay ofertas activas. Publica un lote con precio de oferta.', style: TextStyle(color: AppColors.textSecondary))
                  else
                    ...lotesActivos.map(
                      (l) => LoteCard(lote: l, onTap: () => context.push('/merchant/lote/${l.id}')),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value, required this.subtitle, this.subtitleColor});
  final String title;
  final String value;
  final String subtitle;
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: AppColors.primaryFixed, fontSize: 28, fontWeight: FontWeight.bold)),
          Text(subtitle, style: TextStyle(color: subtitleColor ?? AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final lotes = AppState.instance.lotes;
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            leading: const DonappBackButton(),
            title: const Text('Mi inventario'),
          ),
          body: ListView.builder(
            itemCount: lotes.length,
            itemBuilder: (_, i) => LoteCard(
              lote: lotes[i],
              onTap: () => context.push('/merchant/lote/${lotes[i].id}'),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => context.push('/merchant/publish'),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}

class PublishLoteScreen extends StatefulWidget {
  const PublishLoteScreen({super.key});

  @override
  State<PublishLoteScreen> createState() => _PublishLoteScreenState();
}

class _PublishLoteScreenState extends State<PublishLoteScreen> {
  final _producto = TextEditingController(text: 'Pan integral');
  final _precioNormal = TextEditingController(text: '5.00');
  final _precioOferta = TextEditingController(text: '2.50');
  final _cantidad = TextEditingController(text: '20');
  final _vencimiento = TextEditingController(text: '2026-06-20');

  void _publicar() {
    final state = AppState.instance;
    final producto = _producto.text.trim();
    if (producto.isEmpty) return;

    state.publishLote(
      producto: producto,
      precioNormal: double.tryParse(_precioNormal.text) ?? 0,
      precioOferta: double.tryParse(_precioOferta.text),
      cantidad: int.tryParse(_cantidad.text) ?? 0,
      fechaVencimiento: _vencimiento.text.trim(),
      categoriaId: state.categoriaForProduct(producto),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lote publicado — visible en ofertas del cliente')),
    );
    context.pop();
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
            DonappTextField(label: 'Nombre del producto', controller: _producto),
            const SizedBox(height: 12),
            DonappTextField(label: 'Precio normal (S/)', controller: _precioNormal, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            DonappTextField(label: 'Precio oferta (S/)', controller: _precioOferta, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            DonappTextField(label: 'Cantidad', controller: _cantidad, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            DonappTextField(label: 'Fecha vencimiento (AAAA-MM-DD)', controller: _vencimiento),
            const SizedBox(height: 24),
            DonappPrimaryButton(label: 'Publicar oferta', onPressed: _publicar),
          ],
        ),
      ),
    );
  }
}

class LoteDetailScreen extends StatefulWidget {
  const LoteDetailScreen({super.key, required this.loteId});

  final String loteId;

  @override
  State<LoteDetailScreen> createState() => _LoteDetailScreenState();
}

class _LoteDetailScreenState extends State<LoteDetailScreen> {
  late TextEditingController _cantidad;
  late TextEditingController _precioNormal;
  late TextEditingController _precioOferta;
  Lote? _lote;

  @override
  void initState() {
    super.initState();
    _loadLote();
  }

  Lote? _findLote() {
    for (final l in AppState.instance.lotes) {
      if (l.id == widget.loteId) return l;
    }
    return null;
  }

  void _loadLote() {
    _lote = _findLote();
    _cantidad = TextEditingController(text: '${_lote?.cantidad ?? 0}');
    _precioNormal = TextEditingController(text: '${_lote?.precioNormal ?? 0}');
    _precioOferta = TextEditingController(text: '${_lote?.precioOferta ?? ''}');
  }

  void _guardar() {
    AppState.instance.updateLote(
      widget.loteId,
      cantidad: int.tryParse(_cantidad.text),
      precioNormal: double.tryParse(_precioNormal.text),
      precioOferta: double.tryParse(_precioOferta.text),
    );
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cambios guardados')));
    context.pop();
  }

  void _eliminar() {
    AppState.instance.deleteLote(widget.loteId);
    context.pop();
  }

  void _agotado() {
    AppState.instance.marcarAgotado(widget.loteId);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lote marcado como agotado')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        _lote = _findLote();

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(leading: const DonappBackButton(), title: Text(_lote?.productoNombre ?? 'Detalle lote')),
          body: _lote == null
              ? const Center(child: Text('Lote no encontrado', style: TextStyle(color: AppColors.textSecondary)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Lote ${_lote!.numeroLote} · ${_lote!.estado.replaceAll('_', ' ')}', style: const TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(height: 16),
                      DonappTextField(label: 'Cantidad', controller: _cantidad, keyboardType: TextInputType.number),
                      const SizedBox(height: 12),
                      DonappTextField(label: 'Precio normal', controller: _precioNormal, keyboardType: TextInputType.number),
                      const SizedBox(height: 12),
                      DonappTextField(label: 'Precio oferta', controller: _precioOferta, keyboardType: TextInputType.number),
                      const SizedBox(height: 24),
                      DonappPrimaryButton(label: 'Guardar cambios', onPressed: _guardar),
                      const SizedBox(height: 12),
                      DonappSecondaryButton(label: 'Marcar agotado', onPressed: _agotado),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _eliminar,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          minimumSize: const Size(double.infinity, 52),
                        ),
                        child: const Text('Eliminar lote'),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class MerchantProfileScreen extends StatelessWidget {
  const MerchantProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AuthService.instance.session;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              AvatarCircle(letter: 'B', size: 72),
              const SizedBox(height: 12),
              Text(session?.nombreTienda ?? 'Mi Bodega', style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
              Text(session?.email ?? '', style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.inventory_2, color: AppColors.primaryFixed),
                title: const Text('Inventario', style: TextStyle(color: AppColors.textPrimary)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/merchant/inventory'),
              ),
              ListTile(
                leading: const Icon(Icons.star_outline, color: AppColors.primaryFixed),
                title: const Text('Valoraciones', style: TextStyle(color: AppColors.textPrimary)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/merchant/reviews'),
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.error),
                title: const Text('Cerrar sesión', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  AuthService.instance.logout();
                  context.go('/');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MerchantReviewsScreen extends StatelessWidget {
  const MerchantReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final valoraciones = AppState.instance.valoraciones;
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(leading: const DonappBackButton(), title: const Text('Valoraciones recibidas')),
          body: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: valoraciones.length,
            itemBuilder: (_, i) {
              final v = valoraciones[i];
              return ListTile(
                title: Text(v.autor, style: const TextStyle(color: AppColors.textPrimary)),
                subtitle: Text(v.comentario, style: const TextStyle(color: AppColors.textSecondary)),
                leading: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(v.estrellas, (_) => const Icon(Icons.star, color: AppColors.primaryFixed, size: 16)),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
