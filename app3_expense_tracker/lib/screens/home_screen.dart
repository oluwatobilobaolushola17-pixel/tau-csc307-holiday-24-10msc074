import 'package:flutter/material.dart';
import '../models/transaction.dart';
import 'add_transaction_screen.dart';

const navy = Color(0xFF14284B);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Transaction> items = [];
  String typeFilter = 'All';
  String categoryFilter = 'All';

  double total(bool income) => items
      .where((t) => t.isIncome == income)
      .fold(0.0, (sum, t) => sum + t.amount);

  String money(double v) => '${v < 0 ? '-' : ''}₦${v.abs().toStringAsFixed(2)}';

  List<Transaction> get visible => items.where((t) {
    final typeOk = typeFilter == 'All' ||
        (typeFilter == 'Income') == t.isIncome;
    final categoryOk =
        categoryFilter == 'All' || categoryFilter == t.category;
    return typeOk && categoryOk;
  }).toList();

  Future<Transaction?> openForm({Transaction? existing, bool income = false}) {
    return Navigator.push<Transaction>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddTransactionScreen(existing: existing, isIncome: income),
      ),
    );
  }

  Future<void> add(bool income) async {
    final result = await openForm(income: income);
    if (result != null && mounted) setState(() => items.insert(0, result));
  }

  Future<void> edit(Transaction old) async {
    final result = await openForm(existing: old);
    if (result == null || !mounted) return;
    final index = items.indexOf(old);
    if (index != -1) setState(() => items[index] = result);
  }

  void delete(Transaction t) {
    final index = items.indexOf(t);
    setState(() => items.removeAt(index));
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${t.title} deleted'),
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => setState(
                () => items.insert(index.clamp(0, items.length), t),
          ),
        ),
      ),
    );
  }

  Widget summary(String label, double value, Color color) {
    return Expanded(
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Text(label),
              FittedBox(
                child: Text(
                  money(value),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget filter(
      String value,
      List<String> options,
      String allLabel,
      ValueChanged<String> onPick,
      ) {
    return Expanded(
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        items: [
          for (final o in ['All', ...options])
            DropdownMenuItem(
              value: o,
              child: Text(o == 'All' ? allLabel : o),
            ),
        ],
        onChanged: (v) => setState(() => onPick(v!)),
      ),
    );
  }

  Widget header(bool empty) {
    final used = <String>{
      ...categories,
      ...items.map((t) => t.category),
      if (categoryFilter != 'All') categoryFilter,
    }.toList();
    return Column(
      children: [
        Row(children: [summary('Balance', total(true) - total(false), navy)]),
        Row(
          children: [
            summary('Income', total(true), Colors.green.shade700),
            summary('Expenses', total(false), Colors.red.shade700),
          ],
        ),
        Row(
          children: [
            filter(typeFilter, ['Income', 'Expense'], 'All types',
                    (v) => typeFilter = v),
            const SizedBox(width: 16),
            filter(categoryFilter, used, 'All categories',
                    (v) => categoryFilter = v),
          ],
        ),
        if (empty)
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Text('No transactions to show'),
          ),
      ],
    );
  }

  Widget tile(Transaction t) {
    final color = t.isIncome ? Colors.green.shade700 : Colors.red.shade700;
    return Dismissible(
      key: ObjectKey(t),
      background: Container(color: Colors.red),
      onDismissed: (_) => delete(t),
      child: Card(
        color: Colors.white,
        child: ListTile(
          onTap: () => edit(t),
          leading: Icon(
            t.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
          ),
          title: Text(t.title),
          subtitle: Text(
            '${t.category} • ${t.date.day}/${t.date.month}/${t.date.year}',
          ),
          trailing: Text(
            '${t.isIncome ? '+' : '-'}${money(t.amount)}',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget addButton(String label, bool income, Color color) {
    return Expanded(
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: () => add(income),
        icon: const Icon(Icons.add),
        label: Text(label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = visible;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Text('Expense Tracker'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              addButton('Add Income', true, Colors.green.shade700),
              const SizedBox(width: 12),
              addButton('Add Expense', false, Colors.red.shade700),
            ],
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length + 1,
            itemBuilder: (context, i) =>
            i == 0 ? header(list.isEmpty) : tile(list[i - 1]),
          ),
        ),
      ),
    );
  }
}