import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/preferences_service.dart';
import '../theme/app_colors.dart';
import 'common_widgets.dart';

Future<int?> showReservaCantidadDialog(BuildContext context, Oferta oferta) {
  var cantidad = 1;
  final maxCantidad = 10;

  return showDialog<int>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        backgroundColor: AppColors.bg,
        title: const Text('Reservar Producto', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              oferta.productoNombre,
              style: const TextStyle(color: AppColors.primaryFixed, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              '¿Cuántas unidades deseas asegurar?',
              style: TextStyle(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _QtyButton(
                  label: '-',
                  onPressed: cantidad > 1 ? () => setState(() => cantidad--) : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    '$cantidad',
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 36, fontWeight: FontWeight.bold),
                  ),
                ),
                _QtyButton(
                  label: '+',
                  onPressed: cantidad < maxCantidad ? () => setState(() => cantidad++) : null,
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: AppColors.error)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, cantidad),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryFixed, foregroundColor: AppColors.bg),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    ),
  );
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.label, this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: onPressed != null ? AppColors.primaryFixed : AppColors.textMuted,
          foregroundColor: AppColors.bg,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

Future<void> confirmarReservaOferta(BuildContext context, Oferta oferta) async {
  final cantidad = await showReservaCantidadDialog(context, oferta);
  if (cantidad == null || !context.mounted) return;

  final prefs = PreferencesService.instance;
  if (prefs.sounds) SystemSound.play(SystemSoundType.click);
  if (prefs.vibration) HapticFeedback.mediumImpact();

  final reserva = AppState.instance.reservarOferta(oferta, cantidad: cantidad);
  if (!context.mounted || reserva == null) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Reservaste ${cantidad}x ${oferta.productoNombre}')),
  );
}

Future<void> showQrReservaDialog(BuildContext context, Reserva reserva) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _QrReservaDialog(reserva: reserva),
  );
}

class _QrReservaDialog extends StatefulWidget {
  const _QrReservaDialog({required this.reserva});
  final Reserva reserva;

  @override
  State<_QrReservaDialog> createState() => _QrReservaDialogState();
}

class _QrReservaDialogState extends State<_QrReservaDialog> {
  Timer? _timer;
  late Reserva _reserva;

  @override
  void initState() {
    super.initState();
    _reserva = widget.reserva;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final updated = AppState.instance.reservas.firstWhere(
        (r) => r.id == _reserva.id,
        orElse: () => _reserva,
      );
      if (updated.estado == ReservaEstado.completada) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Reserva entregada con éxito!')),
        );
        return;
      }
      setState(() => _reserva = updated);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final restante = _reserva.tiempoRestante;
    final tiempoTexto = restante.isNegative ? '00:00:00' : _formatDuration(restante);

    return AlertDialog(
      backgroundColor: AppColors.surface,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          QrImageView(
            data: _reserva.id,
            size: 200,
            backgroundColor: Colors.white,
          ),
          const SizedBox(height: 16),
          Text(
            "Muestra este código en '${_reserva.tiendaNombre}' para recoger tu ${_reserva.productoNombre}.",
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Text(
            tiempoTexto,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Text('Tiempo restante para recoger', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: _reserva.progresoTiempo,
            color: AppColors.primaryFixed,
            backgroundColor: AppColors.surfaceVariant,
          ),
        ],
      ),
      actions: [
        DonappPrimaryButton(
          label: 'Cerrar',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

Future<bool?> showConfirmarEntregaDialog(BuildContext context, Reserva reserva) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: AppColors.primaryFixed, shape: BoxShape.circle),
            child: const Icon(Icons.local_shipping_outlined, color: AppColors.bg, size: 32),
          ),
          const SizedBox(height: 16),
          const Text('Confirmar Entrega', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
            '¿Entregar ${reserva.cantidad}x ${reserva.productoNombre} a ${reserva.clienteNombre}?',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, foregroundColor: AppColors.bg),
          child: const Text('Entregar'),
        ),
      ],
    ),
  );
}

Future<bool> showCaptchaDialog(BuildContext context) async {
  var checked = false;
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        backgroundColor: AppColors.bg,
        title: const Text('Verificación de seguridad'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.inputStroke),
              ),
              child: const Row(
                children: [
                  Icon(Icons.security, color: AppColors.primaryFixed),
                  SizedBox(width: 12),
                  Expanded(child: Text('Confirma que no eres un robot', style: TextStyle(color: AppColors.textPrimary))),
                ],
              ),
            ),
            CheckboxListTile(
              value: checked,
              activeColor: AppColors.primaryFixed,
              checkColor: AppColors.bg,
              title: const Text('No soy un robot', style: TextStyle(color: AppColors.textPrimary)),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (v) => setState(() => checked = v ?? false),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: checked ? () => Navigator.pop(ctx, true) : null,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryFixed, foregroundColor: AppColors.bg),
            child: const Text('Continuar'),
          ),
        ],
      ),
    ),
  );
  return result ?? false;
}

String formatReservaTimer(Duration d) {
  if (d.isNegative) return '00:00';
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (d.inHours > 0) {
    return '${d.inHours.toString().padLeft(2, '0')}:$m';
  }
  return '$m:$s';
}
