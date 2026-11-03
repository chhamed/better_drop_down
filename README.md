# BetterDropDown

[![pub package](https://img.shields.io/pub/v/better_drop_down.svg)](https://pub.dev/packages/better_drop_down)
[![pub points](https://img.shields.io/pub/points/better_drop_down)](https://pub.dev/packages/better_drop_down/score)
[![likes](https://img.shields.io/pub/likes/better_drop_down)](https://pub.dev/packages/better_drop_down/score)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/chhamed/better_drop_down/blob/main/LICENSE)

A clean, customizable Flutter dropdown with hover effects, smart menu positioning, keyboard support and dark mode. It's a drop-in replacement for `DropdownButton` that looks good out of the box on mobile, web and desktop.

| 📱 Mobile | 🖱️ Web & desktop (mouse + keyboard) |
| :---: | :---: |
| <img src="https://raw.githubusercontent.com/chhamed/better_drop_down/main/assets/mobile_preview.gif" alt="Mobile demo" width="260"> | <img src="https://raw.githubusercontent.com/chhamed/better_drop_down/main/assets/web_preview.gif" alt="Web and desktop demo with hover and keyboard" width="460"> |

| Light | Long list | Dark |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/chhamed/better_drop_down/main/assets/screenshots/light_menu.png" alt="Menu open in light mode" width="220"> | <img src="https://raw.githubusercontent.com/chhamed/better_drop_down/main/assets/screenshots/long_list.png" alt="Scrollable list with custom colors" width="220"> | <img src="https://raw.githubusercontent.com/chhamed/better_drop_down/main/assets/screenshots/dark_mode.png" alt="Menu open in dark mode" width="220"> |

## Features

- 🎨 **Clean Material look** out of the box: outlined field, rounded corners, elevated menu
- 🖱️ **Hover effects** on web and desktop
- 📐 **Smart positioning**: the menu opens upwards when there is no room below and follows the field while scrolling
- 🌗 **Light & dark mode**: default colors adapt to your theme
- ⌨️ **Keyboard support**: Tab to focus, Enter / Space to open, Escape to close
- ♿ **Accessible**: proper button and selected-state semantics for screen readers
- 🧩 **Any value type**: `String`, `int`, enums, your own models (`BetterDropDown<T>`)
- 🛠️ **Fully customizable**: colors, radius, padding, icon, text style, or your own `InputDecoration`
- 📦 **Zero dependencies**: only Flutter

Supports Android, iOS, Web, macOS, Windows and Linux.

## Installation

```bash
flutter pub add better_drop_down
```

Or add it to your `pubspec.yaml` manually:

```yaml
dependencies:
  better_drop_down: ^1.1.0
```

## Quick start

```dart
import 'package:better_drop_down/better_drop_down.dart';

String? selectedFruit;

BetterDropDown<String>(
  hintText: 'Select a fruit',
  value: selectedFruit,
  onChanged: (value) => setState(() => selectedFruit = value),
  items: const [
    DropdownMenuItem(value: 'apple', child: Text('Apple')),
    DropdownMenuItem(value: 'banana', child: Text('Banana')),
    DropdownMenuItem(value: 'cherry', child: Text('Cherry')),
  ],
)
```

It uses the standard Flutter `DropdownMenuItem`, so moving from `DropdownButton` is straightforward.

## Examples

### Custom colors

```dart
BetterDropDown<String>(
  hintText: 'Select a country',
  value: country,
  borderRadius: 14,
  menuMaxHeight: 220,
  fillColor: Colors.indigo.shade50,
  borderColor: Colors.indigo.shade100,
  focusedBorderColor: Colors.indigo,
  selectedItemColor: Colors.indigo.shade100,
  hoverColor: Colors.indigo.shade50,
  dropdownColor: Colors.white,
  onChanged: (value) => setState(() => country = value),
  items: countries
      .map((c) => DropdownMenuItem(value: c.code, child: Text(c.name)))
      .toList(),
)
```

### Enums with a label and validation message

Pass your own `InputDecoration` to add a label, prefix icon, error text, or to match the rest of your form:

```dart
enum Priority { low, medium, high }

BetterDropDown<Priority>(
  value: priority,
  decoration: InputDecoration(
    labelText: 'Priority',
    prefixIcon: const Icon(Icons.flag_outlined),
    border: const OutlineInputBorder(),
    errorText: priority == null ? 'Please pick a priority' : null,
  ),
  onChanged: (value) => setState(() => priority = value),
  items: [
    for (final p in Priority.values)
      DropdownMenuItem(value: p, child: Text(p.name)),
  ],
)
```

### Disabled items and disabled dropdown

```dart
BetterDropDown<String>(
  enabled: isEditable, // the whole dropdown can be disabled
  value: plan,
  onChanged: (value) => setState(() => plan = value),
  items: const [
    DropdownMenuItem(value: 'free', child: Text('Free')),
    DropdownMenuItem(value: 'pro', child: Text('Pro')),
    DropdownMenuItem(
      value: 'enterprise',
      enabled: false, // this item can't be selected
      child: Text('Enterprise (contact us)'),
    ),
  ],
)
```

### Open or close the menu from code

```dart
final dropDownKey = GlobalKey<BetterDropDownState<String>>();

BetterDropDown<String>(key: dropDownKey, /* ... */);

dropDownKey.currentState?.openMenu();
dropDownKey.currentState?.closeMenu();
final isOpen = dropDownKey.currentState?.isOpen ?? false;
```

A complete runnable app is available in the [`example`](https://github.com/chhamed/better_drop_down/tree/main/example) folder.

## Parameters

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `List<DropdownMenuItem<T>>` | **required** | The items to choose from. `enabled` and `onTap` are respected. |
| `onChanged` | `ValueChanged<T?>` | **required** | Called when the user selects an item. |
| `value` | `T?` | `null` | The selected value. Shows `hintText` when `null` or not found in `items`. |
| `hintText` | `String?` | `null` | Text shown when nothing is selected. |
| `enabled` | `bool` | `true` | Whether the dropdown can be opened. Also disabled when `items` is empty. |
| `icon` | `Widget?` | arrow | Trailing icon. It rotates while the menu is open. |
| `style` | `TextStyle?` | theme | Text style for the selected value, hint and items. |
| `dropdownColor` | `Color?` | white / dark grey | Menu background color. |
| `elevation` | `double` | `8.0` | Menu shadow depth. |
| `menuMaxHeight` | `double?` | `300` | Maximum menu height. It is also limited by the available screen space. |
| `menuOffset` | `double` | `4.0` | Gap between the field and the menu. |
| `borderRadius` | `double` | `8.0` | Corner radius of the field and the menu. |
| `fillColor` | `Color?` | light grey | Field background color. |
| `borderColor` | `Color?` | grey | Field border color. |
| `focusedBorderColor` | `Color?` | black / white | Border color while focused or open. |
| `selectedItemColor` | `Color?` | grey | Background of the selected item in the menu. |
| `hoverColor` | `Color?` | light grey | Background of a hovered item. |
| `itemPadding` | `EdgeInsetsGeometry` | `16 × 8` | Padding around each menu item. |
| `decoration` | `InputDecoration?` | `null` | Replaces the default field decoration completely. |
| `focusNode` | `FocusNode?` | `null` | Optional focus node for the field. |
| `onMenuStateChange` | `ValueChanged<bool>?` | `null` | Called with `true` when the menu opens and `false` when it closes. |

## Contributing

Issues and pull requests are welcome! If you find a bug or have an idea, please [open an issue](https://github.com/chhamed/better_drop_down/issues).

If this package helps you, please give it a 👍 on [pub.dev](https://pub.dev/packages/better_drop_down) and a ⭐ on [GitHub](https://github.com/chhamed/better_drop_down).

## License

MIT. See [LICENSE](https://github.com/chhamed/better_drop_down/blob/main/LICENSE).
