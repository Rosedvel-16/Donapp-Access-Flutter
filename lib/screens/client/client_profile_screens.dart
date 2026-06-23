import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../services/app_state.dart';
import '../../services/auth_service.dart';
import '../../services/preferences_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/cards.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/reservation_dialogs.dart';
import 'client_extra_screens.dart';

class ClientProfileScreen extends StatelessWidget {
  const ClientProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AuthService.instance.session;
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final unread = state.unreadNotifications;

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        AvatarCircle(letter: session?.avatarLetter ?? 'U', size: 64),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(Icons.edit_outlined, color: AppColors.textPrimary, size: 20),
                                    onPressed: () => context.push('/client/edit-profile'),
                                  ),
                                ],
                              ),
                              Text(session?.nombreCompleto ?? 'Usuario', style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                              Text(session?.email ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                              Text('DNI: ${session?.dni ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(16),
                    color: AppColors.surface,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(value: '${state.ofertasAprovechadas}', label: 'Ofertas\naprovechadas'),
                        Container(width: 1, height: 48, color: AppColors.textSecondary),
                        _StatItem(value: 'S/ ${state.ahorroEsteMes.toStringAsFixed(0)}', label: 'Ahorro\neste mes'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('Mi Cuenta', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 8),
                  _MenuTile(icon: Icons.notifications_outlined, title: 'Notificaciones', badge: unread > 0 ? '$unread' : null, onTap: () => context.push('/client/notifications')),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('Mi Actividad', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 10),
                  const ValorarAppSection(),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('Configuración', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 8),
                  _MenuTile(icon: Icons.accessibility_new, title: 'Accesibilidad', onTap: () => context.push('/client/accessibility')),
                  _MenuTile(icon: Icons.help_outline, title: 'Ayuda', onTap: () => context.push('/client/help')),
                  _MenuTile(icon: Icons.description_outlined, title: 'Términos y condiciones', onTap: () => context.push('/client/terms')),
                  _MenuTile(
                    icon: Icons.logout,
                    title: 'Cerrar sesión',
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
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: AppColors.primaryFixed, fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.icon, required this.title, required this.onTap, this.color, this.badge});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.primaryFixed),
      title: Text(title, style: TextStyle(color: color ?? AppColors.textPrimary)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(12)),
              child: Text(badge!, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
      onTap: onTap,
    );
  }
}

class AccessibilityScreen extends StatefulWidget {
  const AccessibilityScreen({super.key});

  @override
  State<AccessibilityScreen> createState() => _AccessibilityScreenState();
}

class _AccessibilityScreenState extends State<AccessibilityScreen> {
  late bool talkback;
  late bool sounds;
  late bool vibration;
  late bool highContrast;
  late double fontSize;

