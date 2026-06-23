import 'package:flutter/material.dart';
import '../models/models.dart';

abstract final class MockData {
  static const trujilloLat = -8.1116;
  static const trujilloLng = -79.0287;

  static const ofertasIniciales = [
    Oferta(
      id: '1',
      productoNombre: 'Pan blanco Bimbo',
      tiendaNombre: 'Bodega El Chamo',
      tiendaId: 't1',
      categoriaId: 'c2',
      precioNormal: 5.0,
      precioOferta: 2.0,
      distanciaKm: 0.3,
      expiraEn: 'Expira en 2h 30 min',
      fechaVencimiento: '2026-06-16',
    ),
    Oferta(
      id: '2',
      productoNombre: 'Leche Gloria 1L',
      tiendaNombre: 'Bodega La Esquina',
      tiendaId: 't2',
      categoriaId: 'c1',
      precioNormal: 4.5,
      precioOferta: 2.8,
      distanciaKm: 0.8,
      expiraEn: 'Expira en 5h',
      fechaVencimiento: '2026-06-15',
    ),
    Oferta(
      id: '3',
      productoNombre: 'Arroz Extra 1kg',
      tiendaNombre: 'Mini Market Sol',
      tiendaId: 't3',
      categoriaId: 'c3',
      precioNormal: 5.5,
      precioOferta: 3.2,
      distanciaKm: 1.2,
      expiraEn: 'Expira hoy',
      fechaVencimiento: '2026-06-12',
    ),
    Oferta(
      id: '4',
      productoNombre: 'Atún en conserva',
      tiendaNombre: 'Bodega El Chamo',
      tiendaId: 't1',
      categoriaId: 'c6',
      precioNormal: 3.8,
      precioOferta: 1.9,
      distanciaKm: 0.3,
      expiraEn: 'Expira en 1d',
      fechaVencimiento: '2026-06-17',
    ),
  ];

  static const tiendasIniciales = [
    Tienda(
      id: 't1',
      nombre: 'Bodega El Chamo',
      direccion: 'Av. España 123, Trujillo',
      rating: 4.5,
      ofertasActivas: 2,
      lat: -8.1098,
      lng: -79.0312,
    ),
    Tienda(
      id: 't2',
      nombre: 'Bodega La Esquina',
      direccion: 'Jr. Pizarro 456',
      rating: 4.2,
      ofertasActivas: 1,
      lat: -8.1134,
      lng: -79.0265,
    ),
    Tienda(
      id: 't3',
      nombre: 'Mini Market Sol',
      direccion: 'Av. América Norte 789',
      rating: 4.8,
      ofertasActivas: 1,
      lat: -8.1089,
      lng: -79.0241,
    ),
  ];

  static const lotesIniciales = [
    Lote(
      id: 'l1',
      productoNombre: 'Arroz Extra',
      numeroLote: 'L-9921',
      cantidad: 45,
      fechaVencimiento: '2026-12-20',
      precioNormal: 5.5,
      precioOferta: 3.2,
      estado: 'en_oferta',
      categoriaId: 'c3',
    ),
    Lote(
      id: 'l2',
      productoNombre: 'Leche Entera',
      numeroLote: 'L-8840',
      cantidad: 12,
      fechaVencimiento: '2026-06-15',
      precioNormal: 4.2,
      estado: 'disponible',
      categoriaId: 'c1',
    ),
    Lote(
      id: 'l3',
      productoNombre: 'Aceite de Girasol',
      numeroLote: 'L-7712',
      cantidad: 0,
      fechaVencimiento: '2026-11-10',
      precioNormal: 12.0,
      precioOferta: 8.5,
      estado: 'agotado',
      categoriaId: 'c3',
    ),
    Lote(
      id: 'l4',
      productoNombre: 'Atún en Conserva',
      numeroLote: 'L-5532',
      cantidad: 120,
      fechaVencimiento: '2026-01-05',
      precioNormal: 3.8,
      precioOferta: 1.9,
      estado: 'en_oferta',
      categoriaId: 'c6',
    ),
  ];

  static const categorias = [
    Categoria(
      id: 'c1',
      nombre: 'Lácteos',
      icon: Icons.water_drop_outlined,
      keywords: ['leche', 'yogur', 'queso', 'mantequilla'],
    ),
    Categoria(
      id: 'c2',
      nombre: 'Panadería',
      icon: Icons.bakery_dining_outlined,
      keywords: ['pan', 'bimbo', 'galleta', 'tostada'],
    ),
    Categoria(
      id: 'c3',
      nombre: 'Abarrotes',
      icon: Icons.shopping_basket_outlined,
      keywords: ['arroz', 'aceite', 'fideo', 'azúcar'],
    ),
    Categoria(
      id: 'c4',
      nombre: 'Bebidas',
      icon: Icons.local_drink_outlined,
      keywords: ['gaseosa', 'jugo', 'agua', 'bebida'],
    ),
    Categoria(
      id: 'c5',
      nombre: 'Snacks',
      icon: Icons.fastfood_outlined,
      keywords: ['snack', 'papa', 'chizitos', 'galleta'],
    ),
    Categoria(
      id: 'c6',
      nombre: 'Enlatados',
      icon: Icons.inventory_2_outlined,
      keywords: ['atún', 'conserva', 'enlatado', 'sardina'],
    ),
  ];

  static const valoracionesIniciales = [
    Valoracion(
      autor: 'María G.',
      comentario: 'Excelente precio y producto en buen estado.',
      estrellas: 5,
      fecha: 'Hace 2 días',
    ),
    Valoracion(
      autor: 'Carlos R.',
      comentario: 'Muy cerca de mi casa, fácil de encontrar.',
      estrellas: 4,
      fecha: 'Hace 1 semana',
    ),
    Valoracion(
      autor: 'Ana L.',
      comentario: 'Buena atención en la bodega.',
      estrellas: 5,
      fecha: 'Hace 2 semanas',
    ),
  ];

  static const productosCatalogo = [
    'Pan integral',
    'Arroz Extra',
    'Leche Entera',
    'Atún en Conserva',
    'Aceite de Girasol',
  ];

  static List<Reserva> get reservasIniciales {
    final now = DateTime.now();
    return [
      Reserva(
        id: 'r-demo-1',
        ofertaId: '2',
        productoNombre: 'Leche Gloria 1L',
        tiendaNombre: 'Bodega La Esquina',
        tiendaId: 't2',
        cantidad: 1,
        estado: ReservaEstado.activa,
        creadaEn: now.subtract(const Duration(minutes: 15)),
        expiraEn: now.add(const Duration(hours: 1, minutes: 45)),
        clienteNombre: 'Juan Pérez',
        precioOferta: 2.8,
      ),
    ];
  }
}
