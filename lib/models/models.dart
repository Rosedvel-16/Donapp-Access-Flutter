import 'package:flutter/material.dart';

enum UserRole { cliente, comerciante }

enum OfferFilter { todas, vencenHoy, mejorPrecio }

class Oferta {
  const Oferta({
    required this.id,
    required this.productoNombre,
    required this.tiendaNombre,
    required this.precioNormal,
    required this.precioOferta,
    required this.distanciaKm,
    required this.expiraEn,
    required this.fechaVencimiento,
    this.tiendaId,
    this.categoriaId,
  });

  final String id;
  final String productoNombre;
  final String tiendaNombre;
  final String? tiendaId;
  final String? categoriaId;
  final double precioNormal;
  final double precioOferta;
  final double distanciaKm;
  final String expiraEn;
  final String fechaVencimiento;

  int get descuentoPct =>
      ((1 - precioOferta / precioNormal) * 100).round().clamp(0, 99);

  bool get venceHoy {
    final today = DateTime.now();
    final parts = fechaVencimiento.split('-');
    if (parts.length != 3) return false;
    final d = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    return d.year == today.year && d.month == today.month && d.day == today.day;
  }

  Oferta copyWith({
    String? id,
    String? productoNombre,
    String? tiendaNombre,
    String? tiendaId,
    String? categoriaId,
    double? precioNormal,
    double? precioOferta,
    double? distanciaKm,
    String? expiraEn,
    String? fechaVencimiento,
  }) {
    return Oferta(
      id: id ?? this.id,
      productoNombre: productoNombre ?? this.productoNombre,
      tiendaNombre: tiendaNombre ?? this.tiendaNombre,
      tiendaId: tiendaId ?? this.tiendaId,
      categoriaId: categoriaId ?? this.categoriaId,
      precioNormal: precioNormal ?? this.precioNormal,
      precioOferta: precioOferta ?? this.precioOferta,
      distanciaKm: distanciaKm ?? this.distanciaKm,
      expiraEn: expiraEn ?? this.expiraEn,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
    );
  }
}

class Tienda {
  const Tienda({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.rating,
    required this.ofertasActivas,
    required this.lat,
    required this.lng,
    this.horario = '08:00 - 18:00',
    this.referencia = '',
  });

  final String id;
  final String nombre;
  final String direccion;
  final double rating;
  final int ofertasActivas;
  final double lat;
  final double lng;
  final String horario;
  final String referencia;

  Tienda copyWith({
    String? nombre,
    String? direccion,
    int? ofertasActivas,
    double? lat,
    double? lng,
    String? horario,
    String? referencia,
  }) =>
      Tienda(
        id: id,
        nombre: nombre ?? this.nombre,
        direccion: direccion ?? this.direccion,
        rating: rating,
        ofertasActivas: ofertasActivas ?? this.ofertasActivas,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        horario: horario ?? this.horario,
        referencia: referencia ?? this.referencia,
      );
}

enum ReservaEstado { activa, completada, cancelada }

class Reserva {
  const Reserva({
    required this.id,
    required this.ofertaId,
    required this.productoNombre,
    required this.tiendaNombre,
    required this.tiendaId,
    required this.cantidad,
    required this.estado,
    required this.creadaEn,
    required this.expiraEn,
    required this.clienteNombre,
    required this.precioOferta,
  });

  final String id;
  final String ofertaId;
  final String productoNombre;
  final String tiendaNombre;
  final String tiendaId;
  final int cantidad;
  final ReservaEstado estado;
  final DateTime creadaEn;
  final DateTime expiraEn;
  final String clienteNombre;
  final double precioOferta;

  String get estadoLabel => switch (estado) {
        ReservaEstado.activa => 'ACTIVA',
        ReservaEstado.completada => 'COMPLETADA',
        ReservaEstado.cancelada => 'CANCELADA',
      };

  Duration get tiempoRestante => expiraEn.difference(DateTime.now());

  double get progresoTiempo {
    final total = expiraEn.difference(creadaEn).inSeconds;
    if (total <= 0) return 0;
    final restante = tiempoRestante.inSeconds.clamp(0, total);
    return (1 - restante / total).clamp(0.0, 1.0);
  }

