import 'package:better_drop_down/better_drop_down.dart';
import 'package:flutter/material.dart';

void main() => runApp(const ExampleApp());

/// Example app showcasing the main features of [BetterDropDown].
class ExampleApp extends StatefulWidget {
  /// Creates the example app.
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BetterDropDown Example',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: ExamplePage(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: () => setState(() {
          _themeMode =
              _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
        }),
      ),
    );
  }
}

/// A page with several [BetterDropDown] configurations.
class ExamplePage extends StatefulWidget {
  /// Creates the example page.
  const ExamplePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  /// Whether the dark theme is active.
  final bool isDark;

  /// Switches between light and dark theme.
  final VoidCallback onToggleTheme;

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

enum Priority { low, medium, high }

class _ExamplePageState extends State<ExamplePage> {
  String? _fruit;
  String? _country = 'tn';
  Priority? _priority;
  int? _size;

  static const _countries = {
    'tn': 'Tunisia',
    'fr': 'France',
    'de': 'Germany',
    'jp': 'Japan',
    'br': 'Brazil',
    'ca': 'Canada',
    'us': 'United States',
    'in': 'India',
    'au': 'Australia',
    'eg': 'Egypt',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BetterDropDown'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const _Label('Basic'),
              BetterDropDown<String>(
                hintText: 'Select a fruit',
                value: _fruit,
                onChanged: (value) => setState(() => _fruit = value),
                items: const [
                  DropdownMenuItem(value: 'apple', child: Text('Apple')),
                  DropdownMenuItem(value: 'banana', child: Text('Banana')),
                  DropdownMenuItem(value: 'cherry', child: Text('Cherry')),
                  DropdownMenuItem(
                    value: 'durian',
                    enabled: false,
                    child: Text('Durian (out of stock)'),
                  ),
                ],
              ),
              const _Label('Long list with custom colors'),
              BetterDropDown<String>(
                hintText: 'Select a country',
                value: _country,
                menuMaxHeight: 220,
                borderRadius: 14,
                fillColor: Colors.indigo.withAlpha(20),
                borderColor: Colors.indigo.shade100,
                focusedBorderColor: Colors.indigo,
                selectedItemColor: Colors.indigo.withAlpha(40),
                hoverColor: Colors.indigo.withAlpha(20),
                onChanged: (value) => setState(() => _country = value),
                items: [
                  for (final entry in _countries.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: _CountryRow(code: entry.key, name: entry.value),
                    ),
                ],
              ),
              const _Label('Enum values + custom decoration'),
              BetterDropDown<Priority>(
                value: _priority,
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  helperText:
                      'Any InputDecoration works: label, icons, errors…',
                  prefixIcon: Icon(Icons.flag_outlined),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _priority = value),
                items: [
                  for (final p in Priority.values)
                    DropdownMenuItem(value: p, child: Text(p.name)),
                ],
              ),
              const _Label('Custom icon and text style'),
              BetterDropDown<int>(
                hintText: 'Pick a size',
                value: _size,
                icon: const Icon(Icons.unfold_more_rounded, size: 20),
                style: const TextStyle(fontWeight: FontWeight.w600),
                onChanged: (value) => setState(() => _size = value),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Small')),
                  DropdownMenuItem(value: 2, child: Text('Medium')),
                  DropdownMenuItem(value: 3, child: Text('Large')),
                ],
              ),
              const _Label('Disabled'),
              BetterDropDown<String>(
                hintText: 'Not available',
                enabled: false,
                onChanged: (_) {},
                items: const [
                  DropdownMenuItem(value: 'a', child: Text('A')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.labelLarge),
    );
  }
}

class _CountryRow extends StatelessWidget {
  const _CountryRow({required this.code, required this.name});

  final String code;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          padding: const EdgeInsets.symmetric(vertical: 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.indigo,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            code.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(child: Text(name, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
