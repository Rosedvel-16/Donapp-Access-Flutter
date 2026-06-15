import '../models/models.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  MockSession? _session;

  MockSession? get session => _session;
  bool get isLoggedIn => _session != null;

  Future<MockSession> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (email.trim().isEmpty || password.trim().isEmpty) {
      throw Exception('Complete correo y contraseña');
    }
    final role = _roleFromEmail(email);
    _session = MockSession(
      email: email.trim(),
      nombre: _nombreFromEmail(email),
      role: role,
      nombreTienda: role == UserRole.comerciante ? 'Bodega La Esquina' : '',
    );
    return _session!;
  }

  void register({
    required String email,
    required String nombre,
    required UserRole role,
    String? nombreTienda,
  }) {
    _session = MockSession(
      email: email,
      nombre: nombre,
      role: role,
      nombreTienda: nombreTienda ?? 'Mi Bodega',
    );
  }

  void logout() => _session = null;

  UserRole _roleFromEmail(String email) {
    final e = email.toLowerCase();
    if (e.contains('comerciante') ||
        e.contains('vendedor') ||
        e.contains('bodega')) {
      return UserRole.comerciante;
    }
    return UserRole.cliente;
  }

  String _nombreFromEmail(String email) {
    final part = email.split('@').first;
    if (part.isEmpty) return 'Usuario';
    return part[0].toUpperCase() + part.substring(1);
  }
}
