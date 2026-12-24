import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/field_pin.dart';
import '../state/farm_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/section_title.dart';

enum _MapLayer { street, satellite }

/// Real interactive farm map powered by OpenStreetMap & Esri imagery (no API key).
class FarmMapScreen extends StatefulWidget {
  const FarmMapScreen({super.key, required this.controller});

  final FarmController controller;

  @override
  State<FarmMapScreen> createState() => _FarmMapScreenState();
}

class _FarmMapScreenState extends State<FarmMapScreen> {
  static const Map<String, LatLng> _regions = <String, LatLng>{
    'Chennai': LatLng(13.0827, 80.2707),
    'Coimbatore': LatLng(11.0168, 76.9558),
    'Madurai': LatLng(9.9252, 78.1198),
    'Thanjavur': LatLng(10.7870, 79.1378),
    'Bengaluru': LatLng(12.9716, 77.5946),
    'Hyderabad': LatLng(17.3850, 78.4867),
  };

  static const double _earthRadiusMeters = 6378137.0;
  static const double _sqMetersPerAcre = 4046.8564224;

  final MapController _mapController = MapController();
  final List<LatLng> _measurePoints = <LatLng>[];

  _MapLayer _layer = _MapLayer.street;
  bool _measureMode = false;
  String _selectedRegion = 'Chennai';

  LatLng get _initialCenter {
    final pins = widget.controller.fieldPins;
    if (pins.isNotEmpty) {
      return LatLng(pins.first.latitude, pins.first.longitude);
    }
    return _regions['Chennai']!;
  }

  /// Computes geodesic polygon area in square metres (spherical excess formula).
  double _polygonAreaSqMeters(List<LatLng> points) {
    if (points.length < 3) return 0;
    double sum = 0;
    for (var i = 0; i < points.length; i++) {
      final p1 = points[i];
      final p2 = points[(i + 1) % points.length];
      final lon1 = p1.longitude * math.pi / 180.0;
      final lat1 = p1.latitude * math.pi / 180.0;
      final lon2 = p2.longitude * math.pi / 180.0;
      final lat2 = p2.latitude * math.pi / 180.0;
      sum += (lon2 - lon1) * (2 + math.sin(lat1) + math.sin(lat2));
    }
    return (sum.abs() * _earthRadiusMeters * _earthRadiusMeters) / 2.0;
  }

  Future<void> _onMapTap(TapPosition _, LatLng point) async {
    if (_measureMode) {
      setState(() => _measurePoints.add(point));
      return;
    }
    final cropOptions = <String>{
      'General',
      ...widget.controller.crops.map((crop) => crop.name),
    }.toList(growable: false);

    await showDialog<void>(
      context: context,
      builder: (_) => _AddPinDialog(
        point: point,
        cropOptions: cropOptions,
        onSave: (label, crop, note) {
          widget.controller.addFieldPin(
            label: label,
            latitude: point.latitude,
            longitude: point.longitude,
            crop: crop,
            note: note,
          );
        },
      ),
    );
  }

