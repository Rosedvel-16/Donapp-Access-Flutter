import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/preferences_service.dart';
import '../theme/app_colors.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.oferta,
    this.compact = true,
    this.onTap,
    this.onReserve,
  });

  final Oferta oferta;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onReserve;

  @override
  Widget build(BuildContext context) {
    final imageSize = compact ? 100.0 : 108.0;
    final semanticsLabel = PreferencesService.instance.talkback
        ? '${oferta.productoNombre}, ${oferta.tiendaNombre}, '
            'precio oferta ${oferta.precioOferta.toStringAsFixed(2)} soles, '
            'descuento ${oferta.descuentoPct} por ciento, '
            'a ${oferta.distanciaKm} kilómetros'
        : null;

    return Semantics(
      label: semanticsLabel,
      button: onTap != null,
      child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: compact ? 320 : double.infinity,
        margin: EdgeInsets.only(right: compact ? 12 : 0, bottom: compact ? 0 : 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: imageSize,
              height: imageSize,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.bakery_dining, size: 40, color: AppColors.primaryFixed),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    oferta.productoNombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    oferta.tiendaNombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'S/ ${oferta.precioNormal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          decoration: TextDecoration.lineThrough,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '-${oferta.descuentoPct}%',
                          style: const TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'S/ ${oferta.precioOferta.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppColors.primaryFixed,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 13, color: AppColors.blue),
                      Text(
                        ' ${oferta.distanciaKm} km',
                        style: const TextStyle(color: AppColors.blue, fontSize: 12),
                      ),
                      const Spacer(),
                      if (onReserve != null)
                        GestureDetector(
                          onTap: onReserve,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryFixed.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Reservar',
                              style: TextStyle(
                                color: AppColors.primaryFixed,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                      else
                        Flexible(
                          child: Text(
                            oferta.expiraEn.replaceAll('\n', ' '),
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.warning, fontSize: 11),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class StoreCard extends StatelessWidget {
  const StoreCard({super.key, required this.tienda, this.onTap});

  final Tienda tienda;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 152,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.inputStroke),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storefront, color: AppColors.primaryFixed, size: 28),
            const SizedBox(height: 6),
            Text(
              tienda.nombre,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 13,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.star, color: AppColors.primaryFixed, size: 13),
                Text(
                  ' ${tienda.rating}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '${tienda.ofertasActivas} ofertas',
              style: const TextStyle(color: AppColors.success, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class LoteCard extends StatelessWidget {
  const LoteCard({super.key, required this.lote, this.onTap});

  final Lote lote;
  final VoidCallback? onTap;

  Color get _estadoColor {
    switch (lote.estado) {
      case 'en_oferta':
        return AppColors.success;
      case 'agotado':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lote.productoNombre,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Lote ${lote.numeroLote}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Stock: ${lote.cantidad} · Vence: ${lote.fechaVencimiento}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _estadoColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    lote.estado.replaceAll('_', ' ').toUpperCase(),
                    style: TextStyle(color: _estadoColor, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  lote.precioOferta != null
                      ? 'S/ ${lote.precioOferta!.toStringAsFixed(2)}'
                      : 'S/ ${lote.precioNormal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppColors.primaryFixed,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class FilterChipRow extends StatelessWidget {
  const FilterChipRow({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == selectedIndex;
          return Padding(
            padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
            child: GestureDetector(
              onTap: () => onSelected(i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: active ? AppColors.primaryFixed : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active ? AppColors.primaryFixed : AppColors.inputStroke,
                  ),
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    color: active ? AppColors.bg : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: active ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
