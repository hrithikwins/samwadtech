import 'package:flutter/cupertino.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';

class BroadcasterView extends StatelessWidget {
  const BroadcasterView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Institutional Broadcaster'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    'Release news and updates to your community.',
                    style: AppTheme.bodyStyle,
                  ),
                  const SizedBox(height: 40),
                  const CupertinoTextField(
                    placeholder: 'Post Title',
                    padding: EdgeInsets.all(16),
                  ),
                  const SizedBox(height: 20),
                  const CupertinoTextField(
                    placeholder: 'Message Content',
                    maxLines: 5,
                    padding: EdgeInsets.all(16),
                  ),
                  const SizedBox(height: 40),
                  CupertinoButton(
                    color: AppColors.governmentBlue,
                    onPressed: () {},
                    child: const Text(
                      'Broadcast Now',
                      style: TextStyle(color: AppColors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
