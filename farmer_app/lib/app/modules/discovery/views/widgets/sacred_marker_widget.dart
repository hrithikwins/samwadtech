import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../data/services/sacred_time_service.dart';
import '../../../../core/theme/app_colors.dart';

class SacredMarkerWidget extends StatefulWidget {
  final String institutionId;
  final String type;

  const SacredMarkerWidget({
    super.key,
    required this.institutionId,
    required this.type,
  });

  @override
  State<SacredMarkerWidget> createState() => _SacredMarkerWidgetState();
}

class _SacredMarkerWidgetState extends State<SacredMarkerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  SacredTimeStatus? _status;
  final SacredTimeService _sacredTimeService = Get.find<SacredTimeService>();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _fetchStatus();
  }

  Future<void> _fetchStatus() async {
    final status = await _sacredTimeService.getSacredState(widget.institutionId);
    if (mounted) setState(() => _status = status);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_status == null) return const SizedBox.shrink();

    return Stack(
      alignment: Alignment.center,
      children: [
        // Pulsing glow
        ScaleTransition(
          scale: _animation,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _getStatusColor(_status!.state).withOpacity(0.6),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Icon
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            _getIcon(widget.type),
            color: _getStatusColor(_status!.state),
            size: 20,
          ),
        ),

        // Label (optional, based on zoom)
        Positioned(
          bottom: -10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _status!.label,
              style: const TextStyle(color: Colors.white, fontSize: 8),
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(SacredState state) {
    switch (state) {
      case SacredState.open:
        return AppColors.libertyGreen;
      case SacredState.arati:
        return AppColors.templeGold;
      case SacredState.closed:
        return Colors.redAccent;
      case SacredState.resting:
        return Colors.purpleAccent;
    }
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'temple':
        return Icons.temple_hindu;
      case 'ashram':
        return Icons.home_work;
      case 'gurukul':
        return Icons.school;
      default:
        return Icons.place;
    }
  }
}
