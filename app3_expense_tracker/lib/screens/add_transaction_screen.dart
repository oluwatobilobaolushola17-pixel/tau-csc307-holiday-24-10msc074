import 'package:flutter/material.dart';
import '../models/transaction.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({
    super.key,
    this.existing,
    this.isIncome = false,
  });

  final Transaction? existing;
  final bool isIncome;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final amount = TextEditingController();
  final category = TextEditingController();
  DateTime date = DateTime.now();

  bool get income => widget.existing?.isIncome ?? widget.isIncome;

  @override
  void initState() {
    super.initState();
    final old = widget.existing;
    if (old != null) {
      title.text = old.title;
      amount.text = old.amount.toStringAsFixed(2);
      category.text = old.category;
      date = old.date;
    }
  }

  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    category.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => date = picked);
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    final c = category.text.trim();
    Navigator.pop(
      context,
      Transaction(
        title: title.text.trim(),
        amount: double.parse(amount.text.trim()),
        category: c[0].toUpperCase() + c.substring(1),
        date: date,
        isIncome: income,
      ),
    );
  }

  InputDecoration box(String label) => InputDecoration(
    labelText: label,
    border: const OutlineInputBorder(),
  );

  @override
  Widget build(BuildContext context) {
    final type = income ? 'Income' : 'Expense';
    final suggestions = income
        ? ['Job', 'Allowance', 'Gift', 'Other']
        : ['Food', 'Transport', 'Data', 'Rent', 'Other'];
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.existing == null ? 'Add' : 'Edit'} $type'),
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: title,
                decoration: box('Title'),
                validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: amount,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                decoration: box('$type amount (₦)'),
                validator: (v) {
                  final n = double.tryParse(v?.trim() ?? '');
                  return n == null || !n.isFinite || n <= 0
                      ? 'Enter an amount above 0'
                      : null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: category,
                decoration: box('Category (type or tap below)'),
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return 'Enter a category';
                  if (t.toLowerCase() == 'all') return 'Use another name';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final s in suggestions)
                    ChoiceChip(
                      label: Text(s),
                      selected: category.text == s,
                      onSelected: (_) => setState(() => category.text = s),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: pickDate,
                icon: const Icon(Icons.calendar_today),
                label: Text('${date.day}/${date.month}/${date.year}'),
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: save, child: Text('Save $type')),
            ],
          ),
        ),
      ),
    );
  }
}