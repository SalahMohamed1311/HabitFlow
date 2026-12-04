import 'package:flutter/material.dart';
import '../services/quote_service.dart';

class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key, required this.result, required this.loading, required this.onRefresh});
  final QuoteResult result;
  final bool loading;
  final VoidCallback onRefresh;
  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.format_quote_rounded), const SizedBox(width: 8),
        const Expanded(child: Text('A MOMENT OF MOTIVATION', style: TextStyle(fontSize: 11, letterSpacing: 1.3))),
        IconButton(tooltip: 'Refresh quote', onPressed: loading ? null : onRefresh,
          icon: const Icon(Icons.refresh_rounded)),
      ]),
      if (loading) const LinearProgressIndicator(minHeight: 2),
      const SizedBox(height: 8),
      Text('“${result.quote.text}”', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12), Text('— ${result.quote.author}'),
      if (result.message != null) Padding(padding: const EdgeInsets.only(top: 10),
        child: Text(result.message!, style: Theme.of(context).textTheme.bodySmall)),
    ]),
  ));
}
