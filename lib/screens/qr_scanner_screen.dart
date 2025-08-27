import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';
import '../widgets/glass_morphism.dart';
import '../widgets/qr_result_popup.dart';
import '../services/qr_data_parser.dart';
// Removed unused access control import; validation is handled in the result popup
import '../services/ticket_service.dart';
import '../services/database_service.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  MobileScannerController? controller;
  bool _isFlashOn = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _requestCameraPermission();
    controller = MobileScannerController();
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isDenied) {
      // Show dialog to explain why camera permission is needed
      _showPermissionDialog();
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: GlassMorphism(
            borderRadius: 20,
            padding: const EdgeInsets.all(24),
            blur: 25,
            opacity: 0.15,
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 2,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  'Camera Permission Required',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'This app needs camera permission to scan QR codes. Please grant camera permission in settings to continue.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: GlassButton(
                        text: 'Cancel',
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop(); // Go back to home screen
                        },
                        icon: Icons.close,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GlassButton(
                        text: 'Open Settings',
                        onPressed: () {
                          Navigator.of(context).pop();
                          openAppSettings();
                        },
                        icon: Icons.settings,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _processQRCode(BarcodeCapture barcodeCapture) async {
    if (_isProcessing || barcodeCapture.barcodes.isEmpty) return;
    
    final String qrData = barcodeCapture.barcodes.first.rawValue ?? '';
    if (qrData.isEmpty) return;
    
    setState(() {
      _isProcessing = true;
    });

    // Stop scanner to prevent multiple scans
    await controller?.stop();

    // Add haptic feedback
    HapticFeedback.mediumImpact();

    // Parse the QR code data
    final parsedData = QRDataParser.parseQRData(qrData);

    // Persist scan to history if a user is logged in
    final currentUserId = DatabaseService.getCurrentUserId();
    if (currentUserId != null) {
      try {
        await TicketService.processScanResult(
          userId: currentUserId,
          qrData: qrData,
        );
      } catch (_) {
        // Ignore persistence errors for now; scanning UX should continue
      }
    }

    // Show the result popup
    if (mounted) {
      await showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) => QRResultPopup(qrData: parsedData),
      );
    }

    // Restart scanner and reset processing flag
    if (mounted) {
      await controller?.start();
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _toggleFlash() async {
    if (controller != null) {
      await controller!.toggleTorch();
      setState(() {
        _isFlashOn = !_isFlashOn;
      });
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0B3D),
      appBar: AppBar(
        title: const Text(
          'Scan QR Code',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          GestureDetector(
            onTap: _toggleFlash,
            child: GlassMorphism(
              borderRadius: 12,
              padding: const EdgeInsets.all(8),
              opacity: 0.3,
              margin: const EdgeInsets.only(right: 16),
              child: Icon(
                _isFlashOn ? Icons.flash_on : Icons.flash_off,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Instructions
          GlassMorphism(
            borderRadius: 0,
            padding: const EdgeInsets.all(16),
            opacity: 0.1,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.qr_code_scanner,
                  color: Colors.white.withOpacity(0.8),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Point your camera at a QR code to scan it',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          // QR Scanner View
          Expanded(
            flex: 4,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (controller != null)
                  MobileScanner(
                    controller: controller!,
                    onDetect: _processQRCode,
                  ),
                
                // Glass morphism scanner overlay
                Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.white.withOpacity(0.5),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    children: [
                      // Corner decorations with glass effect
                      Positioned(
                        top: -2,
                        left: -2,
                        child: GlassMorphism(
                          borderRadius: 12,
                          padding: const EdgeInsets.all(8),
                          opacity: 0.3,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: Colors.white, width: 4),
                                left: BorderSide(color: Colors.white, width: 4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: -2,
                        right: -2,
                        child: GlassMorphism(
                          borderRadius: 12,
                          padding: const EdgeInsets.all(8),
                          opacity: 0.3,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: Colors.white, width: 4),
                                right: BorderSide(color: Colors.white, width: 4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -2,
                        left: -2,
                        child: GlassMorphism(
                          borderRadius: 12,
                          padding: const EdgeInsets.all(8),
                          opacity: 0.3,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: Colors.white, width: 4),
                                left: BorderSide(color: Colors.white, width: 4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -2,
                        right: -2,
                        child: GlassMorphism(
                          borderRadius: 12,
                          padding: const EdgeInsets.all(8),
                          opacity: 0.3,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: Colors.white, width: 4),
                                right: BorderSide(color: Colors.white, width: 4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Scanning line animation (optional)
                      if (!_isProcessing)
                        Positioned.fill(
                          child: Center(
                            child: Container(
                              width: 280,
                              height: 2,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    Colors.white.withOpacity(0.8),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                
                // Processing indicator
                if (_isProcessing)
                  GlassMorphism(
                    borderRadius: 20,
                    padding: const EdgeInsets.all(24),
                    blur: 25,
                    opacity: 0.2,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Processing QR Code...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          
          // Bottom Controls with glass morphism
          GlassMorphism(
            borderRadius: 0,
            padding: const EdgeInsets.all(24),
            opacity: 0.1,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Flash toggle button
                    GestureDetector(
                      onTap: _toggleFlash,
                      child: GlassMorphism(
                        borderRadius: 16,
                        padding: const EdgeInsets.all(16),
                        opacity: 0.3,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isFlashOn ? Icons.flash_on : Icons.flash_off,
                              color: Colors.white,
                              size: 28,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Flash',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Scanner status
                    GlassMorphism(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(16),
                      opacity: 0.3,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isProcessing ? Icons.hourglass_empty : Icons.center_focus_strong,
                            color: Colors.white,
                            size: 28,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isProcessing ? 'Processing' : 'Ready',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Help text
                Text(
                  'Make sure the QR code is well-lit and fits within the scanning area',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
