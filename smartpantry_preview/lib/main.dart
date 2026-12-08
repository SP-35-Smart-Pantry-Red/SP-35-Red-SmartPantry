import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'nav.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    MobileScannerPlatform.instance.setWebBarcodeReader(
      WebBarcodeReader.zxingWasm,
    );

    debugPrint('Using ZXing WASM barcode reader');
  }

  runApp(const NavPreviewApp());
}

class NavPreviewApp extends StatelessWidget {
  const NavPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SmartPantry Preview',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      routerConfig: router,
      builder: (context, child) => Column(
        children: [
          Expanded(child: child!),
          const StackIndicator(),
        ],
      ),
    );
  }
}