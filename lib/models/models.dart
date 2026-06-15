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
  });

  final String id;
  final String nombre;
  final String direccion;
  final double rating;
  final int ofertasActivas;
  final double lat;
  final double lng;

  Tienda copyWith({int? ofertasActivas}) => Tienda(
        id: id,
        nombre: nombre,
        direccion: direccion,
        rating: rating,
        ofertasActivas: ofertasActivas ?? this.ofertasActivas,
        lat: lat,
        lng: lng,
      );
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
    this.dni = '12345678',
    this.telefono = '999888777',
    this.nombreTienda = 'Bodega La Esquina',
  });

  final String email;
  final String nombre;
  final UserRole role;
  final String dni;
  final String telefono;
  final String nombreTienda;

  String get avatarLetter =>
      nombre.isNotEmpty ? nombre[0].toUpperCase() : 'U';
}
