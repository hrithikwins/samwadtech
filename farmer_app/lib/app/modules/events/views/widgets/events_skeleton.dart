import 'package:flutter/material.dart';
import '../../../../core/widgets/shimmer_loader.dart';

class EventsSkeleton extends StatelessWidget {
  const EventsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          padding(20, 12, 20, 8, bar(height: 56)),
          padding(20, 8, 20, 16, Row(
            children: [
              box(width: 140, height: 22),
              const Spacer(),
              box(width: 96, height: 48),
            ],
          )),
          padding(20, 0, 20, 12, sectionTitle()),
          padding(20, 0, 20, 0, dharmaCard(
            height: 140,
            children: [
              bar(width: 180, height: 16),
              const SizedBox(height: 6),
              bar(width: 120, height: 12),
              const SizedBox(height: 10),
              bar(width: 200, height: 12),
              const SizedBox(height: 12),
              bar(width: 100, height: 36),
            ],
          )),
          spacing(16),
          padding(20, 0, 20, 0, dharmaCard(
            height: 140,
            children: [
              bar(width: 160, height: 16),
              const SizedBox(height: 6),
              bar(width: 100, height: 12),
              const SizedBox(height: 10),
              bar(width: 180, height: 12),
              const SizedBox(height: 12),
              bar(width: 100, height: 36),
            ],
          )),
          spacing(16),
          padding(20, 0, 20, 12, sectionTitle()),
          Row(
            children: [
              padding(20, 0, 0, 0, dharmaCard(
                height: 180,
                width: (MediaQuery.of(context).size.width - 56) / 2,
                children: [
                  box(height: 80, width: double.infinity),
                  const SizedBox(height: 10),
                  bar(width: 100, height: 14),
                  const SizedBox(height: 6),
                  bar(width: 80, height: 10),
                  const SizedBox(height: 6),
                  bar(width: 60, height: 10),
                ],
              )),
              spacing(16),
              dharmaCard(
                height: 180,
                width: (MediaQuery.of(context).size.width - 56) / 2,
                children: [
                  box(height: 80, width: double.infinity),
                  const SizedBox(height: 10),
                  bar(width: 100, height: 14),
                  const SizedBox(height: 6),
                  bar(width: 80, height: 10),
                  const SizedBox(height: 6),
                  bar(width: 60, height: 10),
                ],
              ),
            ],
          ),
          spacing(24),
          padding(20, 0, 20, 12, sectionTitle()),
          padding(20, 0, 20, 0, dharmaCard(
            height: 100,
            children: [
              bar(width: 160, height: 16),
              const SizedBox(height: 6),
              bar(width: 140, height: 12),
              const SizedBox(height: 8),
              Row(
                children: [
                  bar(width: 40, height: 24),
                  const Spacer(),
                  bar(width: 80, height: 12),
                ],
              ),
            ],
          )),
          spacing(40),
        ],
      ),
    );
  }

  Widget padding(double l, double t, double r, double b, Widget child) {
    return Padding(
      padding: EdgeInsets.fromLTRB(l, t, r, b),
      child: child,
    );
  }

  Widget spacing(double h) => SizedBox(height: h);

  Widget sectionTitle() {
    return Row(
      children: [
        box(width: 20, height: 20),
        const SizedBox(width: 10),
        bar(width: 100, height: 14),
        const Spacer(),
        box(width: 16, height: 16),
      ],
    );
  }

  Widget dharmaCard({
    required double height,
    double? width,
    required List<Widget> children,
  }) {
    return ShimmerLoader(
      child: Container(
        width: width ?? double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade200),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  Widget bar({double? width, double height = 14}) {
    return ShimmerLoader(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget box({double? width, double height = 14}) {
    return ShimmerLoader(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
