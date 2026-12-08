import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// An item in a [BetterDropDown] menu.
///
/// ```dart
/// BetterDropDownItem(value: 'apple', child: Text('Apple'))
/// ```
@immutable
class BetterDropDownItem<T> {
  /// Creates an item showing [child] that selects [value].
  const BetterDropDownItem({
    this.value,
    required this.child,
    this.enabled = true,
    this.onTap,
  });

  /// The value passed to [BetterDropDown.onChanged] when this item is
  /// selected.
  final T? value;

  /// What the item shows, in the menu and in the field once selected.
  final Widget child;

  /// Whether the item can be selected. Disabled items are shown faded.
  final bool enabled;

  /// Called when the item is selected, before [BetterDropDown.onChanged].
  final VoidCallback? onTap;
}

/// A customizable dropdown with hover effects, smart menu positioning,
/// keyboard support and light and dark themes.
///
/// [BetterDropDown] shows a clean outlined field. Tapping it (or pressing
/// Enter or Space while it is focused) opens a floating menu attached to
/// the field. The menu:
///
/// * follows the field when the page scrolls,
/// * opens upwards automatically when there is not enough room below,
/// * highlights the hovered or focused item and the selected item,
/// * can be navigated with the arrow keys,
/// * closes when tapping outside of it or pressing Escape.
///
/// It works with any value type `T`:
///
/// ```dart
/// BetterDropDown<String>(
///   hintText: 'Select a fruit',
///   value: selectedFruit,
///   items: const [
///     BetterDropDownItem(value: 'apple', child: Text('Apple')),
///     BetterDropDownItem(value: 'banana', child: Text('Banana')),
///   ],
///   onChanged: (value) => setState(() => selectedFruit = value),
/// )
/// ```
///
/// It depends only on Flutter's widgets library, so it works in Material,
/// Cupertino and custom-designed apps. Colors default to a neutral grey
/// palette that follows the light or dark theme, and every color can be
/// overridden.
class BetterDropDown<T> extends StatefulWidget {
  /// Creates a dropdown.
  ///
  /// [items] and [onChanged] are required. If [value] is `null`, or does not
  /// match the value of any item, [hintText] is displayed instead.
  const BetterDropDown({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.hintText,
    this.labelText,
    this.helperText,
    this.errorText,
    this.prefix,
    this.icon,
    this.dropdownColor,
    this.elevation = 8.0,
    this.style,
    this.menuMaxHeight,
    this.enabled = true,
    this.borderRadius = 8.0,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorColor,
    this.selectedItemColor,
    this.hoverColor,
    this.contentPadding =
        const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.menuOffset = 4.0,
    this.brightness,
    this.focusNode,
    this.onMenuStateChange,
  });

  /// The currently selected value.
  ///
  /// If `null`, or if no item has this value, [hintText] is displayed.
  final T? value;

  /// Called when the user selects an item.
  final ValueChanged<T?> onChanged;

  /// The items the user can choose from.
  final List<BetterDropDownItem<T>> items;

  /// Text displayed when no value is selected.
  final String? hintText;

  /// A label shown above the field, such as "Country".
  final String? labelText;

  /// A hint shown under the field. Replaced by [errorText] when that is
  /// set.
  final String? helperText;

  /// An error shown under the field. When set, the border takes the
  /// [errorColor].
  final String? errorText;

  /// A widget shown at the start of the field, such as an icon.
  final Widget? prefix;

  /// Widget displayed at the end of the field.
  ///
  /// Defaults to a down chevron. It rotates while the menu is open.
  final Widget? icon;

  /// Background color of the menu.
  ///
  /// Defaults to white in light themes and dark grey in dark themes.
  final Color? dropdownColor;

  /// Shadow depth of the menu. Defaults to `8.0`.
  final double elevation;

  /// Text style applied to the selected value, the hint and the menu items.
  ///
  /// It is merged on top of the surrounding [DefaultTextStyle], at 16
  /// logical pixels.
  final TextStyle? style;

  /// Maximum height of the menu. Defaults to `300`.
  ///
  /// The menu is also limited to the space available on screen.
  final double? menuMaxHeight;

  /// Whether the user can open the dropdown. Defaults to `true`.
  ///
  /// The dropdown is also disabled when [items] is empty.
  final bool enabled;

  /// Corner radius of the field and the menu. Defaults to `8.0`.
  final double borderRadius;

  /// Background color of the field.
  final Color? fillColor;

  /// Border color of the field when it is not focused.
  final Color? borderColor;

