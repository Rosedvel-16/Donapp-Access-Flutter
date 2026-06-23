import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/reservation_dialogs.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Image.asset('assets/images/logo.png', height: 120, fit: BoxFit.contain),
                const SizedBox(height: 40),
                const Text(
                  'Conectamos bodegas con ofertas accesibles cerca de ti',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                ),
                const SizedBox(height: 40),
                Row(
                  children: [
                    Expanded(child: _FeatureItem(
                      image: 'assets/images/ic_menu_seller.png',
                      label: 'Bodegas',
                    )),
                    Expanded(child: _FeatureItem(
                      icon: Icons.accessibility_new,
                      label: 'Accesible para todos',
                    )),
                  ],
                ),
                const SizedBox(height: 30),
                DonappPrimaryButton(
                  label: 'Crear Cuenta',
                  width: 300,
                  onPressed: () => context.push('/role-selection'),
                ),
                const SizedBox(height: 20),
                DonappSecondaryButton(
                  label: 'Iniciar sesión',
                  width: 300,
                  onPressed: () => context.push('/login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({this.image, this.icon, required this.label});

  final String? image;
  final IconData? icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (image != null)
          Image.asset(image!, width: 60, height: 60, color: AppColors.textPrimary)
        else
          Icon(icon, size: 60, color: AppColors.textPrimary),
        const SizedBox(height: 8),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textPrimary)),
      ],
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  Future<void> _login() async {
    final captchaOk = await showCaptchaDialog(context);
    if (!captchaOk || !mounted) return;

    setState(() => _loading = true);
    try {
      final session = await AuthService.instance.login(_email.text, _pass.text);
      if (!mounted) return;
      if (session.role == UserRole.comerciante) {
        context.go('/merchant');
      } else {
        context.go('/client');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DonappBackButton(),
              const SizedBox(height: 32),
              const Row(
                children: [
                  Text('Donapp ', style: TextStyle(color: AppColors.primaryFixed, fontSize: 35, fontWeight: FontWeight.bold)),
                  Text('Access', style: TextStyle(color: AppColors.secondary, fontSize: 35, fontWeight: FontWeight.bold)),
                ],
              ),
              const Text('Bienvenido', style: TextStyle(color: AppColors.textPrimary, fontSize: 30, fontWeight: FontWeight.bold)),
              const Text('Ingresa a tu cuenta', style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
              const SizedBox(height: 32),
              DonappTextField(label: 'Correo Electrónico', controller: _email, hint: 'tu@email.com', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              DonappTextField(label: 'Contraseña', controller: _pass, hint: '••••••••••', icon: Icons.lock_outline, obscure: true),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Función demo: use cualquier contraseña')),
                  ),
                  child: const Text('Olvidaste tu contraseña', style: TextStyle(color: AppColors.secondary, fontSize: 13)),
                ),
              ),
              const SizedBox(height: 16),
              DonappPrimaryButton(
                label: _loading ? 'Cargando...' : 'Iniciar Sesión',
                onPressed: _loading ? null : _login,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿No tienes cuenta?', style: TextStyle(color: AppColors.textHint)),
                  TextButton(
                    onPressed: () => context.push('/role-selection'),
                    child: const Text('Regístrate aquí', style: TextStyle(color: AppColors.primaryFixed, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Demo: ingrese cualquier correo y contraseña. Use "comerciante@" para panel vendedor.',
                style: TextStyle(color: AppColors.textHint, fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key, this.fromRegister = true});

  final bool fromRegister;

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  UserRole _role = UserRole.cliente;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DonappBackButton(),
              const SizedBox(height: 32),
              const Text('Crear cuenta', style: TextStyle(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.bold)),
              const Text('¿Cómo vas a usar la app?', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
              const SizedBox(height: 32),
              _RoleCard(
                selected: _role == UserRole.cliente,
                title: 'Usuario',
                subtitle: 'Busca ofertas cercanas y ahorra en productos próximos a vencer',
                image: 'assets/images/ic_menu_user.png',
                selectedBg: const Color(0xFF1A1A00),
                onTap: () => setState(() => _role = UserRole.cliente),
              ),
              const SizedBox(height: 16),
              _RoleCard(
                selected: _role == UserRole.comerciante,
                title: 'Comerciante',
                subtitle: 'Conecta tus productos con quienes más los necesitan',
                image: 'assets/images/ic_menu_seller.png',
                iconColor: AppColors.merchantGreen,
                selectedBg: AppColors.roleComercianteBg,
                onTap: () => setState(() => _role = UserRole.comerciante),
              ),
              const Spacer(),
              DonappPrimaryButton(
                label: 'Continuar',
                onPressed: () {
                  if (_role == UserRole.cliente) {
                    context.push('/register-user');
                  } else {
                    context.push('/register-seller');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.onTap,
    this.iconColor,
    this.selectedBg,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final String image;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? selectedBg;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: selected ? (selectedBg ?? const Color(0xFF1A1A00)) : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? AppColors.primaryFixed : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(image, width: 42, height: 42, color: iconColor ?? AppColors.primaryFixed),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            if (selected) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryFixed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('✓ Seleccionado', style: TextStyle(color: AppColors.bg, fontSize: 11)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmailVerificationScreen extends StatelessWidget {
  const EmailVerificationScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('✉️', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 24),
              const Text(
                'Verifica tu correo',
                style: TextStyle(color: AppColors.primaryFixed, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                'Enviamos un enlace a $email',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
              ),
              const SizedBox(height: 8),
              const Text(
                'Abre el enlace del correo y luego\nvuelve aquí para iniciar sesión.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
              ),
              const SizedBox(height: 40),
              DonappPrimaryButton(
                label: 'Ya verifiqué, ir al login',
                onPressed: () => context.go('/login'),
              ),
              const SizedBox(height: 12),
              DonappSecondaryButton(
                label: 'Reenviar correo',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Correo reenviado (demo)')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
