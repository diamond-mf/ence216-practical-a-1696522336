import 'package:flutter/material.dart';

void main() => runApp(const PrintShopApp());

class PrintShopApp extends StatelessWidget {
  const PrintShopApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GCTU Print Shop',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF002060), useMaterial3: true),
      home: const JobPage(),
    );
  }
}

class ServiceItem {
  final String name;
  final double price; // GHS per unit
  const ServiceItem(this.name, this.price);
}

const services = [
  ServiceItem('B/W Print (per page)', 0.50),
  ServiceItem('Color Print (per page)', 2.00),
  ServiceItem('Spiral Binding', 15.00),
  ServiceItem('Lamination (A4)', 5.00),
  ServiceItem('Photocopy (per page)', 0.30),
];

class JobPage extends StatefulWidget {
  const JobPage({super.key});
  @override
  State<JobPage> createState() => _JobPageState();
}

class _JobPageState extends State<JobPage> {
  final Map<int, int> _qty = {};

  @override
  void initState() {
    super.initState();
    debugPrint('JobPage: initState()');
  }

  @override
  void dispose() {
    debugPrint('JobPage: dispose()');
    super.dispose();
  }

  double get _total {
    var sum = 0.0;
    _qty.forEach((i, q) => sum += services[i].price * q);
    return sum;
  }

  void _change(int index, int delta) {
    setState(() {
      final next = (_qty[index] ?? 0) + delta;
      next <= 0 ? _qty.remove(index) : _qty[index] = next;
    });
  }

  Future<void> _clearJob() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear job?'),
        content: const Text('All quantities reset to zero.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );
    if (confirmed == true && mounted) setState(() => _qty.clear());
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('JobPage: build()');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Print Shop — New Job'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _qty.isEmpty ? null : _clearJob,
          ),
        ],
      ),
      body: ListView.separated(
        itemCount: services.length,
        // ignore: unnecessary_underscores
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final s = services[i];
          final q = _qty[i] ?? 0;
          return ListTile(
            title: Text(s.name),
            subtitle: Text('GHS ${s.price.toStringAsFixed(2)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: q == 0 ? null : () => _change(i, -1),
                ),
                SizedBox(width: 28, child: Text('$q', textAlign: TextAlign.center)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => _change(i, 1),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('GHS ${_total.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}