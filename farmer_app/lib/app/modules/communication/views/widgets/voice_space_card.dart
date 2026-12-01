import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/dharma_card.dart';
import '../../models/communication_models.dart';

class VoiceSpaceCard extends StatefulWidget {
  final VoiceSpace space;
  final bool isJoined;
  final VoidCallback onJoin;
  final VoidCallback onLeave;

  const VoiceSpaceCard({
    super.key,
    required this.space,
    this.isJoined = false,
    required this.onJoin,
    required this.onLeave,
  });

  @override
  State<VoiceSpaceCard> createState() => _VoiceSpaceCardState();
}

class _VoiceSpaceCardState extends State<VoiceSpaceCard> {
  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          _buildStats(),
          const SizedBox(height: 16),
          widget.isJoined ? _buildExpandedContent() : _buildJoinButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Icon(Icons.volume_up, color: AppColors.governmentBlue, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            widget.space.title,
            style: AppTheme.bodyStyle.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStats() {
    return Row(
      children: [
        _statChip(Icons.headphones, '${widget.space.listenerCount} Listening'),
        const SizedBox(width: 16),
        _statChip(Icons.mic, '${widget.space.speakerCount} Speaking'),
      ],
    );
  }

  Widget _statChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.heritageBrownLight),
        const SizedBox(width: 4),
        Text(label, style: AppTheme.dataStyle.copyWith(fontSize: 11)),
      ],
    );
  }

  Widget _buildJoinButton() {
    return GestureDetector(
      onTap: () {
        widget.onJoin();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.governmentBlue,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Join',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedContent() {
    final speakers = widget.space.participants
        .where((p) => p.role == VoiceRole.host || p.role == VoiceRole.speaker)
        .toList();
    final listeners = widget.space.participants
        .where((p) => p.role == VoiceRole.listener)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Speaking',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: AppColors.heritageBrownLight,
          ),
        ),
        const SizedBox(height: 8),
        ...speakers.map((p) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Icon(
                p.isSpeaking ? Icons.circle : Icons.circle_outlined,
                size: 12,
                color: p.isSpeaking ? AppColors.libertyGreen : AppColors.heritageBrownLight,
              ),
              const SizedBox(width: 8),
              Text(p.name, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
            ],
          ),
        )),
        const SizedBox(height: 12),
        Text(
          'Listening',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: AppColors.heritageBrownLight,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.circle_outlined, size: 12, color: AppColors.heritageBrownLight),
            const SizedBox(width: 8),
            Text('${listeners.length} Participants',
              style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.warmWhite,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.heritageBrownLight.withOpacity(0.3)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.mic_off, size: 16, color: AppColors.heritageBrownLight),
                      SizedBox(width: 6),
                      Text('Mute',
                        style: TextStyle(color: AppColors.heritageBrownLight, fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: widget.onLeave,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.charcoal.withOpacity(0.3)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.exit_to_app, size: 16, color: AppColors.charcoal),
                      SizedBox(width: 6),
                      Text('Leave',
                        style: TextStyle(color: AppColors.charcoal, fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
