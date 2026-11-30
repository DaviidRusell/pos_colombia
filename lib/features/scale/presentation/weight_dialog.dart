import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/units/units.dart';
import '../../../core/utils/money.dart';
import '../../products/domain/product.dart';
import '../domain/scale_models.dart';
import 'scale_providers.dart';

/// Pide el peso de un producto a granel. Devuelve la cantidad (milésimas).
/// Con la báscula conectada y estable, el peso se llena solo; si no, se
/// escribe a mano.
Future<int?> showWeightDialog(
  BuildContext context, {
  required Product product,
  int? initialQuantity,

  /// Máximo permitido (por ejemplo, el stock disponible). Se muestra.
  int? maxQuantity,

  /// Muestra el stock actual cuando no hay [maxQuantity].
  bool showCurrentStock = false,
  bool showTotal = true,
  String confirmLabel = 'Agregar',
}) {
  return showDialog<int>(
    context: context,
    builder: (_) => WeightDialog(
      product: product,
      initialQuantity: initialQuantity,
      maxQuantity: maxQuantity,
      showCurrentStock: showCurrentStock,
      showTotal: showTotal,
      confirmLabel: confirmLabel,
    ),
  );
}

class WeightDialog extends ConsumerStatefulWidget {
  const WeightDialog({
    super.key,
    required this.product,
    this.initialQuantity,
    this.maxQuantity,
    this.showCurrentStock = false,
    this.showTotal = true,
    this.confirmLabel = 'Agregar',
  });

  final Product product;
  final int? initialQuantity;
  final int? maxQuantity;
  final bool showCurrentStock;
  final bool showTotal;
  final String confirmLabel;

  @override
  ConsumerState<WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends ConsumerState<WeightDialog> {
  late final TextEditingController _input;
  bool _edited = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuantity;
    _input = TextEditingController(
      text: initial == null ? '' : formatQuantity(initial, widget.product.unit),
    );
    _edited = initial != null;
    ref.listenManual(
      scaleSnapshotProvider,
      (_, next) => _onScale(next.value),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// Copia el peso estable de la báscula mientras el usuario no haya escrito.
  void _onScale(ScaleSnapshot? snapshot) {
    final reading = snapshot?.reading;
    if (_edited ||
        snapshot == null ||
        !snapshot.isConnected ||
        reading == null ||
        !reading.stable ||
        reading.grams <= 0) {
      return;
    }
    final unit = widget.product.unit;
    _input.text = formatQuantity(unit.fromGrams(reading.grams), unit);
  }

  void _confirm() {
    final unit = widget.product.unit;
    final quantity = parseQuantity(_input.text, unit);
    if (quantity == null || quantity <= 0) {
      setState(() => _error = 'Ingresa un peso mayor a cero');
      return;
    }
    final max = widget.maxQuantity;
    if (max != null && quantity > max) {
      setState(
        () => _error =
            'Solo hay ${formatQuantityWithUnit(max, unit)} disponibles',
      );
      return;
    }
    Navigator.of(context).pop(quantity);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final unit = product.unit;
    final snapshot = ref.watch(scaleSnapshotProvider).value;
    final reading = snapshot?.reading;

    final String scaleText;
    if (snapshot == null || !snapshot.isConnected) {
      scaleText = 'Báscula no conectada · escribe el peso';
    } else if (reading == null) {
      scaleText = 'Báscula conectada · esperando peso…';
    } else {
      final shown = formatQuantityWithUnit(unit.fromGrams(reading.grams), unit);
      scaleText = 'Báscula: $shown${reading.stable ? '' : ' · estabilizando…'}';
    }

    final max = widget.maxQuantity;
    return AlertDialog(
      title: Text(product.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${formatCop(product.price)} por ${unit.symbol}'),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.scale, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(scaleText)),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _input,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: 'Peso (${unit.symbol})',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) {
              _edited = true;
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _confirm(),
          ),
          if (widget.showTotal)
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _input,
              builder: (_, value, _) {
                final quantity = parseQuantity(value.text, unit);
                if (quantity == null || quantity <= 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Total: ${formatCop(unit.amountFor(product.price, quantity))}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                );
              },
            ),
          if (max != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Disponible: ${formatQuantityWithUnit(max, unit)}'),
            )
          else if (widget.showCurrentStock)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Stock actual: ${formatQuantityWithUnit(product.stock, unit)}',
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _confirm, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
