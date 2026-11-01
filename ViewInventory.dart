import '/components/button/button_widget.dart';
import '/components/inventory_item/inventory_item_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'view_inventory_model.dart';
export 'view_inventory_model.dart';

class ViewInventoryWidget extends StatefulWidget {
  const ViewInventoryWidget({super.key});

  static String routeName = 'ViewInventory';
  static String routePath = '/viewInventory';

  @override
  State<ViewInventoryWidget> createState() => _ViewInventoryWidgetState();
}

class _ViewInventoryWidgetState extends State<ViewInventoryWidget> {
  late ViewInventoryModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ViewInventoryModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).secondaryBackground,
                shape: BoxShape.rectangle,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.all(24),
                    child: Container(
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              FlutterFlowIconButton(
                                borderRadius: 8,
                                buttonSize: 40,
                                fillColor: Colors.transparent,
                                icon: Icon(
                                  Icons.arrow_back_rounded,
                                  color:
                                      FlutterFlowTheme.of(context).primaryText,
                                  size: 24,
                                ),
                                onPressed: () async {
                                  context.goNamed(DashboardWidget.routeName);
                                },
                              ),
                              Text(
                                'My Pantry',
                                style: FlutterFlowTheme.of(context)
                                    .headlineSmall
                                    .override(
                                      font: GoogleFonts.nunito(
                                        fontWeight: FontWeight.bold,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .headlineSmall
                                            .fontStyle,
                                      ),
                                      color: FlutterFlowTheme.of(context)
                                          .primaryText,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.bold,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .headlineSmall
                                          .fontStyle,
                                      lineHeight: 1.3,
                                    ),
                              ),
                            ].divide(SizedBox(width: 8)),
                          ),
                          FlutterFlowIconButton(
                            borderRadius: 8,
                            buttonSize: 40,
                            fillColor: Colors.transparent,
                            icon: Icon(
                              Icons.search_rounded,
                              color: FlutterFlowTheme.of(context).primaryText,
                              size: 24,
                            ),
                            onPressed: () {
                              print('IconButton pressed ...');
                            },
                          ),
                        ].divide(SizedBox(width: 16)),
                      ),
                    ),
                  ),
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).alternate,
                      shape: BoxShape.rectangle,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 1,
              child: Container(
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(24),
                        child: Container(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .onBackground,
                                    size: 16,
                                  ),
                                  Text(
                                    'Expiring Soon',
                                    style: FlutterFlowTheme.of(context)
                                        .labelLarge
                                        .override(
                                          font: GoogleFonts.nunito(
                                            fontWeight: FontWeight.bold,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .labelLarge
                                                    .fontStyle,
                                          ),
                                          color: FlutterFlowTheme.of(context)
                                              .onBackground,
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.bold,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .labelLarge
                                                  .fontStyle,
                                          lineHeight: 1.2,
                                        ),
                                  ),
                                ].divide(SizedBox(width: 4)),
                              ),
                              wrapWithModel(
                                model: _model.inventoryItemModel1,
                                updateCallback: () => safeSetState(() {}),
                                child: InventoryItemWidget(
                                  expiry: 'In 2 days',
                                  icon: Icon(
                                    Icons.water_drop_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24,
                                  ),
                                  name: 'Whole Milk',
                                  qty: '1/2 Gallon',
                                  statusColor:
                                      FlutterFlowTheme.of(context).error,
                                ),
                              ),
                              wrapWithModel(
                                model: _model.inventoryItemModel2,
                                updateCallback: () => safeSetState(() {}),
                                child: InventoryItemWidget(
                                  expiry: 'In 3 days',
                                  icon: Icon(
                                    Icons.bakery_dining_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24,
                                  ),
                                  name: 'Greek Yogurt',
                                  qty: '24 oz',
                                  statusColor:
                                      FlutterFlowTheme.of(context).error,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    0, 16, 0, 16),
                                child: Divider(
                                  height: 16,
                                  thickness: 1,
                                  indent: 0,
                                  endIndent: 0,
                                  color: FlutterFlowTheme.of(context).alternate,
                                ),
                              ),
                              Text(
                                'Fresh & Pantry',
                                style: FlutterFlowTheme.of(context)
                                    .labelLarge
                                    .override(
                                      font: GoogleFonts.nunito(
                                        fontWeight: FontWeight.bold,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .labelLarge
                                            .fontStyle,
                                      ),
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryText,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.bold,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .labelLarge
                                          .fontStyle,
                                      lineHeight: 1.2,
                                    ),
                              ),
                              wrapWithModel(
                                model: _model.inventoryItemModel3,
                                updateCallback: () => safeSetState(() {}),
                                child: InventoryItemWidget(
                                  expiry: 'In 5 days',
                                  icon: Icon(
                                    Icons.eco_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24,
                                  ),
                                  name: 'Organic Spinach',
                                  qty: '1 Bag',
                                  statusColor:
                                      FlutterFlowTheme.of(context).warning,
                                ),
                              ),
                              wrapWithModel(
                                model: _model.inventoryItemModel4,
                                updateCallback: () => safeSetState(() {}),
                                child: InventoryItemWidget(
                                  expiry: 'In 6 days',
                                  icon: Icon(
                                    Icons.egg_alt_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24,
                                  ),
                                  name: 'Avocados',
                                  qty: '3 units',
                                  statusColor:
                                      FlutterFlowTheme.of(context).warning,
                                ),
                              ),
                              wrapWithModel(
                                model: _model.inventoryItemModel5,
                                updateCallback: () => safeSetState(() {}),
                                child: InventoryItemWidget(
                                  expiry: 'In 8 days',
                                  icon: Icon(
                                    Icons.restaurant_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24,
                                  ),
                                  name: 'Chicken Breast',
                                  qty: '1.2 lbs',
                                  statusColor:
                                      FlutterFlowTheme.of(context).success,
                                ),
                              ),
                              wrapWithModel(
                                model: _model.inventoryItemModel6,
                                updateCallback: () => safeSetState(() {}),
                                child: InventoryItemWidget(
                                  expiry: 'Oct 12',
                                  icon: Icon(
                                    Icons.kitchen_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24,
                                  ),
                                  name: 'Almond Butter',
                                  qty: '1 Jar',
                                  statusColor:
                                      FlutterFlowTheme.of(context).success,
                                ),
                              ),
                              wrapWithModel(
                                model: _model.inventoryItemModel7,
                                updateCallback: () => safeSetState(() {}),
                                child: InventoryItemWidget(
                                  expiry: 'Dec 20',
                                  icon: Icon(
                                    Icons.grain_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24,
                                  ),
                                  name: 'Quinoa',
                                  qty: '2 lbs',
                                  statusColor:
                                      FlutterFlowTheme.of(context).success,
                                ),
                              ),
                              wrapWithModel(
                                model: _model.inventoryItemModel8,
                                updateCallback: () => safeSetState(() {}),
                                child: InventoryItemWidget(
                                  expiry: 'Jan 15',
                                  icon: Icon(
                                    Icons.opacity_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24,
                                  ),
                                  name: 'Olive Oil',
                                  qty: '500ml',
                                  statusColor:
                                      FlutterFlowTheme.of(context).success,
                                ),
                              ),
                            ].divide(SizedBox(height: 16)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).secondaryBackground,
                shape: BoxShape.rectangle,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).alternate,
                      shape: BoxShape.rectangle,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(24),
                    child: Container(
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 1,
                            child: InkWell(
                              splashColor: Colors.transparent,
                              focusColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              onTap: () async {
                                context.goNamed(ManualAddItemWidget.routeName);
                              },
                              child: wrapWithModel(
                                model: _model.buttonModel,
                                updateCallback: () => safeSetState(() {}),
                                child: ButtonWidget(
                                  icon: Icon(
                                    Icons.add_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryText,
                                    size: 24,
                                  ),
                                  iconPresent: true,
                                  iconEndPresent: false,
                                  content: 'Manual Add Item',
                                  variant: 'outline',
                                  size: 'medium',
                                  fullWidth: false,
                                  loading: false,
                                  disabled: false,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(context).primary,
                              boxShadow: [
                                BoxShadow(
                                  blurRadius: 12,
                                  color: FlutterFlowTheme.of(context).primary30,
                                  offset: Offset(
                                    0,
                                    4,
                                  ),
                                  spreadRadius: 0,
                                )
                              ],
                              borderRadius: BorderRadius.circular(9999),
                              shape: BoxShape.rectangle,
                            ),
                            alignment: AlignmentDirectional(0, 0),
                            child: FlutterFlowIconButton(
                              borderRadius: 8,
                              buttonSize: 44,
                              fillColor: Colors.transparent,
                              icon: Icon(
                                Icons.qr_code_scanner_rounded,
                                color: FlutterFlowTheme.of(context).onPrimary,
                                size: 28,
                              ),
                              onPressed: () async {
                                context.goNamed(ScanPantryItemWidget.routeName);
                              },
                            ),
                          ),
                        ].divide(SizedBox(width: 16)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
