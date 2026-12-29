import 'package:flutter/material.dart';

class ConverterTab extends StatefulWidget {
  const ConverterTab({super.key});

  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<ConverterTab>
    with AutomaticKeepAliveClientMixin {
  // Each number is the unit's size in metres or kilograms.
  static const units = {
    'Temperature': {'°C': 0.0, '°F': 0.0, 'K': 0.0},
    'Length': {'m': 1.0, 'km': 1000.0, 'ft': 0.3048, 'mi': 1609.344},
    'Weight': {'kg': 1.0, 'g': 0.001, 'lb': 0.45359237},
  };

  String category = 'Temperature';
  String from = '°C';
  String to = '°F';
  final input = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  String get result{
    if (input.text.isEmpty) return 'Enter a value';
    final v = double.tryParse(input.text);
    if (v == null) return 'Numbers only';
    if (category != 'Temperature' && v < 0) {
      return 'Cannot be negative';
    }

    double out;
    if (category == 'Temperature') {
      final c = from == '°F'
          ? (v - 32) * 5 / 9
          : from == 'K'
          ? v - 273.15
          : v;
      out = to == '°F'
          ? c * 9 / 5 + 32
          : to == 'K'
          ? c + 273.15
          : c;
    } else {
      out = v * units[category]![from]! / units[category]![to]!;
    }
    return '${out.toStringAsFixed(4)} $to';
  }

  Widget unitPicker(String label, String value, ValueChanged<String> onPick) {
    return Expanded(
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isDense: true,
            isExpanded: true,
            items: [
              for (final u in units[category]!.keys)
                DropdownMenuItem(value: u, child: Text(u)),
            ],
            onChanged: (u) => setState(() => onPick(u!)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: [
                      for (final c in units.keys)
                        ButtonSegment(
                          value: c,
                          label: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            child: FittedBox(
                              child: Text(
                                c,
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                          ),
                        ),
                    ],
                    selected: {category},
                    onSelectionChanged: (s) => setState(() {
                      category = s.first;
                      from = units[category]!.keys.first;
                      to = units[category]!.keys.elementAt(1);
                    }),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: input,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Enter value',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      unitPicker('From', from, (u) => from = u),
                      IconButton(
                        tooltip: 'Swap units',
                        icon: const Icon(Icons.swap_horiz),
                        onPressed: () => setState(() {
                          final old = from;
                          from = to;
                          to = old;
                        }),
                      ),
                      unitPicker('To', to, (u) => to = u),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Result', style: theme.textTheme.labelLarge),
                  Text(result, style: theme.textTheme.headlineMedium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}