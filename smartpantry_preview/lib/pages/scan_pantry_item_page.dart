// Preview of the FlutterFlow "ScanPantryItem" page (ScanPantryItem.dart).
// There's no camera yet, so the camera area is black.
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../components.dart';
import '../nav.dart';
import 'index.dart';

import 'dart:convert';
import '../services/api_service.dart';

import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

bool get _supportsCamera =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.macOS;

class ScanPantryItemWidget extends StatefulWidget {
  const ScanPantryItemWidget({super.key});

  static String routeName = 'ScanPantryItem';
  static String routePath = '/scanPantryItem';

  @override
    State<ScanPantryItemWidget> createState() =>
        _ScanPantryItemWidgetState();
}

  class _ScanPantryItemWidgetState
    extends State<ScanPantryItemWidget> {

    bool _isProcessing = false;
    String _lastScanned = 'No items scanned yet';



    void _openManualAdd(BuildContext context) =>
        context.pushReplacementNamed(ManualAddItemWidget.routeName);


  Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
    debugPrint('DETECTION TRIGGERED');
    debugPrint('Mounted: $mounted');
    debugPrint('Is processing: $_isProcessing');
    debugPrint('Barcode count: ${capture.barcodes.length}');
  
    if (!mounted || _isProcessing) {
      debugPrint('Detection blocked by guard');
      return;
    }
  
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
  
      debugPrint('Raw barcode: $value');
      debugPrint('Barcode format: ${barcode.format}');
  
      if (value != null &&
          RegExp(r'^\d{8,14}$').hasMatch(value)) {
        debugPrint('Valid barcode: $value');
  
        await _lookupBarcode(value);
        return;
      }
    }
  }

  Future<void> _enterBarcode() async {
    if (_isProcessing) return;

    String barcode = '';
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Enter Barcode'),
        content: Form(
          key: formKey,
          child: TextFormField(
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Barcode',
              hintText: '3017620422003',
            ),
            onChanged: (value) => barcode = value.trim(),
            validator: (value) {
              if (!RegExp(r'^\d{8,14}$')
                  .hasMatch(value?.trim() ?? '')) {
                return 'Enter a valid 8-14 digit barcode';
            }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, barcode);
              }
            },
            child: const Text('Look Up Product'),
          ),
        ],
      ),
    );

    if (!mounted || result == null) return;

    await _lookupBarcode(result);
  }


  Future<void> _lookupBarcode(String barcode) async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final response = await ApiService.lookupProduct(barcode);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final product =
            jsonDecode(response.body) as Map<String, dynamic>;

        setState(() {
          _lastScanned =
              product['productName']?.toString() ?? 'Unknown Product';
        });

        await _confirmProduct(product);
      } else if (response.statusCode == 404) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Product not found. Try adding it manually.',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Product lookup failed (${response.statusCode})',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product lookup error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }


  Future<void> _confirmProduct(
    Map<String, dynamic> product,
  ) async {
    final productName =
        product['productName']?.toString() ?? 'Unknown Product';

    String quantityText = '1';
    String unit = 'count';
    DateTime? expirationDate;

    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Product Found'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),

                    Text(
                      'Barcode: ${product['barcode']}',
                    ),
                    Text(
                      'Category: ${product['category'] ?? 'Uncategorized'}',
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      initialValue: quantityText,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                      ),
                      onChanged: (value) => quantityText = value,
                      validator: (value) {
                        if (!RegExp(r'^\d{1,8}(\.\d{1,2})?$')
                            .hasMatch(value?.trim() ?? '')) {
                          return 'Enter a valid quantity';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      initialValue: unit,
                      decoration: const InputDecoration(
                        labelText: 'Unit',
                      ),
                      onChanged: (value) => unit = value,
                      validator: (value) {
                        final text = value?.trim() ?? '';

                        if (text.isEmpty || text.length > 10) {
                          return 'Enter a unit (max 10 characters)';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Expiration Date'),
                      subtitle: Text(
                        expirationDate == null
                            ? 'Not specified'
                            : MaterialLocalizations.of(context)
                                .formatMediumDate(expirationDate!),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate:
                                expirationDate ?? DateTime.now(),
                            firstDate: DateTime(1900),
                            lastDate: DateTime(2200),
                          );

                          if (picked != null && context.mounted) {
                            setDialogState(() {
                              expirationDate = picked;
                            });
                          }
                        },
                      ),
                    ),

                    if (expirationDate != null)
                      TextButton(
                        onPressed: () {
                          setDialogState(() {
                            expirationDate = null;
                          });
                        },
                        child: const Text('Clear Expiration Date'),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('Add to Pantry'),
              ),
            ],
          );
        },
      ),
    );

    if (!mounted || confirmed != true) return;

    final response = await ApiService.addPantryItem(
      productId: product['productId'] as int,
      foodName: productName,
      quantity: double.parse(quantityText.trim()),
      unit: unit.trim(),
      expirationDate:
          expirationDate?.toIso8601String().split('T').first,
    );

    if (!mounted) return;

    if (response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added $productName to your pantry'),
        ),
      );

      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to add product (${response.statusCode})',
          ),
        ),
      );
    }
  }



    @override
    Widget build(BuildContext context) {
      final colors = Theme.of(context).colorScheme;
      final textTheme = Theme.of(context).textTheme;

      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            if (_supportsCamera && !_isProcessing)
              Positioned.fill(
                child: MobileScanner(
                  onDetect: _onBarcodeDetected,
                  errorBuilder: (context, error) {
                    debugPrint('Scanner error: $error');

                    return const Center(
                      child: Text(
                        'Camera unavailable. Enter barcode manually.',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  },
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Blurred header.
                ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.3),
                      padding: EdgeInsets.fromLTRB(
                        24,
                        MediaQuery.paddingOf(context).top + 24,
                        24,
                        24,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            color: Colors.white,
                            icon: const Icon(Icons.arrow_back_rounded),
                            onPressed: () => context.safePop(),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Scan Pantry Item',
                              style: textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Scan frame.
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 260,
                        height: 180,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: colors.primary, width: 3),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          'Align barcode within the frame',
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Bottom sheet.
                Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 16,
                        offset: Offset(0, -4),
                        color: Colors.black26,
                      ),
                    ],
                  ),
                  padding: EdgeInsets.fromLTRB(
                    32,
                    32,
                    32,
                    MediaQuery.paddingOf(context).bottom + 32,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TintedCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const IconBadge(Icons.inventory_2_rounded),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Last Scanned',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _lastScanned,
                                    style: textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        label: _isProcessing
                            ? 'Processing...'
                            : 'Enter Barcode',
                        icon: Icons.qr_code_rounded,
                        onPressed: _enterBarcode,
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Add Item Manually',
                        icon: Icons.edit_note_rounded,
                        variant: ButtonVariant.outline,
                        onPressed: () => _openManualAdd(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // "Searching" pill near the top; tapping it opens manual entry.
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(
                  top: MediaQuery.paddingOf(context).top + 100,
                ),
                child: Material(
                  color: colors.primary,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: _enterBarcode,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sensors_rounded,
                            size: 16,
                            color: colors.onPrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _isProcessing
                                ? 'Processing product...'
                                : _supportsCamera
                                    ? 'Searching for barcode...'
                                    : 'Tap to enter barcode',
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }
