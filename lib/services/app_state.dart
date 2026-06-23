import 'package:flutter/foundation.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import 'auth_service.dart';
import 'notification_service.dart';
import 'preferences_service.dart';

class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  List<Oferta> ofertas = List.from(MockData.ofertasIniciales);
  List<Lote> lotes = List.from(MockData.lotesIniciales);
  List<Tienda> tiendas = List.from(MockData.tiendasIniciales);
  List<Valoracion> valoraciones = List.from(MockData.valoracionesIniciales);
  List<AppNotification> notifications = [];
  List<Reserva> reservas = List.from(MockData.reservasIniciales);

  final PublishLoteDraft publishDraft = PublishLoteDraft();

  OfferFilter offerFilter = OfferFilter.todas;
  String searchQuery = '';
  String? selectedCategoriaId;

  int ofertasVistas = 0;
  final Set<String> tiendasVisitadas = {};
  final Set<String> ofertasVistasIds = {};
  int clientesAlcanzados = 24;

  bool isRefreshing = false;

  List<Reserva> get misReservas {
    final nombre = AuthService.instance.session?.nombreCompleto ?? '';
    return reservas.where((r) => r.clienteNombre == nombre).toList()
      ..sort((a, b) => b.creadaEn.compareTo(a.creadaEn));
  }

  List<Reserva> get reservasComerciante {
    final tienda = AuthService.instance.session?.nombreTienda ?? '';
    return reservas
        .where((r) => r.tiendaNombre == tienda || r.tiendaId == 't2')
        .toList()
      ..sort((a, b) => b.creadaEn.compareTo(a.creadaEn));
  }

  int get reservasActivas =>
      misReservas.where((r) => r.estado == ReservaEstado.activa).length;

  int get ofertasAprovechadas =>
      misReservas.where((r) => r.estado == ReservaEstado.completada).length;

  double get ahorroEsteMes {
    return misReservas
        .where((r) => r.estado == ReservaEstado.completada)
        .fold(0.0, (sum, r) => sum + r.precioOferta * r.cantidad * 0.3);
  }

  List<Oferta> get filteredOfertas {
    var list = List<Oferta>.from(ofertas);

    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list
          .where((o) =>
              o.productoNombre.toLowerCase().contains(q) ||
              o.tiendaNombre.toLowerCase().contains(q))
          .toList();
    }

    if (selectedCategoriaId != null) {
      list = list.where((o) => o.categoriaId == selectedCategoriaId).toList();
    }

    switch (offerFilter) {
      case OfferFilter.vencenHoy:
        list = list.where((o) => o.venceHoy).toList();
      case OfferFilter.mejorPrecio:
        list.sort((a, b) => b.descuentoPct.compareTo(a.descuentoPct));
      case OfferFilter.todas:
        break;
    }

    return list;
  }

  int get unreadNotifications => notifications.where((n) => !n.leida).length;

  void setOfferFilter(OfferFilter filter) {
    offerFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void setCategoria(String? categoriaId) {
    selectedCategoriaId = selectedCategoriaId == categoriaId ? null : categoriaId;
    notifyListeners();
  }

  Future<void> refreshOfertas() async {
    isRefreshing = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 800));
    isRefreshing = false;
    _pushNotification(
      'Ofertas actualizadas',
      'Se encontraron ${ofertas.length} ofertas activas cerca de ti.',
      system: PreferencesService.instance.notifOfertasCercanas,
    );
    notifyListeners();
  }

  void recordOfertaView(Oferta oferta) {
    if (!ofertasVistasIds.contains(oferta.id)) {
      ofertasVistasIds.add(oferta.id);
      ofertasVistas++;
      notifyListeners();
    }
  }

  void recordTiendaVisit(String tiendaId) {
    if (tiendasVisitadas.add(tiendaId)) {
      notifyListeners();
    }
  }

  Reserva? reservarOferta(Oferta oferta, {int cantidad = 1}) {
    final session = AuthService.instance.session;
    if (session == null) return null;

    final id = 'r${DateTime.now().millisecondsSinceEpoch}';
    final ahora = DateTime.now();
    final reserva = Reserva(
      id: id,
      ofertaId: oferta.id,
      productoNombre: oferta.productoNombre,
      tiendaNombre: oferta.tiendaNombre,
      tiendaId: oferta.tiendaId ?? 't1',
      cantidad: cantidad,
      estado: ReservaEstado.activa,
      creadaEn: ahora,
      expiraEn: ahora.add(const Duration(hours: 2)),
      clienteNombre: session.nombreCompleto,
      precioOferta: oferta.precioOferta,
    );
    reservas.insert(0, reserva);

    _pushNotification(
      'Reserva registrada',
      '${cantidad}x ${oferta.productoNombre} en ${oferta.tiendaNombre} — recoge antes de 2 horas.',
      system: true,
    );
    notifyListeners();
    return reserva;
  }

  void marcarReservaEntregada(String reservaId) {
    final i = reservas.indexWhere((r) => r.id == reservaId);
    if (i < 0) return;
    reservas[i] = reservas[i].copyWith(estado: ReservaEstado.completada);
    _pushNotification(
      'Entrega confirmada',
      'La reserva ${reservas[i].productoNombre} fue entregada.',
      system: true,
    );
    notifyListeners();
  }

  void cancelarReserva(String reservaId) {
    final i = reservas.indexWhere((r) => r.id == reservaId);
    if (i < 0) return;
    reservas[i] = reservas[i].copyWith(estado: ReservaEstado.cancelada);
    notifyListeners();
  }

  void updateTienda(String tiendaId, {
    String? nombre,
    String? direccion,
    String? horario,
    String? referencia,
    double? lat,
    double? lng,
  }) {
    final i = tiendas.indexWhere((t) => t.id == tiendaId);
    if (i >= 0) {
      tiendas[i] = tiendas[i].copyWith(
        nombre: nombre,
        direccion: direccion,
        horario: horario,
        referencia: referencia,
        lat: lat,
        lng: lng,
      );
    }

    if (nombre != null) {
      ofertas = ofertas.map((o) {
        if (o.tiendaId == tiendaId) {
          return o.copyWith(tiendaNombre: nombre);
        }
        return o;
      }).toList();
    }

    AuthService.instance.updateTiendaInfo(
      nombreTienda: nombre,
      direccionTienda: direccion,
      horarioTienda: horario,
      referenciaTienda: referencia,
    );
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final i = notifications.indexWhere((n) => n.id == id);
    if (i >= 0) {
      notifications[i] = notifications[i].markRead();
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    notifications = notifications.map((n) => n.markRead()).toList();
    notifyListeners();
  }

  void _pushNotification(String titulo, String mensaje, {bool system = true}) {
    notifications.insert(
      0,
      AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        titulo: titulo,
        mensaje: mensaje,
        fecha: DateTime.now(),
      ),
    );
    if (system && PreferencesService.instance.notifOfertasCercanas) {
      NotificationService.instance.show(
        title: titulo,
        body: mensaje,
        playSound: PreferencesService.instance.notifSonido,
      );
    }
  }

  void publishLote({
    required String producto,
    required double precioNormal,
    required double? precioOferta,
    required int cantidad,
    required String fechaVencimiento,
    String categoriaId = 'c3',
  }) {
    final id = 'l${DateTime.now().millisecondsSinceEpoch}';
    final estado = precioOferta != null && precioOferta > 0 ? 'en_oferta' : 'disponible';
    final tiendaNombre = AuthService.instance.session?.nombreTienda ?? 'Bodega La Esquina';
    final lote = Lote(
      id: id,
      productoNombre: producto,
      numeroLote: 'L-${1000 + lotes.length}',
      cantidad: cantidad,
      fechaVencimiento: fechaVencimiento,
      precioNormal: precioNormal,
      precioOferta: precioOferta,
      estado: estado,
      categoriaId: categoriaId,
    );
    lotes.insert(0, lote);

    if (estado == 'en_oferta') {
      final oferta = Oferta(
        id: 'o$id',
        productoNombre: producto,
        tiendaNombre: tiendaNombre,
        tiendaId: 't2',
        categoriaId: categoriaId,
        precioNormal: precioNormal,
        precioOferta: precioOferta!,
        distanciaKm: 0.5,
        expiraEn: _expiraTexto(fechaVencimiento),
        fechaVencimiento: fechaVencimiento,
      );
      ofertas.insert(0, oferta);
      clientesAlcanzados++;
      _pushNotification(
        'Nueva oferta publicada',
        '$producto a S/ ${precioOferta.toStringAsFixed(2)} — visible para clientes cercanos.',
        system: false,
      );
      _pushNotification(
        'Oferta relámpago cerca',
        '$producto con ${oferta.descuentoPct}% de descuento en $tiendaNombre.',
        system: PreferencesService.instance.notifOfertasCercanas,
      );
    }

    _syncTiendaOfertasCount();
    notifyListeners();
  }

  void updateLote(String id, {int? cantidad, double? precioNormal, double? precioOferta}) {
    final i = lotes.indexWhere((l) => l.id == id);
    if (i < 0) return;

    final cant = cantidad ?? lotes[i].cantidad;
    final pNormal = precioNormal ?? lotes[i].precioNormal;
    final pOferta = precioOferta ?? lotes[i].precioOferta;

    String estado;
    if (cant <= 0) {
      estado = 'agotado';
    } else if (pOferta != null && pOferta > 0) {
      estado = 'en_oferta';
    } else {
      estado = 'disponible';
    }

    lotes[i] = lotes[i].copyWith(
      cantidad: cant,
      precioNormal: pNormal,
      precioOferta: pOferta,
      estado: estado,
    );

    final tiendaNombre = AuthService.instance.session?.nombreTienda ?? 'Bodega La Esquina';
    final oi = ofertas.indexWhere((o) => o.id == 'o$id');
    if (estado == 'en_oferta' && pOferta != null) {
      final lote = lotes[i];
      if (oi >= 0) {
        ofertas[oi] = ofertas[oi].copyWith(
          precioNormal: pNormal,
          precioOferta: pOferta,
          productoNombre: lote.productoNombre,
        );
      } else {
        ofertas.insert(
          0,
          Oferta(
            id: 'o$id',
            productoNombre: lote.productoNombre,
            tiendaNombre: tiendaNombre,
            tiendaId: 't2',
            categoriaId: lote.categoriaId,
            precioNormal: pNormal,
            precioOferta: pOferta,
            distanciaKm: 0.5,
            expiraEn: _expiraTexto(lote.fechaVencimiento),
            fechaVencimiento: lote.fechaVencimiento,
          ),
        );
      }
    } else if (oi >= 0) {
      ofertas.removeAt(oi);
    }

    _syncTiendaOfertasCount();
    notifyListeners();
  }

  void deleteLote(String id) {
    lotes.removeWhere((l) => l.id == id);
    ofertas.removeWhere((o) => o.id == 'o$id');
    _syncTiendaOfertasCount();
    notifyListeners();
  }

  void marcarAgotado(String id) => updateLote(id, cantidad: 0);

  void addValoracion({required String autor, required String comentario, required int estrellas}) {
    valoraciones.insert(
      0,
      Valoracion(autor: autor, comentario: comentario, estrellas: estrellas, fecha: 'Ahora'),
    );
    notifyListeners();
  }

  void checkVencimientosProximos() {
    if (!PreferencesService.instance.notifVencimiento) return;
    final now = DateTime.now();
    for (final lote in lotes) {
      if (lote.estado == 'agotado') continue;
      final parts = lote.fechaVencimiento.split('-');
      if (parts.length != 3) continue;
      final vence = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      final diff = vence.difference(now).inDays;
      if (diff >= 0 && diff <= 2) {
        _pushNotification(
          'Producto por vencer',
          '${lote.productoNombre} (lote ${lote.numeroLote}) vence en $diff día(s).',
          system: true,
        );
        return;
      }
    }
  }

  void _syncTiendaOfertasCount() {
    tiendas = tiendas.map((t) {
      final count = ofertas.where((o) => o.tiendaId == t.id).length;
      return t.copyWith(ofertasActivas: count > 0 ? count : t.ofertasActivas);
    }).toList();
  }

  String _expiraTexto(String fecha) {
    final parts = fecha.split('-');
    if (parts.length != 3) return 'Próximo a vencer';
    final vence = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    final diff = vence.difference(DateTime.now()).inDays;
    if (diff <= 0) return 'Expira hoy';
    if (diff == 1) return 'Expira mañana';
    return 'Expira en ${diff}d';
  }

  String categoriaForProduct(String name) {
    for (final c in MockData.categorias) {
      if (c.matchesProduct(name)) return c.id;
    }
    return 'c3';
  }
}
