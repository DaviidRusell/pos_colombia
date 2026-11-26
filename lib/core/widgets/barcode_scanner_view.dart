import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Vista de cámara que entrega códigos de barras ya filtrados.
/// Ignora lecturas mientras [paused] sea true y repeticiones del mismo
/// código en menos de [repeatDelay].
class BarcodeScannerView extends StatefulWidget {
  const BarcodeScannerView({
    super.key,
    required this.onScanned,
    this.paused = false,
    this.repeatDelay = const Duration(seconds: 2),
  });

  final void Function(String code) onScanned;
  final bool paused;
  final Duration repeatDelay;

  @override
  State<BarcodeScannerView> createState() => _BarcodeScannerViewState();
}

class _BarcodeScannerViewState extends State<BarcodeScannerView>
    with WidgetsBindingObserver {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  String? _lastCode;
  DateTime _lastAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _safely(_controller.start);
      case AppLifecycleState.inactive:
        _safely(_controller.stop);
      default:
        break;
    }
  }

  Future<void> _safely(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // La cámara puede estar ya iniciada o sin permiso; no es crítico.
    }
  }

  void _onDetect(BarcodeCapture capture) {
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || code.isEmpty || widget.paused) return;
    final now = DateTime.now();
    if (code == _lastCode && now.difference(_lastAt) < widget.repeatDelay) {
      return;
    }
    _lastCode = code;
    _lastAt = now;
    HapticFeedback.mediumImpact();
    widget.onScanned(code);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(controller: _controller, onDetect: _onDetect),
        Center(
          child: Container(
            width: 260,
            height: 140,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white70, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: IconButton.filledTonal(
            tooltip: 'Linterna',
            icon: const Icon(Icons.flashlight_on),
            onPressed: () => _safely(_controller.toggleTorch),
          ),
        ),
      ],
    );
  }
}
