import 'package:flutter/material.dart';
import '../theme.dart';

class ResultCard extends StatelessWidget {
  final String title;
  final List<ResultRow> rows;
  final String? note;
  final bool isWarning;

  const ResultCard({
    super.key,
    required this.title,
    required this.rows,
    this.note,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.deepBlue,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(isWarning?Icons.warning_amber_rounded:Icons.calculate_outlined, color: AppColors.accent, size: 20),
                const SizedBox(width: 8),
                Expanded(child:Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                )),
              ],
            ),
            const Divider(color: Colors.white24, height: 24),
            ...rows.map((r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(r.label, style: const TextStyle(color: Colors.white70, fontSize: 14))),
                      const SizedBox(width: 12),
                      Expanded(child: Text(r.value, textAlign: TextAlign.end, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15))),
                    ],
                  ),
                )),
            if (note != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (isWarning ? AppColors.warning : AppColors.success)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(isWarning ? Icons.warning_amber_rounded : Icons.info_outline,
                        color: isWarning ? AppColors.warning : AppColors.success,
                        size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(note!,
                          style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ResultRow {
  final String label;
  final String value;
  ResultRow(this.label, this.value);
}
