import 'package:flutter/material.dart';
import '../../../../data/models/home/home_journey_aggregate.dart';

class SeasonalDharmaWidget extends StatelessWidget {
  final SeasonalDharma? seasonal;

  const SeasonalDharmaWidget({super.key, this.seasonal});

  @override
  Widget build(BuildContext context) {
    if (seasonal == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.deepOrangeAccent, Colors.orangeAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.festival, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                seasonal!.festivalName,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            seasonal!.description,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: seasonal!.suggestions.map((s) => Chip(
              label: Text(s, style: const TextStyle(fontSize: 12)),
              backgroundColor: Colors.white.withOpacity(0.9),
            )).toList(),
          ),
        ],
      ),
    );
  }
}
