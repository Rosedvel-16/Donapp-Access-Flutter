import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';

class RegisterUserScreen extends StatefulWidget {
  const RegisterUserScreen({super.key});

  @override
  State<RegisterUserScreen> createState() => _RegisterUserScreenState();
}

class _RegisterUserScreenState extends State<RegisterUserScreen> {
  final _nombres = TextEditingController(text: 'Juan');
  final _apellidos = TextEditingController(text: 'Pérez');
  final _email = TextEditingController(text: 'usuario@demo.com');
  final _telefono = TextEditingController(text: '999888777');
  final _dni = TextEditingController(text: '12345678');
  final _pass = TextEditingController(text: '123456');
  final _apoderado = TextEditingController();
  bool _terms = true;
  bool _discapacidad = false;
  String _tipoDisc = 'Ninguna';

  void _register() {
    if (!_terms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe aceptar términos y condiciones')),
      );
      return;
    }
    AuthService.instance.register(
      email: _email.text,
      nombre: '${_nombres.text} ${_apellidos.text}'.trim(),
      apellidos: _apellidos.text.trim(),
      telefono: _telefono.text.trim(),
      dni: _dni.text.trim(),
      role: UserRole.cliente,
    );
    AuthService.instance.logout();
    context.go('/verify-email?email=${Uri.encodeComponent(_email.text.trim())}');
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
              const SizedBox(height: 16),
              const Text('Registro de usuario', style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              DonappTextField(label: 'Nombres', controller: _nombres),
              const SizedBox(height: 12),
              DonappTextField(label: 'Apellidos', controller: _apellidos),
              const SizedBox(height: 12),
              DonappTextField(label: 'Correo', controller: _email, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              DonappTextField(label: 'Teléfono', controller: _telefono, keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              DonappTextField(label: 'DNI', controller: _dni, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              DonappTextField(label: 'Contraseña', controller: _pass, obscure: true),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Tengo discapacidad', style: TextStyle(color: AppColors.textPrimary)),
                value: _discapacidad,
                activeTrackColor: AppColors.primaryFixed,
                onChanged: (v) => setState(() => _discapacidad = v),
              ),
              if (_discapacidad) ...[
                DropdownButtonFormField<String>(
                  value: _tipoDisc,
                  dropdownColor: AppColors.surface,
                  decoration: const InputDecoration(labelText: 'Tipo de discapacidad'),
                  items: ['Ninguna', 'Visual', 'Motriz']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _tipoDisc = v ?? 'Ninguna'),
                ),
                const SizedBox(height: 12),
                DonappTextField(label: 'Correo del apoderado', controller: _apoderado, keyboardType: TextInputType.emailAddress),
              ],
              CheckboxListTile(
                value: _terms,
                activeColor: AppColors.primaryFixed,
                checkColor: AppColors.bg,
                title: const Text('Acepto términos y condiciones', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (v) => setState(() => _terms = v ?? false),
              ),
              const SizedBox(height: 16),
              DonappPrimaryButton(label: 'Crear cuenta', onPressed: _register),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterSellerScreen extends StatefulWidget {
  const RegisterSellerScreen({super.key});

  @override
  State<RegisterSellerScreen> createState() => _RegisterSellerScreenState();
}

class _RegisterSellerScreenState extends State<RegisterSellerScreen> {
  final _nombreNegocio = TextEditingController(text: 'Bodega La Esquina');
  final _direccion = TextEditingController(text: 'Av. España 123, Trujillo');
  final _email = TextEditingController(text: 'comerciante@demo.com');
  final _telefono = TextEditingController(text: '999777666');
  final _pass = TextEditingController(text: '123456');
  bool _terms = true;

  void _register() {
    if (!_terms) return;
    AuthService.instance.register(
      email: _email.text,
      nombre: 'Comerciante Demo',
      role: UserRole.comerciante,
      nombreTienda: _nombreNegocio.text,
      direccionTienda: _direccion.text,
      telefono: _telefono.text.trim(),
    );
    AuthService.instance.logout();
    context.go('/verify-email?email=${Uri.encodeComponent(_email.text.trim())}');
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
              const SizedBox(height: 16),
              const Text('Registro comerciante', style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              DonappTextField(label: 'Nombre del negocio', controller: _nombreNegocio),
              const SizedBox(height: 12),
              DonappTextField(label: 'Dirección', controller: _direccion),
              const SizedBox(height: 12),
              DonappTextField(label: 'Correo', controller: _email, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              DonappTextField(label: 'Teléfono', controller: _telefono, keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              DonappTextField(label: 'Contraseña', controller: _pass, obscure: true),
              const SizedBox(height: 16),
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.inputStroke),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.map_outlined, size: 48, color: AppColors.primaryFixed),
                    const SizedBox(height: 8),
                    const Text('Ubicación en mapa (demo)', style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Ubicación simulada: Trujillo, La Libertad')),
                      ),
                      icon: const Icon(Icons.my_location, color: AppColors.primaryFixed),
                      label: const Text('Usar mi ubicación actual', style: TextStyle(color: AppColors.primaryFixed)),
                    ),
                  ],
                ),
              ),
              CheckboxListTile(
                value: _terms,
                activeColor: AppColors.primaryFixed,
                checkColor: AppColors.bg,
                title: const Text('Acepto términos y condiciones', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (v) => setState(() => _terms = v ?? false),
              ),
              const SizedBox(height: 16),
              DonappPrimaryButton(label: 'Registrar negocio', onPressed: _register),
            ],
          ),
        ),
      ),
    );
  }
}
