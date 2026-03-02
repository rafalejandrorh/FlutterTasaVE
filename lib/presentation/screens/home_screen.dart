import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/rate.dart';
import '../../data/models/rate_snapshot.dart';
import '../providers/calculator_provider.dart';
import '../providers/rates_provider.dart';
import '../widgets/rate_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: '100');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RatesProvider>().loadRates();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ratesProvider = context.watch<RatesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('TasaVE'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ratesProvider.loadRates(refresh: true),
        child: _buildBody(context, ratesProvider),
      ),
    );
  }

  Widget _buildBody(BuildContext context, RatesProvider provider) {
    switch (provider.status) {
      case RatesStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case RatesStatus.error:
        return _ErrorView(message: provider.errorMessage ?? 'Error al cargar tasas', onRetry: () => provider.loadRates());
      case RatesStatus.ready:
        final snapshot = provider.snapshot;
        if (snapshot == null || snapshot.rates.isEmpty) {
          return _ErrorView(message: 'Sin datos disponibles', onRetry: () => provider.loadRates());
        }
        return _ReadyView(snapshot: snapshot, usingCache: provider.usingCache);
      case RatesStatus.idle:
        return const Center(child: Text('Listo para cargar tasas'));
    }
  }
}

class _ReadyView extends StatelessWidget {
  const _ReadyView({required this.snapshot, required this.usingCache});

  final RateSnapshot snapshot;
  final bool usingCache;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM yyyy, HH:mm');
    final calcProvider = context.watch<CalculatorProvider>();
    final conversions = calcProvider.computeConversions(snapshot);
    final availableCurrencies = _currencyList(snapshot.rates);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Ultima actualización: ${formatter.format(snapshot.fetchedAt)}',
                  style: Theme.of(context).textTheme.labelLarge),
            ),
            if (usingCache)
              const Chip(
                label: Text('Datos offline'),
                avatar: Icon(Icons.cloud_off, size: 16),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ...snapshot.rates.map<Widget>((Rate rate) => RateCard(rate: rate, showCacheBadge: usingCache)),
        const SizedBox(height: 12),
        _CalculatorCard(
          availableCurrencies: availableCurrencies,
          conversions: conversions,
        ),
      ],
    );
  }

  List<String> _currencyList(List<Rate> rates) {
    final set = {'VES'};
    for (final rate in rates) {
      set.add(rate.pair.split('/').first.trim().toUpperCase());
    }
    return set.toList();
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalculatorCard extends StatefulWidget {
  const _CalculatorCard({required this.availableCurrencies, required this.conversions});

  final List<String> availableCurrencies;
  final Map<String, double> conversions;

  @override
  State<_CalculatorCard> createState() => _CalculatorCardState();
}

class _CalculatorCardState extends State<_CalculatorCard> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final amount = context.read<CalculatorProvider>().amount;
    _controller = TextEditingController(text: amount.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final calcProvider = context.watch<CalculatorProvider>();
    final numberFormat = NumberFormat('#,##0.00');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Monto'),
                    onChanged: (value) {
                      final parsed = double.tryParse(value.replaceAll(',', '.'));
                      if (parsed != null) {
                        calcProvider.setAmount(parsed);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: calcProvider.baseCurrency,
                  onChanged: (value) {
                    if (value != null) calcProvider.setBaseCurrency(value);
                  },
                  items: widget.availableCurrencies
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Equivalentes'),
            const SizedBox(height: 6),
            ...widget.conversions.entries
                .where((entry) => entry.key != calcProvider.baseCurrency)
                .map(
                  (entry) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(entry.key),
                    trailing: Text(numberFormat.format(entry.value)),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