  Reserva copyWith({ReservaEstado? estado}) => Reserva(
        id: id,
        ofertaId: ofertaId,
        productoNombre: productoNombre,
        tiendaNombre: tiendaNombre,
        tiendaId: tiendaId,
        cantidad: cantidad,
        estado: estado ?? this.estado,
        creadaEn: creadaEn,
        expiraEn: expiraEn,
        clienteNombre: clienteNombre,
        precioOferta: precioOferta,
      );
}

class PublishLoteDraft {
  PublishLoteDraft({this.producto = '', this.categoriaId = 'c3'});

  String producto;
  String categoriaId;
}

class Lote {
  const Lote({
    required this.id,
    required this.productoNombre,
    required this.numeroLote,
    required this.cantidad,
    required this.fechaVencimiento,
    required this.precioNormal,
    this.precioOferta,
    required this.estado,
    this.categoriaId,
  });

  final String id;
  final String productoNombre;
  final String numeroLote;
  final int cantidad;
  final String fechaVencimiento;
  final double precioNormal;
  final double? precioOferta;
  final String estado;
  final String? categoriaId;

  Lote copyWith({
    String? productoNombre,
    String? numeroLote,
    int? cantidad,
    String? fechaVencimiento,
    double? precioNormal,
    double? precioOferta,
    String? estado,
    String? categoriaId,
  }) {
    return Lote(
      id: id,
      productoNombre: productoNombre ?? this.productoNombre,
      numeroLote: numeroLote ?? this.numeroLote,
      cantidad: cantidad ?? this.cantidad,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      precioNormal: precioNormal ?? this.precioNormal,
      precioOferta: precioOferta ?? this.precioOferta,
      estado: estado ?? this.estado,
      categoriaId: categoriaId ?? this.categoriaId,
    );
  }
}

class Categoria {
  const Categoria({
    required this.id,
    required this.nombre,
    required this.icon,
    this.keywords = const [],
  });

  final String id;
  final String nombre;
  final IconData icon;
  final List<String> keywords;

  bool matchesProduct(String name) {
    final n = name.toLowerCase();
    return keywords.any((k) => n.contains(k));
  }
}

class Valoracion {
  const Valoracion({
    required this.autor,
    required this.comentario,
    required this.estrellas,
    required this.fecha,
  });

  final String autor;
  final String comentario;
  final int estrellas;
  final String fecha;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.fecha,
    this.leida = false,
  });

  final String id;
  final String titulo;
  final String mensaje;
  final DateTime fecha;
  final bool leida;

  AppNotification markRead() =>
      AppNotification(id: id, titulo: titulo, mensaje: mensaje, fecha: fecha, leida: true);
}

class MockSession {
  MockSession({
    required this.email,
    required this.nombre,
    required this.role,
    this.apellidos = '',
    this.dni = '12345678',
    this.telefono = '999888777',
    this.nombreTienda = 'Bodega La Esquina',
    this.direccionTienda = 'Av. España 123, Trujillo',
    this.horarioTienda = '08:00 - 18:00',
    this.referenciaTienda = 'Frente al parque',
  });

  final String email;
  final String nombre;
  final String apellidos;
  final UserRole role;
  final String dni;
  final String telefono;
  final String nombreTienda;
  final String direccionTienda;
  final String horarioTienda;
  final String referenciaTienda;

  String get nombreCompleto =>
      apellidos.isEmpty ? nombre : '$nombre $apellidos';

  String get avatarLetter =>
      nombre.isNotEmpty ? nombre[0].toUpperCase() : 'U';

  MockSession copyWith({
    String? nombre,
    String? apellidos,
    String? telefono,
    String? nombreTienda,
    String? direccionTienda,
    String? horarioTienda,
    String? referenciaTienda,
  }) =>
      MockSession(
        email: email,
        nombre: nombre ?? this.nombre,
        apellidos: apellidos ?? this.apellidos,
        role: role,
        dni: dni,
        telefono: telefono ?? this.telefono,
        nombreTienda: nombreTienda ?? this.nombreTienda,
        direccionTienda: direccionTienda ?? this.direccionTienda,
        horarioTienda: horarioTienda ?? this.horarioTienda,
        referenciaTienda: referenciaTienda ?? this.referenciaTienda,
      );
}