  /// Border color of the field when it is focused or the menu is open.
  final Color? focusedBorderColor;

  /// Color of the border and the message when [errorText] is set.
  final Color? errorColor;

  /// Background color of the selected item in the menu.
  final Color? selectedItemColor;

  /// Background color of a menu item while the pointer hovers over it or
  /// it has keyboard focus.
  final Color? hoverColor;

  /// Padding inside the field.
  final EdgeInsetsGeometry contentPadding;

  /// Padding around each menu item.
  final EdgeInsetsGeometry itemPadding;

  /// Vertical gap between the field and the menu. Defaults to `4.0`.
  final double menuOffset;

  /// Whether to use the light or dark default colors.
  ///
  /// By default it follows the surrounding text color: light text means a
  /// dark theme. Material and Cupertino apps set that color from their
  /// theme.
  final Brightness? brightness;

  /// An optional focus node for the field.
  final FocusNode? focusNode;

  /// Called with `true` when the menu opens and `false` when it closes.
  final ValueChanged<bool>? onMenuStateChange;

  @override
  BetterDropDownState<T> createState() => BetterDropDownState<T>();
}

/// The state of a [BetterDropDown].
///
/// Use a [GlobalKey] to open or close the menu programmatically with
/// [openMenu] and [closeMenu].
class BetterDropDownState<T> extends State<BetterDropDown<T>> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  FocusNode? _internalFocusNode;

  double _menuWidth = 0;
  double _menuMaxHeight = 300;
  bool _openUpwards = false;
  bool _focusFirstItem = false;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  bool get _isEnabled => widget.enabled && widget.items.isNotEmpty;

  /// Whether the menu is currently open.
  bool get isOpen => _overlayEntry != null;

  /// Opens the menu, if the dropdown is enabled.
  void openMenu() => _open(focusItem: false);

  void _open({required bool focusItem}) {
    if (isOpen || !_isEnabled || !mounted) return;

    final box = context.findRenderObject() as RenderBox?;
    final overlay = Overlay.of(context);
    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || overlayBox == null) return;

    final topLeft = box.localToGlobal(Offset.zero, ancestor: overlayBox);
    final padding = MediaQuery.paddingOf(context);
    const screenMargin = 8.0;
    final spaceBelow = overlayBox.size.height -
        topLeft.dy -
        box.size.height -
        padding.bottom -
        widget.menuOffset -
        screenMargin;
    final spaceAbove =
        topLeft.dy - padding.top - widget.menuOffset - screenMargin;
    final desired = widget.menuMaxHeight ?? 300;

    _menuWidth = box.size.width;
    _openUpwards = spaceBelow < desired && spaceAbove > spaceBelow;
    final available = _openUpwards ? spaceAbove : spaceBelow;
    _menuMaxHeight = available.clamp(48.0, desired).toDouble();
    _focusFirstItem = focusItem;

    _overlayEntry = OverlayEntry(builder: _buildOverlay);
    overlay.insert(_overlayEntry!);
    setState(() {});
    widget.onMenuStateChange?.call(true);
  }

  /// Closes the menu if it is open.
  void closeMenu() {
    final entry = _overlayEntry;
    if (entry == null) return;
    _overlayEntry = null;
    entry.remove();
    entry.dispose();
    if (mounted) setState(() {});
    widget.onMenuStateChange?.call(false);
  }

  Object? _toggleFromKeyboard() {
    isOpen ? closeMenu() : _open(focusItem: true);
    return null;
  }

  void _select(BetterDropDownItem<T> item) {
    item.onTap?.call();
    widget.onChanged(item.value);
    closeMenu();
    _focusNode.requestFocus();
  }

  @override
  void didUpdateWidget(covariant BetterDropDown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode && widget.focusNode != null) {
      _internalFocusNode?.dispose();
      _internalFocusNode = null;
    }
    if (!isOpen) return;
    if (!_isEnabled) {
      closeMenu();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _overlayEntry?.markNeedsBuild();
    });
  }

  @override
  void dispose() {
    final entry = _overlayEntry;
    _overlayEntry = null;
    entry?.remove();
    entry?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  bool _isDark(TextStyle base) {
    if (widget.brightness case final brightness?) {
      return brightness == Brightness.dark;
    }
    final color = base.color;
    return color != null && color.computeLuminance() > 0.5;
  }

  _Colors _colors(TextStyle base) {
    final dark = _isDark(base);
    return _Colors(
      fill: widget.fillColor ?? (dark ? _Grey.s900 : _Grey.s50),
      border: widget.borderColor ?? (dark ? _Grey.s700 : _Grey.s300),
      focusedBorder: widget.focusedBorderColor ??
          (dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000)),
      error: widget.errorColor ??
          (dark ? const Color(0xFFF2B8B5) : const Color(0xFFB3261E)),
      menu:
          widget.dropdownColor ?? (dark ? _Grey.s800 : const Color(0xFFFFFFFF)),
      selected: widget.selectedItemColor ?? (dark ? _Grey.s700 : _Grey.s200),
      hover: widget.hoverColor ?? (dark ? _Grey.s600 : _Grey.s100),
      text: base.color ??
          (dark ? const Color(0xFFFFFFFF) : const Color(0xDD000000)),
      muted: dark ? _Grey.s400 : _Grey.s600,
      disabled: dark ? const Color(0x61FFFFFF) : const Color(0x61000000),
    );
  }

  TextStyle _textStyle(TextStyle base, _Colors colors) => base
      .copyWith(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        color: colors.text,
        decoration: TextDecoration.none,
      )
      .merge(widget.style);

  Widget _buildOverlay(BuildContext overlayContext) {
    final base = DefaultTextStyle.of(context).style;
    final colors = _colors(base);
    final textStyle = _textStyle(base, colors);
    final radius = BorderRadius.circular(widget.borderRadius);
    final elevation = widget.elevation;
    var initialFocus = -1;
    if (_focusFirstItem) {
      initialFocus = widget.items.indexWhere(
        (item) => item.enabled && item.value == widget.value,
      );
      if (initialFocus < 0) {
        initialFocus = widget.items.indexWhere((item) => item.enabled);
      }
    }

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: closeMenu,
          ),
        ),
        CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          targetAnchor: _openUpwards ? Alignment.topLeft : Alignment.bottomLeft,
          followerAnchor:
              _openUpwards ? Alignment.bottomLeft : Alignment.topLeft,
          offset: Offset(
            0,
            _openUpwards ? -widget.menuOffset : widget.menuOffset,
          ),
          child: Actions(
            actions: <Type, Action<Intent>>{
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) {
                  closeMenu();
                  _focusNode.requestFocus();
                  return null;
                },
              ),
            },
            child: Shortcuts(
              shortcuts: const <ShortcutActivator, Intent>{
                SingleActivator(LogicalKeyboardKey.arrowDown):
                    NextFocusIntent(),
                SingleActivator(LogicalKeyboardKey.arrowUp):
                    PreviousFocusIntent(),
              },
              child: FocusScope(
                child: SizedBox(
                  width: _menuWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.menu,
                      borderRadius: radius,
                      boxShadow: elevation <= 0
                          ? null
                          : [
                              BoxShadow(
                                color: const Color(0x24000000),
                                blurRadius: elevation * 1.5,
                                offset: Offset(0, elevation / 2),
                              ),
                              BoxShadow(
                                color: const Color(0x14000000),
                                blurRadius: elevation / 2,
                                offset: Offset(0, elevation / 8),
                              ),
                            ],
                    ),
                    child: ClipRRect(
                      borderRadius: radius,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: _menuMaxHeight),
                        child: DefaultTextStyle(
                          style: textStyle,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: widget.items.length,
                            itemBuilder: (context, index) {
                              final item = widget.items[index];
                              return _MenuItem(
                                selected: item.value == widget.value,
                                enabled: item.enabled,
                                autofocus: index == initialFocus,
                                padding: widget.itemPadding,
                                colors: colors,
                                onSelect: () => _select(item),
                                child: item.child,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  BetterDropDownItem<T>? get _selectedItem {
    if (widget.value == null) return null;
    for (final item in widget.items) {
      if (item.value == widget.value) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final colors = _colors(base);
    final textStyle = _textStyle(base, colors);
    final active = isOpen || _focusNode.hasFocus;
    final hasError = widget.errorText != null;

    final selectedItem = _selectedItem;
    final Widget content;
    if (selectedItem != null) {
      content = selectedItem.child;
    } else if (widget.hintText != null) {
      content = Text(
        widget.hintText!,
        style: TextStyle(color: colors.muted, fontWeight: FontWeight.w400),
        overflow: TextOverflow.ellipsis,
      );
    } else {
      content = const SizedBox.shrink();
    }

    final icon = AnimatedRotation(
      turns: isOpen ? 0.5 : 0,
      duration: const Duration(milliseconds: 200),
      child: widget.icon ??
          CustomPaint(
            size: const Size.square(20),
            painter: _ChevronPainter(colors.muted),
          ),
    );

    Widget field = Container(
      padding: widget.contentPadding,
      decoration: BoxDecoration(
        color: colors.fill,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: active
              ? colors.focusedBorder
              : (hasError ? colors.error : colors.border),
        ),
      ),
      child: DefaultTextStyle(
        style: textStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: IconTheme.merge(
          data: IconThemeData(color: colors.muted, size: 20),
          child: Row(
            children: [
              if (widget.prefix case final prefix?) ...[
                prefix,
                const SizedBox(width: 12),
              ],
              Expanded(child: content),
              const SizedBox(width: 8),
              icon,
            ],
          ),
        ),
      ),
    );

    if (!_isEnabled) {
      field = Opacity(opacity: 0.6, child: field);
    }

    field = CompositedTransformTarget(
      link: _layerLink,
      child: Semantics(
        button: true,
        enabled: _isEnabled,
        label: widget.labelText,
        child: FocusableActionDetector(
          enabled: _isEnabled,
          focusNode: _focusNode,
          mouseCursor:
              _isEnabled ? SystemMouseCursors.click : MouseCursor.defer,
          onFocusChange: (_) {
            if (mounted) setState(() {});
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => _toggleFromKeyboard(),
            ),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: (_) => _toggleFromKeyboard(),
            ),
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (_) {
                closeMenu();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _isEnabled
                ? () {
                    _focusNode.requestFocus();
                    isOpen ? closeMenu() : openMenu();
                  }
                : null,
            child: field,
          ),
        ),
      ),
    );

    final message = widget.errorText ?? widget.helperText;
    if (widget.labelText == null && message == null) return field;
    final small = base.copyWith(
      fontSize: 12,
      height: 1.4,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.2,
      decoration: TextDecoration.none,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.labelText case final label?) ...[
          ExcludeSemantics(
            child: Text(
              label,
              style: small.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: hasError ? colors.error : colors.text,
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
        field,
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 4, right: 16),
            child: Text(
              message,
              style: small.copyWith(
                color: hasError ? colors.error : colors.muted,
              ),
            ),
          ),
      ],
    );
  }
}

class _MenuItem extends StatefulWidget {
  const _MenuItem({
    required this.selected,
    required this.enabled,
    required this.autofocus,
    required this.padding,
    required this.colors,
    required this.onSelect,
    required this.child,
  });

  final bool selected;
  final bool enabled;
  final bool autofocus;
  final EdgeInsetsGeometry padding;
  final _Colors colors;
  final VoidCallback onSelect;
  final Widget child;

  @override
  State<_MenuItem> createState() => _MenuItemState();
}

class _MenuItemState extends State<_MenuItem> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    Widget child = Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: widget.padding,
      alignment: AlignmentDirectional.centerStart,
      color: widget.enabled && (_hovered || _focused)
          ? colors.hover
          : (widget.selected ? colors.selected : null),
      child: widget.child,
    );
    if (!widget.enabled) {
      child = DefaultTextStyle.merge(
        style: TextStyle(color: colors.disabled),
        child: child,
      );
    }
    return Semantics(
      selected: widget.selected,
      button: true,
      enabled: widget.enabled,
      child: FocusableActionDetector(
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        mouseCursor: widget.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onSelect();
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) {
              widget.onSelect();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled ? widget.onSelect : null,
          child: child,
        ),
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.3, h * 0.4)
        ..lineTo(w * 0.5, h * 0.6)
        ..lineTo(w * 0.7, h * 0.4),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) => oldDelegate.color != color;
}

abstract final class _Grey {
  static const s50 = Color(0xFFFAFAFA);
  static const s100 = Color(0xFFF5F5F5);
  static const s200 = Color(0xFFEEEEEE);
  static const s300 = Color(0xFFE0E0E0);
  static const s400 = Color(0xFFBDBDBD);
  static const s600 = Color(0xFF757575);
  static const s700 = Color(0xFF616161);
  static const s800 = Color(0xFF424242);
  static const s900 = Color(0xFF212121);
}

class _Colors {
  const _Colors({
    required this.fill,
    required this.border,
    required this.focusedBorder,
    required this.error,
    required this.menu,
    required this.selected,
    required this.hover,
    required this.text,
    required this.muted,
    required this.disabled,
  });

  final Color fill;
  final Color border;
  final Color focusedBorder;
  final Color error;
  final Color menu;
  final Color selected;
  final Color hover;
  final Color text;
  final Color muted;
  final Color disabled;
}
