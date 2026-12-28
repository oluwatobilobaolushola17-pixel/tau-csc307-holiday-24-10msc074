import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Student Digital ID')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 56,
                    child: Text('ogit', style: TextStyle(fontSize: 48)),
                  ),
                  const SizedBox(height: 12),
                  Text('Olushola Olwatobiloba favour', style: text.headlineSmall),
                  const Text('Matric No: 24-10MSC074'),
                  const Text('Computer science 300level'),
                  const SizedBox(height: 12),
                  const Text(
                    'i am a computer science student of TAU and i am buliding projects apps with flutter',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.email),
                          title: Text('favourshola79@gmail.com'),
                        ),
                        ListTile(
                          leading: Icon(Icons.phone),
                          title: Text('08029032570'),
                        ),
                        ListTile(
                          leading: Icon(Icons.code),
                          title: Text('github.com/oluwatobilobaolushola17-pixel'),
                        ),
                      ],
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Dark mode'),
                    value: isDark,
                    onChanged: onThemeChanged,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
