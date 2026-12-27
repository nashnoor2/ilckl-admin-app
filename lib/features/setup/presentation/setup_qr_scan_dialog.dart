import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/config/app_env.dart';
import '../../../core/utils/setup_qr_parser.dart';
import '../../../l10n/app_localizations.dart';

class SetupQrScanDialog extends StatefulWidget {
  const SetupQrScanDialog({
    super.key,
    required this.defaultBaseUrl,
  });

  final String defaultBaseUrl;

  @override
  State<SetupQrScanDialog> createState() => _SetupQrScanDialogState();
}

class _SetupQrScanDialogState extends State<SetupQrScanDialog> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _handled = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || raw.trim().isEmpty) continue;
      final parsed = SetupQrParser.parse(
        raw,
        defaultBaseUrl: AppEnv.normalizeApiBaseUrl(widget.defaultBaseUrl),
      );
      if (parsed != null) {
        _handled = true;
        Navigator.of(context).pop(parsed);
        return;
      } else {
        setState(() {
          _error = AppLocalizations.of(context).setupQrInvalid;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.scanSetupQr),
          actions: [
            IconButton(
              tooltip: l10n.torchTooltip,
              icon: const Icon(Icons.flash_on_rounded),
              onPressed: _controller.toggleTorch,
            ),
          ],
        ),
        body: Stack(
          children: [
            MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
              errorBuilder: (context, error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.videocam_off_rounded, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        l10n.cameraUnavailableTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.cameraUnavailableSubtitle,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: Colors.black.withValues(alpha: 0.72),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _error ?? l10n.scanSetupQrHint,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _error != null ? const Color(0xFFFDA4AF) : Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
