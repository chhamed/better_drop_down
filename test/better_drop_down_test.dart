import 'package:better_drop_down/better_drop_down.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _items = [
  DropdownMenuItem(value: 'apple', child: Text('Apple')),
  DropdownMenuItem(value: 'banana', child: Text('Banana')),
  DropdownMenuItem(value: 'cherry', enabled: false, child: Text('Cherry')),
];

/// Hosts a [BetterDropDown] that keeps its own selected value.
class _Host extends StatefulWidget {
  const _Host({
    this.initialValue,
    this.items = _items,
    this.enabled = true,
    this.onChanged,
    this.onMenuStateChange,
    this.alignment = Alignment.topCenter,
    this.theme,
  });

  final String? initialValue;
  final List<DropdownMenuItem<String>> items;
  final bool enabled;
  final ValueChanged<String?>? onChanged;
  final ValueChanged<bool>? onMenuStateChange;
  final Alignment alignment;
  final ThemeData? theme;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late String? value = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: widget.theme,
      home: Scaffold(
        body: Align(
          alignment: widget.alignment,
          child: SizedBox(
            width: 300,
            child: BetterDropDown<String>(
              hintText: 'Pick a fruit',
              value: value,
              items: widget.items,
              enabled: widget.enabled,
              onMenuStateChange: widget.onMenuStateChange,
              onChanged: (v) {
                widget.onChanged?.call(v);
                setState(() => value = v);
              },
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('shows the hint when no value is selected', (tester) async {
    await tester.pumpWidget(const _Host());
    expect(find.text('Pick a fruit'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('shows the selected item', (tester) async {
    await tester.pumpWidget(const _Host(initialValue: 'banana'));
    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Pick a fruit'), findsNothing);
  });

  testWidgets('shows the hint when the value matches no item', (tester) async {
    await tester.pumpWidget(const _Host(initialValue: 'mango'));
    expect(find.text('Pick a fruit'), findsOneWidget);
  });

  testWidgets('opens the menu and selects an item', (tester) async {
    String? changed;
    final states = <bool>[];
    await tester.pumpWidget(_Host(
      onChanged: (v) => changed = v,
      onMenuStateChange: states.add,
    ));

    await tester.tap(find.text('Pick a fruit'));
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('Banana'), findsOneWidget);

    await tester.tap(find.text('Banana'));
    await tester.pumpAndSettle();

    expect(changed, 'banana');
    expect(states, [true, false]);
    // Menu is closed, only the field shows the selection.
    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('tapping outside closes the menu without selecting',
      (tester) async {
    String? changed;
    await tester.pumpWidget(_Host(onChanged: (v) => changed = v));

    await tester.tap(find.text('Pick a fruit'));
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsOneWidget);

    await tester.tapAt(const Offset(5, 590));
    await tester.pumpAndSettle();

    expect(find.text('Apple'), findsNothing);
    expect(changed, isNull);
  });

  testWidgets('disabled items cannot be selected', (tester) async {
    String? changed;
    await tester.pumpWidget(_Host(onChanged: (v) => changed = v));

    await tester.tap(find.text('Pick a fruit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cherry'));
    await tester.pumpAndSettle();

    expect(changed, isNull);
    expect(find.text('Cherry'), findsOneWidget); // menu still open
  });

  testWidgets('does not open when disabled', (tester) async {
    await tester.pumpWidget(const _Host(enabled: false));
    await tester.tap(find.text('Pick a fruit'));
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('does not crash or open with no items', (tester) async {
    await tester.pumpWidget(const _Host(items: [], initialValue: 'apple'));
    expect(find.text('Pick a fruit'), findsOneWidget);
    await tester.tap(find.text('Pick a fruit'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens upwards when there is no room below', (tester) async {
    await tester.pumpWidget(const _Host(alignment: Alignment.bottomCenter));
    final fieldTop = tester.getTopLeft(find.text('Pick a fruit')).dy;

    await tester.tap(find.text('Pick a fruit'));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Apple')).dy, lessThan(fieldTop));
  });

  testWidgets('keyboard: Enter opens, Escape closes', (tester) async {
    await tester.pumpWidget(const _Host());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('can be controlled with a GlobalKey', (tester) async {
    final key = GlobalKey<BetterDropDownState<String>>();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BetterDropDown<String>(
          key: key,
          items: _items,
          onChanged: (_) {},
        ),
      ),
    ));

    key.currentState!.openMenu();
    await tester.pumpAndSettle();
    expect(key.currentState!.isOpen, isTrue);
    expect(find.text('Apple'), findsOneWidget);

    key.currentState!.closeMenu();
    await tester.pumpAndSettle();
    expect(key.currentState!.isOpen, isFalse);
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('works with non-String values', (tester) async {
    int? selected;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BetterDropDown<int>(
          hintText: 'Number',
          items: const [
            DropdownMenuItem(value: 1, child: Text('One')),
            DropdownMenuItem(value: 2, child: Text('Two')),
          ],
          onChanged: (v) => selected = v,
        ),
      ),
    ));

    await tester.tap(find.text('Number'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, 2);
  });

  testWidgets('renders in dark mode', (tester) async {
    await tester.pumpWidget(_Host(theme: ThemeData.dark()));
    await tester.tap(find.text('Pick a fruit'));
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('removing the widget while open cleans up the menu',
      (tester) async {
    await tester.pumpWidget(const _Host());
    await tester.tap(find.text('Pick a fruit'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('custom decoration label is not floated when empty',
      (tester) async {
    Future<InputDecorator> pump(String? value) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: BetterDropDown<String>(
            value: value,
            decoration: const InputDecoration(labelText: 'Fruit'),
            items: _items,
            onChanged: (_) {},
          ),
        ),
      ));
      return tester.widget<InputDecorator>(find.byType(InputDecorator));
    }

    expect((await pump(null)).isEmpty, isTrue);
    expect((await pump('apple')).isEmpty, isFalse);
  });
}
