import 'package:better_drop_down/better_drop_down.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _items = [
  BetterDropDownItem(value: 'apple', child: Text('Apple')),
  BetterDropDownItem(value: 'banana', child: Text('Banana')),
  BetterDropDownItem(value: 'cherry', enabled: false, child: Text('Cherry')),
];

const _lightInk = Color(0xFF1C1B1F);
const _darkInk = Color(0xFFE6E1E5);

/// A minimal app without Material: a navigator whose overlay hosts the
/// menu, the default keyboard shortcuts, and a text color that tells light
/// from dark.
Widget app(
  Widget child, {
  Color ink = _lightInk,
  Map<ShortcutActivator, Intent>? shortcuts,
}) =>
    WidgetsApp(
      color: const Color(0xFF3F51B5),
      shortcuts: shortcuts,
      textStyle: TextStyle(color: ink, fontSize: 14),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, __) => builder(context),
      ),
      home: child,
    );

Color fieldBorderColor(WidgetTester tester) {
  final container = tester
      .widgetList<Container>(find.descendant(
        of: find.byType(BetterDropDown<String>),
        matching: find.byType(Container),
      ))
      .first;
  final decoration = container.decoration! as BoxDecoration;
  return (decoration.border! as Border).top.color;
}

/// Hosts a [BetterDropDown] that keeps its own selected value.
class _Host extends StatefulWidget {
  const _Host({
    this.initialValue,
    this.items = _items,
    this.enabled = true,
    this.onChanged,
    this.onMenuStateChange,
    this.alignment = Alignment.topCenter,
    this.ink = _lightInk,
  });

  final String? initialValue;
  final List<BetterDropDownItem<String>> items;
  final bool enabled;
  final ValueChanged<String?>? onChanged;
  final ValueChanged<bool>? onMenuStateChange;
  final Alignment alignment;
  final Color ink;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late String? value = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    return app(
      Align(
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
      ink: widget.ink,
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
    await tester.pumpWidget(app(
      BetterDropDown<String>(
        key: key,
        items: _items,
        onChanged: (_) {},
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
    await tester.pumpWidget(app(
      Align(
        alignment: Alignment.topCenter,
        child: BetterDropDown<int>(
          hintText: 'Number',
          items: const [
            BetterDropDownItem(value: 1, child: Text('One')),
            BetterDropDownItem(value: 2, child: Text('Two')),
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

  testWidgets('follows a dark theme from the text color', (tester) async {
    await tester.pumpWidget(const _Host());
    expect(fieldBorderColor(tester), const Color(0xFFE0E0E0));

    await tester.pumpWidget(const _Host(ink: _darkInk));
    expect(fieldBorderColor(tester), const Color(0xFF616161));
    await tester.tap(find.text('Pick a fruit'));
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('brightness overrides the text color', (tester) async {
    await tester.pumpWidget(app(
      BetterDropDown<String>(
        brightness: Brightness.dark,
        items: _items,
        onChanged: (_) {},
      ),
    ));
    expect(fieldBorderColor(tester), const Color(0xFF616161));
  });

  testWidgets('removing the widget while open cleans up the menu',
      (tester) async {
    await tester.pumpWidget(const _Host());
    await tester.tap(find.text('Pick a fruit'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(app(const SizedBox()));
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows a label, a helper and an error', (tester) async {
    Future<void> pump({String? error}) => tester.pumpWidget(app(
          BetterDropDown<String>(
            labelText: 'Fruit',
            helperText: 'Pick one',
            errorText: error,
            items: _items,
            onChanged: (_) {},
          ),
        ));

    await pump();
    expect(find.text('Fruit'), findsOneWidget);
    expect(find.text('Pick one'), findsOneWidget);

    await pump(error: 'Required');
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Pick one'), findsNothing);
    expect(fieldBorderColor(tester), const Color(0xFFB3261E));
  });

  testWidgets('keyboard: arrows move through the menu, Enter selects',
      (tester) async {
    String? changed;
    await tester.pumpWidget(_Host(
      initialValue: 'apple',
      onChanged: (v) => changed = v,
    ));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(changed, 'banana');
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets(
      'arrow keys move through the menu when the app scrolls with '
      'them, as on the web', (tester) async {
    String? changed;
    await tester.pumpWidget(app(
      shortcuts: {
        ...WidgetsApp.defaultShortcuts,
        const SingleActivator(LogicalKeyboardKey.arrowDown):
            const ScrollIntent(direction: AxisDirection.down),
        const SingleActivator(LogicalKeyboardKey.arrowUp):
            const ScrollIntent(direction: AxisDirection.up),
      },
      Align(
        alignment: Alignment.topCenter,
        child: BetterDropDown<String>(
          items: _items,
          onChanged: (v) => changed = v,
        ),
      ),
    ));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(changed, 'banana');
  });

  testWidgets('the selected item is marked for screen readers', (tester) async {
    await tester.pumpWidget(const _Host(initialValue: 'banana'));
    await tester.tap(find.text('Banana'));
    await tester.pumpAndSettle();

    Finder marked(String text) => find.ancestor(
          of: find.text(text).last,
          matching: find.byWidgetPredicate(
            (w) =>
                w is Semantics &&
                w.properties.selected == true &&
                w.properties.button == true,
          ),
        );
    expect(marked('Banana'), findsOneWidget);
    expect(marked('Apple'), findsNothing);
  });
}
