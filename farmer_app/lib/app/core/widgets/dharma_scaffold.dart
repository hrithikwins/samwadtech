import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

class DharmaScaffold extends StatelessWidget {
  final Widget body;
  final Widget? searchBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final EdgeInsetsGeometry? padding;
  final bool resizeToAvoidBottomInset;

  const DharmaScaffold({
    super.key,
    required this.body,
    this.searchBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.drawer,
    this.padding,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      drawer: drawer,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: SafeArea(
        child: Column(
          children: [
            if (searchBar != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.horizontalPadding,
                  12,
                  AppSpacing.horizontalPadding,
                  4,
                ),
                child: searchBar,
              ),
            Expanded(
              child: padding != null
                  ? Padding(
                      padding: padding!,
                      child: body,
                    )
                  : body,
            ),
          ],
        ),
      ),
    );
  }
}
