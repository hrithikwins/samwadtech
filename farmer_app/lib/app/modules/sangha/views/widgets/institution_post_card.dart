import 'package:flutter/material.dart';
import '../../../../data/models/institution_post.dart';

class TapScaleEffect extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const TapScaleEffect({
    super.key,
    required this.child,
    required this.onTap,
  });

  @override
  State<TapScaleEffect> createState() => _TapScaleEffectState();
}

class _TapScaleEffectState extends State<TapScaleEffect> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}

class InstitutionPostCard extends StatelessWidget {
  final InstitutionPost post;
  final VoidCallback onTap;

  const InstitutionPostCard({
    super.key,
    required this.post,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TapScaleEffect(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: post.pinned ? const Color(0xFFC7BFFF) : const Color(0xFFEEEEF6),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row with Badges
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF0FF),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        post.wingName ?? 'General Team',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1D0A69),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: post.postType == InstitutionPostType.announcement
                            ? const Color(0xFF1D0A69).withOpacity(0.08)
                            : const Color(0xFF198754).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        post.postType.name.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: post.postType == InstitutionPostType.announcement
                              ? const Color(0xFF1D0A69)
                              : const Color(0xFF198754),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                if (post.pinned)
                  const Row(
                    children: [
                      Icon(Icons.push_pin_rounded, size: 12, color: Color(0xFF1D0A69)),
                      SizedBox(width: 4),
                      Text(
                        'PINNED',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1D0A69),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Title and Subtitle
            Text(
              post.title,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2B),
              ),
            ),
            if (post.subtitle != null && post.subtitle!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                post.subtitle!,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1D0A69),
                ),
              ),
            ],
            const SizedBox(height: 12),

            // Render Body depending on PostType
            _buildPostTypeBody(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPostTypeBody(BuildContext context) {
    switch (post.postType) {
      case InstitutionPostType.program:
        final lessonCount = post.metadata['lesson_count'] ?? post.metadata['lessons'] ?? (post.memberCount > 0 ? post.memberCount : 1);
        final price = post.metadata['price'];
        final currency = post.metadata['currency'] ?? 'INR';
        final priceStr = price != null ? '$currency $price' : 'Free / Open';
        final startDate = post.metadata['start_date'] ?? '${post.createdAt.day}/${post.createdAt.month}/${post.createdAt.year}';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.menu_book_rounded, size: 14, color: Color(0xFF787582)),
                const SizedBox(width: 6),
                Text(
                  '$lessonCount Lessons  •  $priceStr',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF474551),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Starts $startDate',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF735C00),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Color(0xFF1D0A69),
                ),
              ],
            ),
          ],
        );

      case InstitutionPostType.event:
        final eventDate = post.metadata['event_date'] ?? '${post.createdAt.day}/${post.createdAt.month}/${post.createdAt.year}';
        final regCount = post.metadata['registered_count'] ?? post.memberCount;
        final capacity = post.metadata['capacity'];
        final capacityStr = capacity != null ? '$regCount Registered / $capacity Max' : '$regCount Registered';
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 14, color: Color(0xFF787582)),
                    const SizedBox(width: 6),
                    Text(
                      eventDate,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFF474551),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  capacityStr,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: Color(0xFF787582),
                  ),
                ),
              ],
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Color(0xFF1D0A69),
            ),
          ],
        );

      case InstitutionPostType.seva:
        final slots = post.metadata['slots_needed'];
        final joined = post.metadata['joined_count'] ?? post.memberCount;
        final type = post.metadata['seva_type'] ?? 'Seva';
        final slotsStr = slots != null ? '$joined volunteers joined / $slots needed' : '$joined volunteers joined';
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.handshake_rounded, size: 14, color: Color(0xFF787582)),
                    const SizedBox(width: 6),
                    Text(
                      '$type Seva',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFF474551),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  slotsStr,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: Color(0xFF787582),
                  ),
                ),
              ],
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Color(0xFF1D0A69),
            ),
          ],
        );

      case InstitutionPostType.poll:
        final options = List<String>.from(post.metadata['options'] ?? []);
        final votes = List<int>.from(post.metadata['votes'] ?? []);
        final totalVotes = votes.fold<int>(0, (sum, element) => sum + element);

        return Column(
          children: List.generate(options.length, (idx) {
            final option = options[idx];
            final voteCount = votes[idx];
            final percent = totalVotes == 0 ? 0.0 : voteCount / totalVotes;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Stack(
                children: [
                  Container(
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCF8FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFEEEEF6)),
                    ),
                  ),
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: percent.clamp(0.0, 1.0),
                        child: Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1D0A69).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          option,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1A1A2B),
                          ),
                        ),
                        Text(
                          '$voteCount votes',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF787582),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        );

      case InstitutionPostType.announcement:
        final body = post.metadata['body'] ?? '';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (body.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF0FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFC7BFFF).withOpacity(0.5)),
                ),
                child: Text(
                  body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    height: 1.4,
                    color: Color(0xFF1A1A2B),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D0A69),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Open Announcement Chat',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_ios_rounded, size: 10, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
    }
  }
}