  @override
  void initState() {
    super.initState();
    final p = PreferencesService.instance;
    talkback = p.talkback;
    sounds = p.sounds;
    vibration = p.vibration;
    highContrast = p.highContrast;
    fontSize = 14 + (p.fontScale - 1) * 10;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const DonappBackButton(),
        title: const Text('Accesibilidad', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Configura las ayudas visuales y de audio', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            _SectionHeader(icon: Icons.visibility_outlined, title: 'Asistencia Visual'),
            _SwitchTile(
              title: 'TalkBack / Lector de pantalla',
              subtitle: talkback
                  ? 'Etiquetas de lectura activas en la app'
                  : 'Activa también TalkBack en Ajustes del celular',
              subtitleColor: talkback ? AppColors.success : AppColors.textSecondary,
              value: talkback,
              onChanged: (v) => setState(() => talkback = v),
            ),
            _SwitchTile(
              title: 'Alto contraste',
              value: highContrast,
              onChanged: (v) => setState(() => highContrast = v),
            ),
            const SizedBox(height: 8),
            Text('Tamaño de fuente: ${fontSize.round()}', style: const TextStyle(color: AppColors.textPrimary)),
            Slider(
              value: fontSize,
              min: 14,
              max: 28,
              activeColor: AppColors.primaryFixed,
              onChanged: (v) => setState(() => fontSize = v),
            ),
            const SizedBox(height: 16),
            _SectionHeader(icon: Icons.volume_up_outlined, title: 'Asistencia Auditiva'),
            _SwitchTile(title: 'Sonidos de confirmación', value: sounds, onChanged: (v) => setState(() => sounds = v)),
            _SwitchTile(title: 'Vibración', value: vibration, onChanged: (v) => setState(() => vibration = v)),
            const SizedBox(height: 24),
            DonappPrimaryButton(
              label: 'Guardar preferencias',
              onPressed: () async {
                final scale = 1 + (fontSize - 14) / 10;
                await PreferencesService.instance.saveAccessibility(
                  talkback: talkback,
                  sounds: sounds,
                  vibration: vibration,
                  highContrast: highContrast,
                  fontScale: scale.clamp(0.9, 1.6),
                );
                if (talkback && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Modo lectura activo. Activa TalkBack en Ajustes > Accesibilidad del celular para escuchar las ofertas.',
                      ),
                    ),
                  );
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Preferencias guardadas')),
                  );
                  context.pop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late bool ofertasCercanas;
  late bool vencimiento;
  late bool sonido;

  @override
  void initState() {
    super.initState();
    final p = PreferencesService.instance;
    ofertasCercanas = p.notifOfertasCercanas;
    vencimiento = p.notifVencimiento;
    sonido = p.notifSonido;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const DonappBackButton(),
        title: const Text('Notificaciones'),
        actions: [
          TextButton(
            onPressed: () => AppState.instance.markAllNotificationsRead(),
            child: const Text('Marcar leídas', style: TextStyle(color: AppColors.primaryFixed)),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([AppState.instance, PreferencesService.instance]),
        builder: (context, _) {
          final notifs = AppState.instance.notifications;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _SwitchTile(
                      title: 'Ofertas cercanas',
                      subtitle: 'Alertas de ofertas relámpago',
                      value: ofertasCercanas,
                      onChanged: (v) => setState(() => ofertasCercanas = v),
                    ),
                    _SwitchTile(
                      title: 'Vencimiento de productos',
                      value: vencimiento,
                      onChanged: (v) => setState(() => vencimiento = v),
                    ),
                    _SwitchTile(
                      title: 'Sonido en notificaciones',
                      value: sonido,
                      onChanged: (v) => setState(() => sonido = v),
                    ),
                    const SizedBox(height: 8),
                    DonappPrimaryButton(
                      label: 'Guardar preferencias',
                      onPressed: () async {
                        await PreferencesService.instance.saveNotificationPrefs(
                          ofertasCercanas: ofertasCercanas,
                          vencimiento: vencimiento,
                          sonido: sonido,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Preferencias de notificaciones guardadas')),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: notifs.isEmpty
                    ? const Center(child: Text('Sin notificaciones', style: TextStyle(color: AppColors.textSecondary)))
                    : ListView.builder(
                        itemCount: notifs.length,
                        itemBuilder: (_, i) {
                          final n = notifs[i];
                          final fmt = DateFormat('dd/MM HH:mm');
                          return ListTile(
                            leading: Icon(
                              n.leida ? Icons.notifications_none : Icons.notifications_active,
                              color: n.leida ? AppColors.textMuted : AppColors.primaryFixed,
                            ),
                            title: Text(n.titulo, style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: n.leida ? FontWeight.normal : FontWeight.bold,
                            )),
                            subtitle: Text('${n.mensaje}\n${fmt.format(n.fecha)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            onTap: () => AppState.instance.markNotificationRead(n.id),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const DonappBackButton(),
        title: const Text('Ayuda'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Text('Preguntas frecuentes', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          _FaqItem(
            q: '¿Cómo reservo una oferta?',
            a: 'En la pestaña Ofertas o Buscar, pulsa "Reservar" en la tarjeta del producto. La reserva queda registrada localmente.',
          ),
          _FaqItem(
            q: '¿Cómo uso los filtros?',
            a: 'En Ofertas puedes filtrar por Todas, Vencen hoy o Mejor precio. En Buscar puedes escribir texto o tocar una categoría.',
          ),
          _FaqItem(
            q: '¿Las notificaciones son reales?',
            a: 'Sí, en Android recibirás alertas locales cuando publiques ofertas (comerciante) o actualices la lista.',
          ),
          _FaqItem(
            q: '¿Necesito internet?',
            a: 'Esta versión demo funciona sin backend. El mapa sí requiere conexión para cargar los tiles.',
          ),
          SizedBox(height: 24),
          Text('Contacto', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Soporte: soporte@donapp.demo\nHorario: Lun–Vie 9:00–18:00', style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  const _FaqItem({required this.q, required this.a});
  final String q;
  final String a;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q, style: const TextStyle(color: AppColors.primaryFixed, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(a, style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const DonappBackButton(),
        title: const Text('Términos y condiciones'),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Text(
          'TÉRMINOS Y CONDICIONES — DONAPP ACCESS (DEMO)\n\n'
          '1. Uso de la aplicación\n'
          'Donapp Access conecta clientes con bodegas que ofrecen productos próximos a vencer a precios reducidos. Esta versión es una demostración sin servidor.\n\n'
          '2. Datos personales\n'
          'Los datos ingresados se almacenan solo en el dispositivo para fines académicos.\n\n'
          '3. Ofertas y reservas\n'
          'Las reservas registradas en la app no constituyen un contrato de compra hasta confirmación en tienda.\n\n'
          '4. Geolocalización\n'
          'El mapa muestra ubicaciones aproximadas de bodegas en Trujillo con fines informativos.\n\n'
          '5. Limitación de responsabilidad\n'
          'La app se ofrece "tal cual" para prácticas universitarias. No garantizamos disponibilidad de productos.\n\n'
          'Al usar la aplicación aceptas estos términos.',
          style: TextStyle(color: AppColors.textSecondary, height: 1.5),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryFixed, size: 20),
          const SizedBox(width: 12),
          Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.title,
    this.subtitle,
    this.subtitleColor,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final Color? subtitleColor;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(color: AppColors.textPrimary)),
        subtitle: subtitle != null ? Text(subtitle!, style: TextStyle(color: subtitleColor, fontSize: 12)) : null,
        value: value,
        activeTrackColor: AppColors.primaryFixed,
        onChanged: onChanged,
      ),
    );
  }
}

class StoreDetailScreen extends StatelessWidget {
  const StoreDetailScreen({super.key, required this.storeId});

  final String storeId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final tienda = state.tiendas.firstWhere(
          (t) => t.id == storeId,
          orElse: () => state.tiendas.first,
        );
        final ofertas = state.ofertas.where((o) => o.tiendaId == storeId).toList();
        final list = ofertas.isEmpty ? state.ofertas.take(2).toList() : ofertas;

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            leading: const DonappBackButton(),
            title: Text(tienda.nombre),
            actions: [
              IconButton(
                icon: const Icon(Icons.star_outline),
                onPressed: () => context.push('/client/store/$storeId/reviews'),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.storefront, color: AppColors.primaryFixed, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tienda.nombre, style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                          Text(tienda.direccion, style: const TextStyle(color: AppColors.textSecondary)),
                          Row(
                            children: [
                              const Icon(Icons.star, color: AppColors.primaryFixed, size: 16),
                              Text(' ${tienda.rating} · ${tienda.ofertasActivas} ofertas activas', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Ofertas disponibles', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                ...list.map(
                  (o) => OfferCard(
                    oferta: o,
                    compact: false,
                    onReserve: () => confirmarReservaOferta(context, o),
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

class ValoracionesScreen extends StatefulWidget {
  const ValoracionesScreen({super.key});

  @override
  State<ValoracionesScreen> createState() => _ValoracionesScreenState();
}

class _ValoracionesScreenState extends State<ValoracionesScreen> {
  final _comentario = TextEditingController();
  int _estrellas = 5;

  @override
  void dispose() {
    _comentario.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = AuthService.instance.session;
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final valoraciones = AppState.instance.valoraciones;
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            leading: const DonappBackButton(),
            title: const Text('Valoraciones'),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: valoraciones.length,
                  itemBuilder: (_, i) {
                    final v = valoraciones[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(v.autor, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                              const Spacer(),
                              Text(v.fecha, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                            ],
                          ),
                          Row(
                            children: List.generate(5, (s) => Icon(
                              s < v.estrellas ? Icons.star : Icons.star_border,
                              color: AppColors.primaryFixed,
                              size: 18,
                            )),
                          ),
                          const SizedBox(height: 8),
                          Text(v.comentario, style: const TextStyle(color: AppColors.textSecondary)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Deja tu reseña', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                    Row(
                      children: List.generate(5, (s) => IconButton(
                        icon: Icon(s < _estrellas ? Icons.star : Icons.star_border, color: AppColors.primaryFixed),
                        onPressed: () => setState(() => _estrellas = s + 1),
                      )),
                    ),
                    TextField(
                      controller: _comentario,
                      maxLines: 2,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(hintText: 'Escribe tu comentario...'),
                    ),
                    const SizedBox(height: 8),
                    DonappPrimaryButton(
                      label: 'Publicar reseña',
                      onPressed: () {
                        if (_comentario.text.trim().isEmpty) return;
                        AppState.instance.addValoracion(
                          autor: session?.nombre ?? 'Usuario',
                          comentario: _comentario.text.trim(),
                          estrellas: _estrellas,
                        );
                        _comentario.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Reseña publicada')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
