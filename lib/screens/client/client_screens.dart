import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/mock_data.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/cards.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/reservation_dialogs.dart';

class ClientShell extends StatefulWidget {
  const ClientShell({super.key, required this.child});

  final Widget child;

  @override
  State<ClientShell> createState() => _ClientShellState();
}

class _ClientShellState extends State<ClientShell> {
  static const _routes = [
    '/client',
    '/client/reservations',
    '/client/search',
    '/client/offers',
    '/client/profile',
  ];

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
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Reservas'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Buscar'),
          BottomNavigationBarItem(icon: Icon(Icons.local_offer_outlined), activeIcon: Icon(Icons.local_offer), label: 'Ofertas'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

void _feedbackReserva(BuildContext context, Oferta oferta) {
  confirmarReservaOferta(context, oferta);
}

class ClientHomeScreen extends StatelessWidget {
  const ClientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AuthService.instance.session;
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final ofertas = state.ofertas.take(4).toList();
        final tiendas = state.tiendas;

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Bienvenido!!', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              Text(session?.nombre ?? 'Usuario', style: const TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.bold)),
                              const Text('¿Qué haremos hoy?', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ),
                        AvatarCircle(letter: session?.avatarLetter ?? 'U'),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(14),
                    color: AppColors.surface,
                    child: Row(
                      children: [
                        const Text('🔥', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${state.ofertas.length} ofertas relámpago cerca de ti',
                            style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: ElevatedButton(
                      onPressed: () => context.push('/client/map'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryFixed,
                        foregroundColor: AppColors.bg,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text('Ver Mapa de Ofertas'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SectionTitle(title: 'Ofertas relámpago', action: 'Ver todas', onAction: () => context.push('/client/all-offers')),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 150,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: ofertas.length,
                      itemBuilder: (_, i) {
                        final o = ofertas[i];
                        return OfferCard(
                          oferta: o,
                          onTap: () {
                            state.recordOfertaView(o);
                            context.push('/client/store/${o.tiendaId ?? 't1'}');
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  SectionTitle(title: 'Bodegas populares', action: 'Ver todas', onAction: () => context.push('/client/all-stores')),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: tiendas.map((t) => StoreCard(
                        tienda: t,
                        onTap: () {
                          state.recordTiendaVisit(t.id);
                          context.push('/client/store/${t.id}');
                        },
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class ClientSearchScreen extends StatefulWidget {
  const ClientSearchScreen({super.key});

  @override
  State<ClientSearchScreen> createState() => _ClientSearchScreenState();
}

class _ClientSearchScreenState extends State<ClientSearchScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = AppState.instance.searchQuery;
    _searchCtrl.addListener(() {
      AppState.instance.setSearchQuery(_searchCtrl.text);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = AuthService.instance.session;
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final resultados = state.filteredOfertas;

        return GradientBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Bienvenido!!', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            Text(session?.nombre ?? 'Usuario', style: const TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.bold)),
                            const Text('¿Qué haremos hoy?', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                      AvatarCircle(letter: session?.avatarLetter ?? 'U', size: 70),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _searchCtrl,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Buscar productos, bodegas...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.textHint),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: AppColors.textHint),
                              onPressed: () => _searchCtrl.clear(),
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Categorías', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: MockData.categorias.map((c) {
                      final selected = state.selectedCategoriaId == c.id;
                      return GestureDetector(
                        onTap: () => state.setCategoria(c.id),
                        child: Container(
                          width: (MediaQuery.of(context).size.width - 64) / 3,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primaryFixed.withValues(alpha: 0.25) : AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected ? AppColors.primaryFixed : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(c.icon, color: AppColors.primaryFixed, size: 28),
                              const SizedBox(height: 8),
                              Text(c.nombre, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12), textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    resultados.isEmpty ? 'Sin resultados' : '${resultados.length} resultado(s)',
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...resultados.map(
                    (o) => OfferCard(
                      oferta: o,
                      compact: false,
                      onTap: () {
                        state.recordOfertaView(o);
                        context.push('/client/store/${o.tiendaId ?? 't1'}');
                      },
                      onReserve: () => _feedbackReserva(context, o),
                    ),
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

class ClientOffersScreen extends StatelessWidget {
  const ClientOffersScreen({super.key});

  static const _filters = ['Todas', 'Vencen hoy', 'Mejor precio'];

  int _filterIndex(OfferFilter f) => switch (f) {
        OfferFilter.todas => 0,
        OfferFilter.vencenHoy => 1,
        OfferFilter.mejorPrecio => 2,
      };

  OfferFilter _filterFromIndex(int i) => switch (i) {
        0 => OfferFilter.todas,
        1 => OfferFilter.vencenHoy,
        _ => OfferFilter.mejorPrecio,
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final ofertas = state.filteredOfertas;

        return GradientBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text('%Ofertas cercanas a ti', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                      GestureDetector(
                        onTap: state.isRefreshing ? null : () => state.refreshOfertas(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: state.isRefreshing ? AppColors.textMuted : AppColors.primaryFixed,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (state.isRefreshing)
                                const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.bg),
                                )
                              else
                                const Text('Actualizar', style: TextStyle(color: AppColors.bg, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilterChipRow(
                    labels: _filters,
                    selectedIndex: _filterIndex(state.offerFilter),
                    onSelected: (i) => state.setOfferFilter(_filterFromIndex(i)),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ofertas.isEmpty
                        ? const Center(
                            child: Text(
                              'No hay ofertas con este filtro',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          )
                        : ListView.builder(
                            itemCount: ofertas.length,
                            itemBuilder: (_, i) {
                              final o = ofertas[i];
                              return OfferCard(
                                oferta: o,
                                compact: false,
                                onTap: () {
                                  state.recordOfertaView(o);
                                  context.push('/client/store/${o.tiendaId ?? 't1'}');
                                },
                                onReserve: () => _feedbackReserva(context, o),
                              );
                            },
                          ),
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
