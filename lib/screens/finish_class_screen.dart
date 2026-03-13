import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FinishClassScreen extends StatefulWidget {
  const FinishClassScreen({super.key});

  @override
  State<FinishClassScreen> createState() => _FinishClassScreenState();
}

class _FinishClassScreenState extends State<FinishClassScreen> {
    bool _isScanning = false;
  String qrValue = '';
  String gpsValue = '';
  final learnController = TextEditingController();
  final feedbackController = TextEditingController();

  Future<void> _scanQR() async {
    _isScanning = false;
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (context) => Builder(
          builder: (scanContext) => Scaffold(
            appBar: AppBar(title: const Text('Scan QR Code')),
            body: MobileScanner(
              onDetect: (capture) {
                if (_isScanning) return;
                final barcodes = capture.barcodes;
                if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                  _isScanning = true;
                  Navigator.of(scanContext).pop(barcodes.first.rawValue);
                }
              },
              overlayBuilder: (context, constraints) {
                final size = constraints.biggest;
                final scanWindowSize = size.width * 0.65;
                return Stack(
                  children: [
                    Container(color: Colors.black.withOpacity(0.35)),
                    Center(
                      child: Container(
                        width: scanWindowSize,
                        height: scanWindowSize,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border.all(color: Colors.white, width: 3),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _ScanWindowPainter(scanWindowSize),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    if (result != null) {
      setState(() {
        qrValue = result;
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('QR Code scanned!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Finish Class'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFe0f7fa), Color(0xFFe8f5e9)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              elevation: 14,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(colors: [Colors.green.shade200, Colors.green.shade400]),
                            ),
                            padding: const EdgeInsets.all(18),
                            child: Icon(Icons.emoji_events, size: 48, color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          Text('Class Reflection', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade800)),
                          const SizedBox(height: 4),
                          Text('Finish your class and reflect!', style: TextStyle(color: Colors.blueGrey, fontSize: 15)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    // QR Code
                    Text('1. Scan QR Code', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 8),
                    Stack(
                      children: [
                        TextField(
                          readOnly: true,
                          controller: TextEditingController(text: qrValue),
                          decoration: InputDecoration(
                            hintText: 'Scan QR Code',
                            prefixIcon: const Icon(Icons.qr_code, color: Color(0xFF00C853)),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.qr_code_scanner, color: Color(0xFF00C853)),
                              onPressed: _scanQR,
                              tooltip: 'Scan QR Code',
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: const BorderSide(color: Color(0xFF00C853), width: 2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: const BorderSide(color: Color(0xFF00C853), width: 2),
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                            fillColor: Colors.white,
                            filled: true,
                          ),
                          style: const TextStyle(fontSize: 16, color: Color(0xFF00C853)),
                          onTap: _scanQR,
                        ),
                        if (qrValue.isNotEmpty)
                          Positioned(
                            right: 48,
                            top: 0,
                            bottom: 0,
                            child: IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                setState(() {
                                  qrValue = '';
                                });
                              },
                              tooltip: 'Clear',
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    // GPS
                    Text('2. Get GPS Location', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.gps_fixed, color: Color(0xFF00B0FF)),
                      label: Text(
                        gpsValue.isEmpty ? 'Get Current Location' : 'GPS: $gpsValue',
                        style: const TextStyle(fontSize: 16, color: Color(0xFF00B0FF)),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF00B0FF), width: 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        setState(() {
                          gpsValue = '13.7563,100.5018';
                        });
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('GPS location received!')));
                      },
                    ),
                    const SizedBox(height: 26),
                    // What did you learn
                    Text('3. What did you learn today?', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: learnController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'What did you learn today?',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        prefixIcon: const Icon(Icons.menu_book, color: Color(0xFF00C853)),
                        filled: true,
                        fillColor: Colors.green.shade50,
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Feedback
                    Text('4. Feedback', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: feedbackController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Feedback',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        prefixIcon: const Icon(Icons.feedback_outlined, color: Color(0xFF00C853)),
                        filled: true,
                        fillColor: Colors.green.shade50,
                      ),
                    ),
                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.green.shade600,
          icon: const Icon(Icons.save),
          label: const Text('Save Reflection', style: TextStyle(fontSize: 16)),
          onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            final entry = {
              'qr': qrValue,
              'gps': gpsValue,
              'learn': learnController.text,
              'feedback': feedbackController.text,
              'time': DateTime.now().toIso8601String(),
            };
            final List<String> saved = prefs.getStringList('saved_finish') ?? [];
            saved.add(json.encode(entry));
            await prefs.setStringList('saved_finish', saved);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Finish Class data saved!')));
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// Custom painter for scan window cutout (reuse from checkin_screen.dart)
class _ScanWindowPainter extends CustomPainter {
  final double windowSize;
  _ScanWindowPainter(this.windowSize);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;
    final rect = Offset.zero & size;
    final scanRect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: windowSize,
      height: windowSize,
    );
    // Draw dimmed background
    canvas.drawRect(rect, paint);
    // Clear scan window
    paint.blendMode = BlendMode.clear;
    canvas.drawRRect(
      RRect.fromRectAndRadius(scanRect, const Radius.circular(22)),
        paint,
      );

      // Draw white border
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawRRect(
        RRect.fromRectAndRadius(scanRect, const Radius.circular(22)),
        borderPaint,
      );

      // Draw green corner lines (K PLUS style)
      final cornerPaint = Paint()
        ..color = const Color(0xFF00C853)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;
      const cornerLen = 38.0;
      const cornerRadius = 22.0;
      // Top-left
      canvas.drawLine(
        scanRect.topLeft + Offset(0, cornerRadius),
        scanRect.topLeft + Offset(0, cornerLen),
        cornerPaint,
      );
      canvas.drawLine(
        scanRect.topLeft + Offset(cornerRadius, 0),
        scanRect.topLeft + Offset(cornerLen, 0),
        cornerPaint,
      );
      // Top-right
      canvas.drawLine(
        scanRect.topRight + Offset(0, cornerRadius),
        scanRect.topRight + Offset(0, cornerLen),
        cornerPaint,
      );
      canvas.drawLine(
        scanRect.topRight - Offset(cornerRadius, 0),
        scanRect.topRight - Offset(cornerLen, 0),
        cornerPaint,
      );
      // Bottom-left
      canvas.drawLine(
        scanRect.bottomLeft - Offset(0, cornerRadius),
        scanRect.bottomLeft - Offset(0, cornerLen),
        cornerPaint,
      );
      canvas.drawLine(
        scanRect.bottomLeft + Offset(cornerRadius, 0),
        scanRect.bottomLeft + Offset(cornerLen, 0),
        cornerPaint,
      );
      // Bottom-right
      canvas.drawLine(
        scanRect.bottomRight - Offset(0, cornerRadius),
        scanRect.bottomRight - Offset(0, cornerLen),
        cornerPaint,
      );
      canvas.drawLine(
        scanRect.bottomRight - Offset(cornerRadius, 0),
        scanRect.bottomRight - Offset(cornerLen, 0),
        cornerPaint,
      );
    }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
