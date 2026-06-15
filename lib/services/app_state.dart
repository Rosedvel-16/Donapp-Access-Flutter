import 'package:flutter/foundation.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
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

  OfferFilter offerFilter = OfferFilter.todas;
  String searchQuery = '';
  String? selectedCategoriaId;

  int ofertasVistas = 0;
  int reservasActivas = 0;
  final Set<String> tiendasVisitadas = {};
  final Set<String> ofertasVistasIds = {};
  int clientesAlcanzados = 24;

  bool isRefreshing = false;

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

  void reservarOferta(Oferta oferta) {
    reservasActivas++;
    _pushNotification(
      'Reserva registrada',
      '${oferta.productoNombre} en ${oferta.tiendaNombre} — recoge antes del vencimiento.',
      system: true,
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
        tiendaNombre: 'Bodega La Esquina',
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
        '$producto con ${oferta.descuentoPct}% de descuento en Bodega La Esquina.',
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
            tiendaNombre: 'Bodega La Esquina',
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
