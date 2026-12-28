import 'package:flutter/material.dart';

class CgpaTab extends StatefulWidget {
  const CgpaTab({super.key});

  @override
  State<CgpaTab> createState() => _CgpaTabState();
}

class Course {
  String code = '';
  int units = 3;
  String? grade;
}

class _CgpaTabState extends State<CgpaTab>
    with AutomaticKeepAliveClientMixin {
  static const points = {'A': 5, 'B': 4, 'C': 3, 'D': 2, 'E': 1, 'F': 0};

  List<Course> courses = [Course()];
  final prevCgpa = TextEditingController();
  final prevUnits = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    prevCgpa.dispose();
    prevUnits.dispose();
    super.dispose();
  }

  Iterable<Course> get graded => courses.where((c) => c.grade != null);

  int get totalUnits => graded.fold(0, (sum, c) => sum + c.units);

  int get totalPoints =>
      graded.fold(0, (sum, c) => sum + c.units * points[c.grade]!);

  double get gpa => totalUnits == 0 ? 0 : totalPoints / totalUnits;

  bool get hasPrevious =>
      prevCgpa.text.isNotEmpty || prevUnits.text.isNotEmpty;

  String? get previousError {
    if (!hasPrevious) return null;
    if (prevCgpa.text.isEmpty || prevUnits.text.isEmpty) {
      return 'Fill in both previous boxes';
    }
    final old = double.tryParse(prevCgpa.text);
    if (old == null || old < 0 || old > 5) {
      return 'Previous CGPA must be from 0 to 5';
    }
    final units = int.tryParse(prevUnits.text);
    if (units == null || units <= 0) {
      return 'Previous units must be a whole number above 0';
    }
    return null;
  }

  double get cgpa {
    if (!hasPrevious || previousError != null) return gpa;
    final old = double.parse(prevCgpa.text);
    final units = int.parse(prevUnits.text);
    return (old * units + totalPoints) / (units + totalUnits);
  }

  String get degreeClass {
    if (previousError != null || (totalUnits == 0 && !hasPrevious)) {
      return '—';
    }
    final value = double.parse(cgpa.toStringAsFixed(2));
    if (value >= 4.50) return 'First Class';
    if (value >= 3.50) return 'Second Class Upper';
    if (value >= 2.40) return 'Second Class Lower';
    if (value >= 1.50) return 'Third Class';
    return 'Below Third Class';
  }

  void reset() {
    setState(() {
      courses = [Course()];
      prevCgpa.clear();
      prevUnits.clear();
    });
  }

  Widget numberField(TextEditingController controller, String label) {
    return Expanded(
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget courseCard(int i) {
    final course = courses[i];
    return Card(
      key: ObjectKey(course),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: course.code,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Course code'),
                onChanged: (v) => course.code = v,
              ),
            ),
            const SizedBox(width: 12),
            DropdownButton<int>(
              value: course.units,
              items: [
                for (int u = 1; u <= 6; u++)
                  DropdownMenuItem(value: u, child: Text('$u units')),
              ],
              onChanged: (v) => setState(() => course.units = v!),
            ),
            const SizedBox(width: 12),
            DropdownButton<String>(
              value: course.grade,
              hint: const Text('Grade'),
              items: [
                for (final g in points.keys)
                  DropdownMenuItem(value: g, child: Text(g)),
              ],
              onChanged: (v) => setState(() => course.grade = v),
            ),
            IconButton(
              tooltip: 'Delete course',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => setState(() => courses.removeAt(i)),
            ),
          ],
        ),
      ),
    );
  }

  Widget resultCard() {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('GPA: ${gpa.toStringAsFixed(2)}', style: text.titleLarge),
            Text(
              previousError != null
                  ? 'CGPA: —'
                  : 'CGPA: ${cgpa.toStringAsFixed(2)}',
              style: text.headlineMedium,
            ),
            Text(degreeClass, style: text.titleMedium),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            numberField(prevCgpa, 'Previous CGPA (optional)'),
            const SizedBox(width: 12),
            numberField(prevUnits, 'Previous total units'),
          ],
        ),
        if (previousError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              previousError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 12),
        for (int i = 0; i < courses.length; i++) courseCard(i),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() => courses.add(Course())),
                icon: const Icon(Icons.add),
                label: const Text('Add course'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: reset,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        resultCard(),
      ],
    );
  }
}