import 'package:flutter/material.dart';

class ConverterTab extends StatefulWidget {
  const ConverterTab({super.key});

  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<ConverterTab> {
  final controller = TextEditingController();

  final units = const {
    'Temperature': ['°C', '°F'],
    'Length': ['m', 'ft', 'cm'],
    'Weight': ['kg', 'lb'],
  };

  // Size of each unit in metres or kilograms
  final factors = const {
    'm': 1.0,
    'ft': 0.3048,
    'cm': 0.01,
    'kg': 1.0,
    'lb': 0.45359237,
  };

  String category = 'Temperature';
  String from = '°C';
  String to = '°F';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String? checkInput(String? text) {
    if (text == null || text.trim().isEmpty) return 'Enter a value';
    final number = double.tryParse(text);
    if (number == null || !number.isFinite) return 'Numbers only';
    if (category != 'Temperature' && number < 0) {
      return 'Cannot be negative';
    }
    return null;
  }

  String get result {
    if (checkInput(controller.text) != null) return '';
    final value = double.parse(controller.text);
    double answer = value;

    if (category == 'Temperature') {
      if (from == '°C' && to == '°F') answer = value * 9 / 5 + 32;
      if (from == '°F' && to == '°C') answer = (value - 32) * 5 / 9;
    } else {
      answer = value * factors[from]! / factors[to]!;
    }
    return '${answer.toStringAsFixed(2)} $to';
  }

  Widget unitPicker(String value, ValueChanged<String> onPick) {
    return DropdownButton<String>(
      value: value,
      items: [
        for (final unit in units[category]!)
          DropdownMenuItem(value: unit, child: Text(unit)),
      ],
      onChanged: (unit) => setState(() => onPick(unit!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SegmentedButton<String>(
            segments: [
              for (final name in units.keys)
                ButtonSegment(value: name, label: Text(name)),
            ],
            selected: {category},
            showSelectedIcon: false,
            onSelectionChanged: (picked) => setState(() {
              category = picked.first;
              from = units[category]![0];
              to = units[category]![1];
            }),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Value',
              border: OutlineInputBorder(),
            ),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: checkInput,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              unitPicker(from, (unit) => from = unit),
              const Icon(Icons.arrow_forward),
              unitPicker(to, (unit) => to = unit),
            ],
          ),
          const SizedBox(height: 24),
          Text(result, style: Theme.of(context).textTheme.headlineMedium),
        ],
      ),
    );
  }
}
