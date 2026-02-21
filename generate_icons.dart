import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'lib/widgets/app_icon_widget.dart';

void main() {
  runApp(IconGeneratorApp());
}

class IconGeneratorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: IconGenerator(),
    );
  }
}

class IconGenerator extends StatefulWidget {
  @override
  _IconGeneratorState createState() => _IconGeneratorState();
}

class _IconGeneratorState extends State<IconGenerator> {
  final GlobalKey _iconKey = GlobalKey();

  Future<void> _generateIcon(double size, String filename) async {
    try {
      RenderRepaintBoundary boundary = 
          _iconKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: size / 120);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();
      
      final file = File('assets/images/$filename');
      await file.writeAsBytes(pngBytes);
      print('Generated: $filename');
    } catch (e) {
      print('Error generating $filename: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Zyguard Icon Generator')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RepaintBoundary(
              key: _iconKey,
              child: AppIconWidget(size: 120),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await _generateIcon(512, 'app_icon.png');
                await _generateIcon(192, 'app_icon_192.png');
                await _generateIcon(1024, 'app_icon_1024.png');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Icons generated successfully!')),
                );
              },
              child: Text('Generate Icons'),
            ),
          ],
        ),
      ),
    );
  }
}