  Future<void> _showPinDetails(FieldPin pin) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(pin.label),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Crop: ${pin.crop}'),
            const SizedBox(height: 4),
            Text(
              'Coords: ${pin.latitude.toStringAsFixed(5)}, '
              '${pin.longitude.toStringAsFixed(5)}',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 12.5,
              ),
            ),
            if (pin.note.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(pin.note),
            ],
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final messenger = ScaffoldMessenger.of(context);
              final removed = await widget.controller.deleteFieldPin(pin.id);
              if (removed == null) return;
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text('Removed "${pin.label}"'),
                    action: SnackBarAction(
                      label: 'Undo',
                      onPressed: () {
                        widget.controller
                            .restoreFieldPin(removed.$1, removed.$2);
                      },
                    ),
                  ),
                );
            },
            child: Text(
              'Delete',
              style: TextStyle(color: context.colors.error),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _jumpTo(LatLng target, {double zoom = 14}) {
    _mapController.move(target, zoom);
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final nextZoom = (camera.zoom + delta).clamp(3.0, 19.0);
    _mapController.move(camera.center, nextZoom);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pins = widget.controller.fieldPins;
    final areaSqM = _polygonAreaSqMeters(_measurePoints);
    final areaAcres = areaSqM / _sqMetersPerAcre;
    final tileUrl = _layer == _MapLayer.street
        ? 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'
        : 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(child: SectionTitle('Farm map')),
            SizedBox(
              width: 148,
              child: DropdownButtonFormField<String>(
                key: const Key('map-region-field'),
                initialValue: _selectedRegion,
                decoration: const InputDecoration(
                  labelText: 'Region',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
                items: <DropdownMenuItem<String>>[
                  for (final name in _regions.keys)
                    DropdownMenuItem<String>(
                      value: name,
                      child: Text(name, style: const TextStyle(fontSize: 12.5)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null && _regions.containsKey(value)) {
                    setState(() => _selectedRegion = value);
                    _jumpTo(_regions[value]!, zoom: 12);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          _measureMode
              ? 'Tap boundary corners to measure field area in acres.'
              : 'Tap anywhere on the OpenStreetMap to save a plot pin.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12.5),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: <Widget>[
            ChoiceChip(
              key: const Key('map-mode-pin'),
              label: const Text('Pin plots', style: TextStyle(fontSize: 11.5)),
              avatar: const Icon(Icons.location_on_outlined, size: 16),
              selected: !_measureMode,
              visualDensity: VisualDensity.compact,
              onSelected: (_) => setState(() => _measureMode = false),
            ),
            ChoiceChip(
              key: const Key('map-mode-measure'),
              label:
                  const Text('Measure area', style: TextStyle(fontSize: 11.5)),
              avatar: const Icon(Icons.square_foot, size: 16),
              selected: _measureMode,
              visualDensity: VisualDensity.compact,
              onSelected: (_) => setState(() => _measureMode = true),
            ),
            ChoiceChip(
              key: const Key('map-layer-toggle'),
              label: Text(
                _layer == _MapLayer.street ? 'Satellite' : 'Street map',
                style: const TextStyle(fontSize: 11.5),
              ),
              avatar: Icon(
                _layer == _MapLayer.street
                    ? Icons.satellite_alt_outlined
                    : Icons.map_outlined,
                size: 16,
              ),
              selected: _layer == _MapLayer.satellite,
              visualDensity: VisualDensity.compact,
              onSelected: (_) {
                setState(() {
                  _layer = _layer == _MapLayer.street
                      ? _MapLayer.satellite
                      : _MapLayer.street;
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 360,
            child: Stack(
              children: <Widget>[
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _initialCenter,
                    initialZoom: 14,
                    onTap: _onMapTap,
                  ),
                  children: <Widget>[
                    TileLayer(
                      urlTemplate: tileUrl,
                      userAgentPackageName: 'com.example.agrismart',
                    ),
                    if (_measurePoints.length >= 3)
                      PolygonLayer(
                        polygons: <Polygon>[
                          Polygon(
                            points: _measurePoints,
                            color: colors.primary.withValues(alpha: 0.28),
                            borderColor: colors.primary,
                            borderStrokeWidth: 2.5,
                          ),
                        ],
                      ),
                    if (_measurePoints.length >= 2 && _measurePoints.length < 3)
                      PolylineLayer(
                        polylines: <Polyline>[
                          Polyline(
                            points: _measurePoints,
                            color: colors.primary,
                            strokeWidth: 2.5,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: <Marker>[
                        for (final pin in pins)
                          Marker(
                            point: LatLng(pin.latitude, pin.longitude),
                            width: 44,
                            height: 44,
                            child: GestureDetector(
                              onTap: () => _showPinDetails(pin),
                              child: Icon(
                                Icons.location_on,
                                color: colors.primary,
                                size: 38,
                              ),
                            ),
                          ),
                        for (var i = 0; i < _measurePoints.length; i++)
                          Marker(
                            point: _measurePoints[i],
                            width: 24,
                            height: 24,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.onPrimary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colors.primary,
                                  width: 2.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      child: Text(
                        _layer == _MapLayer.street
                            ? '© OpenStreetMap contributors'
                            : 'Imagery © Esri',
                        style: TextStyle(
                          fontSize: 10,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Column(
                    children: <Widget>[
                      _MapControlButton(
                        tooltip: 'Zoom in',
                        icon: Icons.add,
                        onPressed: () => _zoomBy(1),
                      ),
                      const SizedBox(height: 6),
                      _MapControlButton(
                        tooltip: 'Zoom out',
                        icon: Icons.remove,
                        onPressed: () => _zoomBy(-1),
                      ),
                      const SizedBox(height: 6),
                      _MapControlButton(
                        tooltip: 'Center on farm',
                        icon: Icons.my_location,
                        onPressed: () => _jumpTo(_initialCenter, zoom: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_measureMode) ...<Widget>[
          const SizedBox(height: 10),
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _measurePoints.length < 3
                              ? '${_measurePoints.length} point(s) — add at least 3'
                              : '${areaAcres.toStringAsFixed(2)} acres '
                                  '(${(areaAcres * 100).toStringAsFixed(0)} cents)',
                          style: TextStyle(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        if (_measurePoints.length >= 3)
                          Text(
                            '${areaSqM.toStringAsFixed(0)} m²',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 11.5,
                            ),
                          ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _measurePoints.isEmpty
                        ? null
                        : () => setState(() => _measurePoints.removeLast()),
                    child: const Text('Undo'),
                  ),
                  TextButton(
                    onPressed: _measurePoints.isEmpty
                        ? null
                        : () => setState(() => _measurePoints.clear()),
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        SectionTitle('Saved plots (${pins.length})'),
        const SizedBox(height: 8),
        if (pins.isEmpty)
          Text(
            'No field pins yet. Tap anywhere on the map in Pin plots mode.',
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12.5),
          )
        else
          for (final pin in pins)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                key: ValueKey<String>('pin-card-${pin.id}'),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _jumpTo(
                    LatLng(pin.latitude, pin.longitude),
                    zoom: 16,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.location_on_outlined,
                          color: colors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                pin.label,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: colors.onSurface,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${pin.crop} · ${pin.latitude.toStringAsFixed(4)}, '
                                '${pin.longitude.toStringAsFixed(4)}',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Plot details',
                          icon: Icon(
                            Icons.info_outline,
                            size: 19,
                            color: colors.onSurfaceVariant,
                          ),
                          onPressed: () => _showPinDetails(pin),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface.withValues(alpha: 0.92),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: IconButton(
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
        icon: Icon(icon, size: 20, color: colors.onSurface),
      ),
    );
  }
}

class _AddPinDialog extends StatefulWidget {
  const _AddPinDialog({
    required this.point,
    required this.cropOptions,
    required this.onSave,
  });

  final LatLng point;
  final List<String> cropOptions;
  final void Function(String label, String crop, String note) onSave;

  @override
  State<_AddPinDialog> createState() => _AddPinDialogState();
}

class _AddPinDialogState extends State<_AddPinDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _labelController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  late String _crop;

  @override
  void initState() {
    super.initState();
    _crop = widget.cropOptions.first;
  }

  @override
  void dispose() {
    _labelController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    widget.onSave(
      _labelController.text.trim(),
      _crop,
      _noteController.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Save plot pin'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Location: ${widget.point.latitude.toStringAsFixed(5)}, '
              '${widget.point.longitude.toStringAsFixed(5)}',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('pin-label-field'),
              controller: _labelController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Plot name',
                hintText: 'e.g. North borewell field',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a plot name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('pin-crop-field'),
              initialValue: _crop,
              decoration: const InputDecoration(labelText: 'Crop'),
              items: <DropdownMenuItem<String>>[
                for (final crop in widget.cropOptions)
                  DropdownMenuItem<String>(value: crop, child: Text(crop)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _crop = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('pin-note-field'),
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'Soil type, drip line, area...',
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('pin-save-button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
