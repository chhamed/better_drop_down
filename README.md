# BetterDropDown

[![pub package](https://img.shields.io/pub/v/better_drop_down.svg)](https://pub.dev/packages/better_drop_down)
[![pub points](https://img.shields.io/pub/points/better_drop_down)](https://pub.dev/packages/better_drop_down/score)
[![likes](https://img.shields.io/pub/likes/better_drop_down)](https://pub.dev/packages/better_drop_down/score)
[![CI](https://github.com/chhamed/better_drop_down/actions/workflows/ci.yml/badge.svg)](https://github.com/chhamed/better_drop_down/actions/workflows/ci.yml)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/chhamed/better_drop_down/blob/main/LICENSE)

A clean, customizable Flutter dropdown with hover effects, smart menu positioning, keyboard navigation and dark mode. It looks good out of the box on mobile, web and desktop, and depends only on Flutter's widgets library, so it fits Material, Cupertino and custom-designed apps alike.

**[Try the live demo](https://chhamed.github.io/better_drop_down/)**: hover, scroll, use the keyboard and switch to dark mode in your browser.

| Mobile | Web and desktop (mouse and keyboard) |
| :---: | :---: |
| <img src="https://raw.githubusercontent.com/chhamed/better_drop_down/main/assets/mobile_preview.gif" alt="Mobile demo" width="260"> | <img src="https://raw.githubusercontent.com/chhamed/better_drop_down/main/assets/web_preview.gif" alt="Web and desktop demo with hover and keyboard" width="460"> |

| Light | Long list | Dark |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/chhamed/better_drop_down/main/assets/screenshots/light_menu.png" alt="Menu open in light mode" width="220"> | <img src="https://raw.githubusercontent.com/chhamed/better_drop_down/main/assets/screenshots/long_list.png" alt="Scrollable list with custom colors" width="220"> | <img src="https://raw.githubusercontent.com/chhamed/better_drop_down/main/assets/screenshots/dark_mode.png" alt="Menu open in dark mode" width="220"> |

## Features

- **Clean look** out of the box: outlined field, rounded corners, elevated menu
- **Hover effects** on web and desktop
- **Smart positioning**: the menu opens upwards when there is no room below and follows the field while scrolling
- **Light and dark mode**: default colors follow your theme
- **Keyboard navigation**: Tab to focus, Enter or Space to open, arrow keys to move, Enter to select, Escape to close
- **Accessible**: button and selected-state semantics for screen readers
- **Any value type**: `String`, `int`, enums, your own models (`BetterDropDown<T>`)
- **Form-ready**: label, helper text, error text and a prefix icon
- **Fully customizable**: colors, radius, padding, icon and text style
- **Zero dependencies**, and no dependency on Material: only `package:flutter/widgets.dart`

Supports Android, iOS, Web, macOS, Windows and Linux.

## Installation

```bash
flutter pub add better_drop_down
```

Or add it to your `pubspec.yaml` manually:

```yaml
dependencies:
  better_drop_down: ^2.0.0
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
    BetterDropDownItem(value: 'apple', child: Text('Apple')),
    BetterDropDownItem(value: 'banana', child: Text('Banana')),
    BetterDropDownItem(value: 'cherry', child: Text('Cherry')),
  ],
)
```

Each `BetterDropDownItem` has a `value`, a `child`, and optionally `enabled: false` and an `onTap` callback.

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
      .map((c) => BetterDropDownItem(value: c.code, child: Text(c.name)))
      .toList(),
)
```

### Enums with a label and validation message

```dart
enum Priority { low, medium, high }

BetterDropDown<Priority>(
  labelText: 'Priority',
  hintText: 'Pick a priority',
  value: priority,
  prefix: const Icon(Icons.flag_outlined),
  helperText: 'Used to sort your tasks',
  errorText: priority == null ? 'Please pick a priority' : null,
  onChanged: (value) => setState(() => priority = value),
  items: [
    for (final p in Priority.values)
      BetterDropDownItem(value: p, child: Text(p.name)),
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
    BetterDropDownItem(value: 'free', child: Text('Free')),
    BetterDropDownItem(value: 'pro', child: Text('Pro')),
    BetterDropDownItem(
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
| `items` | `List<BetterDropDownItem<T>>` | **required** | The items to choose from. `enabled` and `onTap` are respected. |
| `onChanged` | `ValueChanged<T?>` | **required** | Called when the user selects an item. |
| `value` | `T?` | `null` | The selected value. Shows `hintText` when `null` or not found in `items`. |
| `hintText` | `String?` | `null` | Text shown when nothing is selected. |
| `labelText` | `String?` | `null` | Label shown above the field. |
| `helperText` | `String?` | `null` | Hint shown under the field. |
| `errorText` | `String?` | `null` | Error shown under the field; the border turns `errorColor`. |
| `prefix` | `Widget?` | `null` | Widget at the start of the field, such as an icon. |
| `enabled` | `bool` | `true` | Whether the dropdown can be opened. Also disabled when `items` is empty. |
| `icon` | `Widget?` | chevron | Trailing icon. It rotates while the menu is open. |
| `style` | `TextStyle?` | 16 px, surrounding text color | Text style for the selected value, hint and items. |
| `dropdownColor` | `Color?` | white / dark grey | Menu background color. |
| `elevation` | `double` | `8.0` | Menu shadow depth. |
| `menuMaxHeight` | `double?` | `300` | Maximum menu height. It is also limited by the available screen space. |
| `menuOffset` | `double` | `4.0` | Gap between the field and the menu. |
| `borderRadius` | `double` | `8.0` | Corner radius of the field and the menu. |
| `fillColor` | `Color?` | light grey | Field background color. |
| `borderColor` | `Color?` | grey | Field border color. |
| `focusedBorderColor` | `Color?` | black / white | Border color while focused or open. |
| `errorColor` | `Color?` | red | Border and message color when `errorText` is set. |
| `selectedItemColor` | `Color?` | grey | Background of the selected item in the menu. |
| `hoverColor` | `Color?` | light grey | Background of a hovered or keyboard-focused item. |
| `contentPadding` | `EdgeInsetsGeometry` | `16` | Padding inside the field. |
| `itemPadding` | `EdgeInsetsGeometry` | `16 × 8` | Padding around each menu item. |
| `brightness` | `Brightness?` | from text color | Forces the light or dark default colors. |
| `focusNode` | `FocusNode?` | `null` | Optional focus node for the field. |
| `onMenuStateChange` | `ValueChanged<bool>?` | `null` | Called with `true` when the menu opens and `false` when it closes. |

## Theming

Default colors follow light and dark mode automatically: the dropdown reads the surrounding text color, which Material and Cupertino apps set from their theme. Set `brightness` to force one, or pass any color directly. A typical Material setup:

```dart
final scheme = Theme.of(context).colorScheme;

BetterDropDown<String>(
  fillColor: scheme.surfaceContainerHighest,
  focusedBorderColor: scheme.primary,
  selectedItemColor: scheme.secondaryContainer,
  // ...
)
```

## Migrating from 1.x

Version 2.0 no longer depends on `package:flutter/material.dart`, which Flutter 3.50 deprecated in favor of the separate `material_ui` package. The dropdown now works the same whichever design library your app uses.

1. Replace `DropdownMenuItem` with `BetterDropDownItem`. It has the same `value`, `child`, `enabled` and `onTap` parameters.
2. Replace `decoration: InputDecoration(...)` with the new parameters: `labelText`, `helperText`, `errorText` and `prefix` (for `prefixIcon`). Colors and radius already have their own parameters.

Version 1.1.0 stays available for projects that can't migrate yet.

## Contributing

Issues and pull requests are welcome! If you find a bug or have an idea, please [open an issue](https://github.com/chhamed/better_drop_down/issues).

If this package helps you, please like it on [pub.dev](https://pub.dev/packages/better_drop_down) and star it on [GitHub](https://github.com/chhamed/better_drop_down).

## License

MIT. See [LICENSE](https://github.com/chhamed/better_drop_down/blob/main/LICENSE).
