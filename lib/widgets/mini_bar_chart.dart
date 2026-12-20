import 'package:flutter/material.dart';

class MiniBarItem {
  final String label;
  final double value;
  final Color color;

  const MiniBarItem({
    required this.label,
    required this.value,
    required this.color,
  });
}

class MiniBarChart extends StatelessWidget {
  final List<MiniBarItem> items;

  const MiniBarChart({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxVal = items.fold<double>(
      1,
      (prev, item) => item.value > prev ? item.value : prev,
    );

    return Column(
      children: items.map((item) {
        final ratio = (item.value / maxVal).clamp(0.0, 1.0);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    item.value.toInt().toString(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: item.color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: theme.colorScheme.surfaceContainer,
                  valueColor: AlwaysStoppedAnimation<Color>(item.color),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
