import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/rate.dart';

class RateCard extends StatelessWidget {
  const RateCard({super.key, required this.rate, this.showCacheBadge = false});

  final Rate rate;
  final bool showCacheBadge;

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat.currency(symbol: 'Bs ', decimalDigits: 2, locale: 'es_VE');
    final delta = rate.delta24h;
    final deltaColor = delta == null
        ? Colors.grey
        : delta >= 0
            ? Colors.green
            : Colors.red;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rate.pair, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(numberFormat.format(rate.value),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        delta == null
                            ? Icons.remove
                            : delta >= 0
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                        size: 16,
                        color: deltaColor,
                      ),
                      const SizedBox(width: 4),
                      Text(delta == null ? 'Sin variación' : '${delta.toStringAsFixed(2)}%',
                          style: TextStyle(color: deltaColor)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(rate.source, style: Theme.of(context).textTheme.labelLarge),
                if (showCacheBadge)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Offline', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
