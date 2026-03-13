
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class HomeScreen extends StatelessWidget {
    void _showSavedDataMenu(BuildContext context) {
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        builder: (context) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('เลือกประเภทข้อมูล', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.login),
                      label: const Text('Check-in'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      onPressed: () async {
                        Navigator.pop(context);
                        final prefs = await SharedPreferences.getInstance();
                        final data = prefs.getStringList('saved_checkin') ?? [];
                        showDialog(
                          context: context,
                          builder: (context) {
                            if (data.isEmpty) {
                              return AlertDialog(
                                title: const Text('Check-in ที่บันทึก'),
                                content: const Text('ยังไม่มีข้อมูล Check-in'),
                                actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('ปิด'))],
                              );
                            }
                            return AlertDialog(
                              title: const Text('Check-in ที่บันทึก'),
                              content: SizedBox(
                                width: 300,
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: data.length,
                                  itemBuilder: (context, i) {
                                    final item = json.decode(data[i]);
                                    return ListTile(
                                      title: Text('QR: ${item['qr'] ?? '-'}'),
                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('GPS: ${item['gps'] ?? '-'}'),
                                          Text('เวลา: ${item['time'] ?? '-'}'),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('ปิด'))],
                            );
                          },
                        );
                      },
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Finish Class'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      onPressed: () async {
                        Navigator.pop(context);
                        final prefs = await SharedPreferences.getInstance();
                        final data = prefs.getStringList('saved_finish') ?? [];
                        showDialog(
                          context: context,
                          builder: (context) {
                            if (data.isEmpty) {
                              return AlertDialog(
                                title: const Text('Finish Class ที่บันทึก'),
                                content: const Text('ยังไม่มีข้อมูล Finish Class'),
                                actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('ปิด'))],
                              );
                            }
                            return AlertDialog(
                              title: const Text('Finish Class ที่บันทึก'),
                              content: SizedBox(
                                width: 300,
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: data.length,
                                  itemBuilder: (context, i) {
                                    final item = json.decode(data[i]);
                                    return ListTile(
                                      title: Text('QR: ${item['qr'] ?? '-'}'),
                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('GPS: ${item['gps'] ?? '-'}'),
                                          Text('เรียนรู้: ${item['learn'] ?? '-'}'),
                                          Text('Feedback: ${item['feedback'] ?? '-'}'),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('ปิด'))],
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    }

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Smart Class Check-in'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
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
            child: Card(
              elevation: 14,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 36),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [Colors.blue.shade200, Colors.blue.shade400]),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Icon(Icons.school, size: 56, color: Colors.white),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Welcome!\nLet’s start your class journey',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade800),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Please select an action below',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.blueGrey.shade400),
                    ),
                    const SizedBox(height: 36),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.login),
                        label: const Text('Check-in', style: TextStyle(fontSize: 18)),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          backgroundColor: Colors.blue.shade600,
                        ),
                        onPressed: () {
                          Navigator.of(context).pushNamed('/checkin');
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Finish Class', style: TextStyle(fontSize: 18)),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          backgroundColor: Colors.green.shade500,
                        ),
                        onPressed: () {
                          Navigator.of(context).pushNamed('/finish');
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.list),
        tooltip: 'ดูข้อมูลที่บันทึก',
        onPressed: () => _showSavedDataMenu(context),
      ),
    );
  }
}
