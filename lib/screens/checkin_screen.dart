
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:mobile_scanner/mobile_scanner.dart';

// Custom painter for scan window cutout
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

class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key});

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
    bool _isScanning = false;
  String qrValue = '';
  String gpsValue = '';
  int mood = 0;
  final prevTopicController = TextEditingController();
  final expectTopicController = TextEditingController();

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
                    // Dimmed background
                    Container(
                      color: Colors.black.withOpacity(0.35),
                    ),
                    // Transparent scan window
                    Center(
                      child: Container(
                        width: scanWindowSize,
                        height: scanWindowSize,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border.all(color: Colors.white, width: 3),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Cut out the scan window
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

  Future<void> _getGPS() async {
    // Mock GPS
    setState(() {
      gpsValue = '13.7563,100.5018';
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('GPS location received!')));
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final entry = {
      'qr': qrValue,
      'gps': gpsValue,
      'prev_topic': prevTopicController.text,
      'expect_topic': expectTopicController.text,
      'mood': mood,
      'time': DateTime.now().toIso8601String(),
    };
    final List<String> saved = prefs.getStringList('saved_checkin') ?? [];
    saved.add(json.encode(entry));
    await prefs.setStringList('saved_checkin', saved);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Check-in data saved!')));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Class Check-in'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.blue.shade700,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFe0eafc), Color(0xFFcfdef3)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 18,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 28),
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
                                gradient: LinearGradient(colors: [Colors.blue.shade200, Colors.blue.shade400]),
                              ),
                              padding: const EdgeInsets.all(18),
                              child: Icon(Icons.qr_code_2, size: 48, color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            Text('Check-in to Class', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade800)),
                            const SizedBox(height: 4),
                            Text('Let’s get started!', style: TextStyle(color: Colors.blueGrey, fontSize: 15)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      // Step 1: QR
                      _StepHeader(number: 1, label: 'Scan QR Code'),
                      const SizedBox(height: 8),
                      Stack(
                        children: [
                          TextField(
                            readOnly: true,
                            controller: TextEditingController(text: qrValue),
                            decoration: InputDecoration(
                              hintText: 'Scan QR Code',
                              prefixIcon: const Icon(Icons.qr_code, color: Color(0xFF1976D2)),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.qr_code_scanner, color: Color(0xFF1976D2)),
                                onPressed: _scanQR,
                                tooltip: 'Scan QR Code',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: Color(0xFF1976D2), width: 2),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: Color(0xFF1976D2), width: 2),
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                              fillColor: Colors.white,
                              filled: true,
                            ),
                            style: const TextStyle(fontSize: 16, color: Color(0xFF1976D2)),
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
                      // Step 2: GPS
                      _StepHeader(number: 2, label: 'Get GPS Location'),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.gps_fixed, color: Color(0xFF388E3C)),
                        label: Text(gpsValue.isEmpty ? 'Get Current Location' : 'GPS: $gpsValue', style: const TextStyle(fontSize: 16, color: Color(0xFF388E3C))),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF388E3C), width: 2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: _getGPS,
                      ),
                      const SizedBox(height: 26),
                      // Step 3: Form
                      _StepHeader(number: 3, label: 'Class Info'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: prevTopicController,
                        decoration: InputDecoration(
                          labelText: 'Previous class topic',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          prefixIcon: const Icon(Icons.history_edu),
                          filled: true,
                          fillColor: Colors.blueGrey.shade50,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: expectTopicController,
                        decoration: InputDecoration(
                          labelText: 'Expected topic today',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          prefixIcon: const Icon(Icons.lightbulb_outline),
                          filled: true,
                          fillColor: Colors.blueGrey.shade50,
                        ),
                      ),
                      const SizedBox(height: 26),
                      // Step 4: Mood
                      _StepHeader(number: 4, label: 'Mood before class'),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(5, (index) => Column(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () {
                                setState(() {
                                  mood = index + 1;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: mood == index + 1 ? Colors.blue.shade100 : Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blueGrey.withOpacity(0.08),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  ['😡','🙁','😐','🙂','😄'][index],
                                  style: TextStyle(fontSize: 30, fontWeight: mood == index + 1 ? FontWeight.bold : FontWeight.normal),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('${index+1}', style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade400)),
                          ],
                        )),
                      ),
                      const SizedBox(height: 38),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.deepPurpleAccent,
          icon: const Icon(Icons.save),
          label: const Text('Save Check-in Data', style: TextStyle(fontSize: 16)),
          onPressed: _saveData,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// --- Step Header Widget ---
class _StepHeader extends StatelessWidget {
  final int number;
  final String label;
  const _StepHeader({required this.number, required this.label});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Colors.blue.shade200, Colors.blue.shade400]),
          ),
          alignment: Alignment.center,
          child: Text('$number', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
        ),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
      ],
    );
  }
}
