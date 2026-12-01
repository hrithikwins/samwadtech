import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;
import '../../../core/theme/app_colors.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../../data/services/sacred_time_service.dart';
import '../controllers/hub_controller.dart';
import '../models/hub_entity.dart';
import '../models/hub_participant.dart';
import '../services/hub_service.dart';

const double _gridScale = 20.0;
const double _threshold = 10.0;

class SatelliteMap extends StatefulWidget {
  const SatelliteMap({super.key});

  @override
  State<SatelliteMap> createState() => _SatelliteMapState();
}

class _SatelliteMapState extends State<SatelliteMap> {
  final HubController _controller = Get.find<HubController>();
  final HubService _service = HubService.to;

  Offset? _dragStart;
  Offset? _lastDragPos;
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          onPanStart: (details) {
            _dragStart = details.localPosition;
            _lastDragPos = details.localPosition;
            _isDragging = false;
          },
          onPanUpdate: (details) {
            if (_dragStart == null) return;
            final delta = details.localPosition - _dragStart!;
            if (!_isDragging && delta.distance < _threshold) return;
            _isDragging = true;
            final dx = (details.localPosition.dx - (_lastDragPos?.dx ?? 0));
            final dy = (details.localPosition.dy - (_lastDragPos?.dy ?? 0));
            if (_isDragging) {
              _controller.handleDragUpdate(dx, dy);
            }
            _lastDragPos = details.localPosition;
          },
          onPanEnd: (_) {
            _dragStart = null;
            _lastDragPos = null;
            _isDragging = false;
          },
          child: ClipRect(
            child: Obx(() {
              final entities = Map<String, HubEntity>.from(_service.entities);
              final localPos = _service.localPosition.value;
              final List<Map<String, dynamic>> worldParticipants =
                  Get.isRegistered<RealtimeCommunicationService>()
                      ? RealtimeCommunicationService.to.participants
                          .map((e) => Map<String, dynamic>.from(e))
                          .toList()
                      : const [];
              final String activeCity =
                  Get.isRegistered<RealtimeCommunicationService>()
                      ? RealtimeCommunicationService.to.activeWorldCity.value
                      : 'vrindavan';

              return CustomPaint(
                size: size,
                painter: SatelliteMapPainter(
                  entities: entities,
                  localPosition: localPos,
                  localRotation: _service.localRotation.value,
                  participants: Map<String, HubParticipant>.from(_service.participants),
                  localSessionId: _service.sessionId,
                  worldParticipants: worldParticipants,
                  activeCity: activeCity,
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class SatelliteMapPainter extends CustomPainter {
  final Map<String, HubEntity> entities;
  final Vector3 localPosition;
  final double localRotation;
  final Map<String, HubParticipant> participants;
  final String localSessionId;
  final List<Map<String, dynamic>> worldParticipants;
  final String activeCity;

  SatelliteMapPainter({
    required this.entities,
    required this.localPosition,
    required this.localRotation,
    required this.participants,
    required this.localSessionId,
    this.worldParticipants = const [],
    this.activeCity = 'vrindavan',
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final originX = center.dx - localPosition.x * _gridScale;
    final originZ = center.dy - localPosition.z * _gridScale;

    _drawGrid(canvas, size, originX, originZ);
    _drawOrigin(canvas, size, originX, originZ);

    for (final entry in entities.entries) {
      final entity = entry.value;
      if (entity.owner == localSessionId) continue;
      if (entity.type == 'avatar') {
        _drawAvatar(canvas, entity, originX, originZ, Colors.green);
      } else if (entity.type == 'media') {
        _drawMedia(canvas, entity, originX, originZ);
      } else {
        _drawObject(canvas, entity, originX, originZ);
      }
    }

    for (final wp in worldParticipants) {
      _drawWorldParticipant(canvas, wp, originX, originZ);
    }

    _drawLocalAvatar(canvas, originX, originZ);
  }

  void _drawWorldParticipant(Canvas canvas, Map<String, dynamic> wp, double ox, double oz) {
    double px = (wp['x'] as num?)?.toDouble() ?? 0.0;
    double pz = (wp['z'] as num?)?.toDouble() ?? 0.0;
    if (wp['x'] == null && wp['lat'] != null && wp['lon'] != null) {
      final proj = SacredTimeService.latLonToLocal3d(
        activeCity,
        (wp['lat'] as num).toDouble(),
        (wp['lon'] as num).toDouble(),
      );
      px = proj.x;
      pz = proj.z;
    }
    final sx = ox + px * _gridScale;
    final sz = oz + pz * _gridScale;
    final yaw = (wp['yaw'] as num?)?.toDouble() ?? 0.0;
    final clientMode = wp['client_type']?.toString() ?? wp['mode']?.toString() ?? '2d';
    final is3d = clientMode == 'godot_3d' || clientMode == '3d';
    final isSpeaking = wp['is_speaking'] == true;
    final color = is3d ? const Color(0xFF00BFA5) : AppColors.pitambarMustard;

    if (isSpeaking) {
      final ring = Paint()
        ..color = Colors.greenAccent.withOpacity(0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(Offset(sx, sz), 14, ring);
    }
    _drawArrow(canvas, sx, sz, yaw, color, false);
    final label = '${is3d ? '3D' : '2D'} · ${wp['name'] ?? 'Pilgrim'}';
    _drawText(canvas, label, Offset(sx - 24, sz + 10), color, 9, null, FontWeight.bold);
  }

  void _drawGrid(Canvas canvas, Size size, double ox, double oz) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..strokeWidth = 0.5;

    for (double x = ox % _gridScale; x < size.width; x += _gridScale) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double z = oz % _gridScale; z < size.height; z += _gridScale) {
      canvas.drawLine(Offset(0, z), Offset(size.width, z), paint);
    }

    final axisPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(ox, 0), Offset(ox, size.height), axisPaint);
    canvas.drawLine(Offset(0, oz), Offset(size.width, oz), axisPaint);
  }

  void _drawOrigin(Canvas canvas, Size size, double ox, double oz) {
    final dotPaint = Paint()..color = Colors.white.withOpacity(0.5);
    canvas.drawCircle(Offset(ox, oz), 3, dotPaint);

    _drawText(canvas, '(0,0)', Offset(ox + 6, oz + 4), Colors.grey, 9, 'monospace');
    _drawText(canvas, 'X', Offset(ox + 2, size.height - 14), Colors.white30, 9, null);
    _drawText(canvas, 'Z', Offset(size.width - 14, oz + 2), Colors.white30, 9, null);
  }

  void _drawLocalAvatar(Canvas canvas, double ox, double oz) {
    _drawArrow(canvas, ox, oz, localRotation, Colors.red.withOpacity(0.9), true);

    _drawText(
      canvas,
      '(You)',
      Offset(ox - 12, oz + 8),
      Colors.red,
      10,
      null,
      FontWeight.bold,
    );

    _drawText(
      canvas,
      '(${localPosition.x.toStringAsFixed(1)}, ${localPosition.z.toStringAsFixed(1)})',
      Offset(ox - 24, oz + 20),
      Colors.grey,
      9,
      'monospace',
    );
  }

  void _drawAvatar(Canvas canvas, HubEntity entity, double ox, double oz, Color color) {
    final x = ox + entity.position.x * _gridScale;
    final z = oz + entity.position.z * _gridScale;

    _drawArrow(canvas, x, z, entity.rotation.y, color, false);

    final displayName = _getEntityLabel(entity.owner) ?? entity.nid;
    _drawText(canvas, displayName, Offset(x - 20, z + 8), color, 10, null, FontWeight.bold);
    _drawText(
      canvas,
      '(${entity.position.x.toStringAsFixed(1)}, ${entity.position.z.toStringAsFixed(1)})',
      Offset(x - 24, z + 20),
      Colors.grey,
      9,
      'monospace',
    );
  }

  void _drawArrow(Canvas canvas, double x, double z, double yaw, Color color, bool _) {
    canvas.save();
    canvas.translate(x, z);
    canvas.rotate(yaw);

    final path = Path()
      ..moveTo(0, -18)
      ..lineTo(-4, 4)
      ..lineTo(4, 4)
      ..close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  void _drawMedia(Canvas canvas, HubEntity entity, double ox, double oz) {
    final x = ox + entity.position.x * _gridScale;
    final z = oz + entity.position.z * _gridScale;

    final paint = Paint()
      ..color = AppColors.governmentBlue.withOpacity(0.7)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromCenter(center: Offset(x, z), width: 20, height: 12), paint);

    if (entity.prefab.contains('video') || entity.prefab.contains('camera')) {
      _drawText(canvas, '\u25B6', Offset(x - 4, z - 5), Colors.white, 10, null);
    }
  }

  void _drawObject(Canvas canvas, HubEntity entity, double ox, double oz) {
    final x = ox + entity.position.x * _gridScale;
    final z = oz + entity.position.z * _gridScale;

    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.7)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, z), 5, paint);
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset,
    Color color,
    double fontSize,
    String? fontFamily, [
    FontWeight? fontWeight,
  ]) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontFamily: fontFamily,
          fontWeight: fontWeight,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, offset);
  }

  String? _getEntityLabel(String owner) {
    return participants[owner]?.displayName;
  }

  @override
  bool shouldRepaint(SatelliteMapPainter oldDelegate) => true;
}
