import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Run this with: flutter run -d linux -t lib/tools/generate_app_icon.dart
/// Or: flutter run -d macos -t lib/tools/generate_app_icon.dart
void main() {
  runApp(const IconGeneratorApp());
}

class IconGeneratorApp extends StatelessWidget {
  const IconGeneratorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Icon Generator',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const IconGeneratorScreen(),
    );
  }
}

class IconGeneratorScreen extends StatefulWidget {
  const IconGeneratorScreen({super.key});

  @override
  State<IconGeneratorScreen> createState() => _IconGeneratorScreenState();
}

class _IconGeneratorScreenState extends State<IconGeneratorScreen> {
  final GlobalKey _iconKey = GlobalKey();
  final GlobalKey _foregroundKey = GlobalKey();
  String _status = 'Ready to generate icons';

  Future<void> _generateIcons() async {
    setState(() {
      _status = 'Generating icons...';
    });

    try {
      // Generate main icon (1024x1024) with green background
      await _captureAndSaveIcon(_iconKey, 'assets/icon/app_icon.png');

      // Generate foreground icon (1024x1024) for adaptive icon
      await _captureAndSaveIcon(
        _foregroundKey,
        'assets/icon/app_icon_foreground.png',
      );

      setState(() {
        _status =
            '✓ Icons generated successfully!\n\n'
            'Files created:\n'
            '- assets/icon/app_icon.png\n'
            '- assets/icon/app_icon_foreground.png\n\n'
            'Next steps:\n'
            '1. Run: dart run flutter_launcher_icons\n'
            '2. Rebuild your app';
      });

      print('\n✓ App icons generated successfully!');
      print('  - assets/icon/app_icon.png');
      print('  - assets/icon/app_icon_foreground.png');
      print('\nNext steps:');
      print('1. Run: dart run flutter_launcher_icons');
      print('2. Rebuild your app\n');
    } catch (e) {
      setState(() {
        _status = '✗ Error: $e';
      });
      print('Error generating icons: $e');
    }
  }

  Future<void> _captureAndSaveIcon(GlobalKey key, String path) async {
    final RenderRepaintBoundary boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 1.0);
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final Uint8List pngBytes = byteData!.buffer.asUint8List();

    final File file = File(path);
    await file.create(recursive: true);
    await file.writeAsBytes(pngBytes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text('Farm Mate Icon Generator'),
        backgroundColor: const Color(0xFF2D5016),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'App Icon Preview',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              // Main icon with background
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: RepaintBoundary(
                  key: _iconKey,
                  child: Container(
                    width: 512,
                    height: 512,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2D5016), // Deep Forest Green
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.agriculture,
                        size: 320,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              const Text(
                'Adaptive Icon Foreground Preview',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                '(Transparent background for Android adaptive icon)',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              // Foreground only (transparent background)
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: RepaintBoundary(
                  key: _foregroundKey,
                  child: Container(
                    width: 512,
                    height: 512,
                    color: Colors.transparent,
                    child: const Center(
                      child: Icon(
                        Icons.agriculture,
                        size: 320,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: _generateIcons,
                icon: const Icon(Icons.download),
                label: const Text('Generate Icons'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D5016),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Text(
                  _status,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: _status.startsWith('✓')
                        ? Colors.green[700]
                        : _status.startsWith('✗')
                        ? Colors.red[700]
                        : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
