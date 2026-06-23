import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/cards.dart';
import '../../widgets/common_widgets.dart';
import '../client/client_extra_screens.dart';
import 'merchant_extra_screens.dart';

class MerchantShell extends StatefulWidget {
  const MerchantShell({super.key, required this.child});

  final Widget child;

  @override
  State<MerchantShell> createState() => _MerchantShellState();
}

class _MerchantShellState extends State<MerchantShell> {
  static const _routes = ['/merchant', '/merchant/reservations', '/merchant/profile'];

  int _indexForLocation(String location) {
    for (var i = _routes.length - 1; i >= 0; i--) {
      final route = _routes[i];
      if (location == route || location.startsWith('$route/')) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _indexForLocation(location);

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: index,
        onTap: (i) => context.go(_routes[i]),
        selectedItemColor: AppColors.primaryFixed,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Negocio'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Reservas'),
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

class PublishLoteScreen extends StatelessWidget {
  const PublishLoteScreen({super.key});

  @override
  Widget build(BuildContext context) => const PublishLoteStep1Screen();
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 48, 20, 0),
                child: Row(
                  children: [
                    AvatarCircle(letter: 'B', size: 64),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(session?.nombreTienda ?? 'Mi Bodega', style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                          Text(session?.email ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                          Text(session?.direccionTienda ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                          Text('Horario: ${session?.horarioTienda ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Mis ofertas', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
              _ProfileMenuRow(
                icon: Icons.local_offer_outlined,
                title: 'Mis Ofertas',
                onTap: () => context.push('/merchant/inventory'),
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Mi Actividad', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
              const ValorarAppSection(),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Configuración', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
              _ProfileMenuRow(icon: Icons.accessibility_new, title: 'Accesibilidad', onTap: () => context.push('/client/accessibility')),
              _ProfileMenuRow(icon: Icons.edit_outlined, title: 'Editar Tienda', onTap: () => context.push('/merchant/edit-store')),
              _ProfileMenuRow(
                icon: Icons.star_outline,
                title: 'Valoraciones',
                onTap: () => context.push('/merchant/reviews'),
              ),
              _ProfileMenuRow(
                icon: Icons.logout,
                title: 'Cerrar Sesión',
                color: AppColors.error,
                onTap: () {
                  AuthService.instance.logout();
                  context.go('/');
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      color: AppColors.surface,
      child: ListTile(
        leading: Icon(icon, color: color ?? AppColors.textSecondary),
        title: Text(title, style: TextStyle(color: color ?? AppColors.textPrimary, fontSize: 14)),
        trailing: Icon(Icons.chevron_right, color: color ?? AppColors.textSecondary),
        onTap: onTap,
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
