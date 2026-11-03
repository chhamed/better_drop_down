import 'package:flutter/material.dart';

/// A customizable, Material-styled dropdown with hover effects.
///
/// [BetterDropDown] shows a clean outlined field. Tapping it (or pressing
/// Enter / Space while it is focused) opens a floating menu attached to the
/// field. The menu:
///
/// * follows the field when the page scrolls,
/// * opens upwards automatically when there is not enough room below,
/// * highlights the hovered item (web / desktop) and the selected item,
/// * closes when tapping outside of it or pressing Escape.
///
/// It works with any value type `T`:
///
/// ```dart
/// BetterDropDown<String>(
///   hintText: 'Select a fruit',
///   value: selectedFruit,
///   items: const [
///     DropdownMenuItem(value: 'apple', child: Text('Apple')),
///     DropdownMenuItem(value: 'banana', child: Text('Banana')),
///   ],
///   onChanged: (value) => setState(() => selectedFruit = value),
/// )
/// ```
///
/// Colors default to a neutral grey palette that adapts to light and dark
/// themes, and every color can be overridden.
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
    this.selectedItemColor,
    this.hoverColor,
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.menuOffset = 4.0,
    this.decoration,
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
  ///
  /// [DropdownMenuItem.enabled] and [DropdownMenuItem.onTap] are respected.
  final List<DropdownMenuItem<T>> items;

  /// Text displayed when no value is selected.
  final String? hintText;

  /// Widget displayed at the end of the field.
  ///
  /// Defaults to a rounded down-arrow. It rotates while the menu is open.
  final Widget? icon;

  /// Background color of the menu.
  ///
  /// Defaults to white in light themes and dark grey in dark themes.
  final Color? dropdownColor;

  /// Shadow depth of the menu. Defaults to `8.0`.
  final double elevation;

  /// Text style applied to the selected value, the hint and the menu items.
  ///
  /// It is merged on top of the theme's `titleMedium` text style.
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

  /// Background color of the selected item in the menu.
  final Color? selectedItemColor;

  /// Background color of a menu item while the pointer hovers over it.
  final Color? hoverColor;

  /// Padding around each menu item.
  final EdgeInsetsGeometry itemPadding;

  /// Vertical gap between the field and the menu. Defaults to `4.0`.
  final double menuOffset;

  /// Replaces the default field decoration.
  ///
  /// Useful to add a `labelText`, `errorText`, `prefixIcon`, or to match
  /// your app's own input style. When provided, [fillColor], [borderColor],
  /// [focusedBorderColor] and [borderRadius] are not applied to the field.
  final InputDecoration? decoration;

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

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  bool get _isEnabled => widget.enabled && widget.items.isNotEmpty;

  /// Whether the menu is currently open.
  bool get isOpen => _overlayEntry != null;

  /// Opens the menu, if the dropdown is enabled.
  void openMenu() {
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

  void _toggleMenu() => isOpen ? closeMenu() : openMenu();

  void _select(DropdownMenuItem<T> item) {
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
    // Rebuild the menu with the new items / value after this frame.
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

  _BetterDropDownColors _colors(ThemeData theme) {
    final dark = theme.brightness == Brightness.dark;
    return _BetterDropDownColors(
      fill: widget.fillColor ??
          (dark ? Colors.grey.shade900 : Colors.grey.shade50),
      border: widget.borderColor ??
          (dark ? Colors.grey.shade700 : Colors.grey.shade300),
      focusedBorder:
          widget.focusedBorderColor ?? (dark ? Colors.white : Colors.black),
      menu:
          widget.dropdownColor ?? (dark ? Colors.grey.shade800 : Colors.white),
      selected: widget.selectedItemColor ??
          (dark ? Colors.grey.shade700 : Colors.grey.shade200),
      hover: widget.hoverColor ??
          (dark ? Colors.grey.shade600 : Colors.grey.shade100),
      muted: dark ? Colors.grey.shade400 : Colors.grey.shade600,
    );
  }

  TextStyle _textStyle(ThemeData theme) =>
      (theme.textTheme.titleMedium ?? const TextStyle(fontSize: 16))
          .merge(widget.style);

  Widget _buildOverlay(BuildContext overlayContext) {
    final theme = Theme.of(context);
    final colors = _colors(theme);
    final textStyle = _textStyle(theme);
    final radius = BorderRadius.circular(widget.borderRadius);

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
            child: SizedBox(
              width: _menuWidth,
              child: Material(
                elevation: widget.elevation,
                color: colors.menu,
                borderRadius: radius,
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: _menuMaxHeight),
                  child: DefaultTextStyle(
                    style: textStyle,
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: widget.items.length,
                      itemBuilder: (context, index) =>
                          _buildItem(widget.items[index], colors, theme),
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

  Widget _buildItem(
    DropdownMenuItem<T> item,
    _BetterDropDownColors colors,
    ThemeData theme,
  ) {
    final selected = item.value == widget.value;
    Widget child = Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: widget.itemPadding,
      alignment: AlignmentDirectional.centerStart,
      child: item.child,
    );
    if (!item.enabled) {
      child = DefaultTextStyle.merge(
        style: TextStyle(color: theme.disabledColor),
        child: child,
      );
    }
    return Semantics(
      selected: selected,
      child: Ink(
        color: selected ? colors.selected : null,
        child: InkWell(
          onTap: item.enabled ? () => _select(item) : null,
          hoverColor: colors.hover,
          child: child,
        ),
      ),
    );
  }

  DropdownMenuItem<T>? get _selectedItem {
    if (widget.value == null) return null;
    for (final item in widget.items) {
      if (item.value == widget.value) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors(theme);
    final textStyle = _textStyle(theme);
    final active = isOpen || _focusNode.hasFocus;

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
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: colors.muted,
          ),
    );

    final radius = BorderRadius.circular(widget.borderRadius);
    final decoration = widget.decoration ??
        InputDecoration(
          border: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: colors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: colors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: colors.focusedBorder),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: colors.border),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          filled: true,
          fillColor: colors.fill,
        );

    Widget field = InputDecorator(
      decoration: decoration.copyWith(enabled: _isEnabled),
      isFocused: active,
      isEmpty: selectedItem == null && widget.hintText == null,
      child: DefaultTextStyle(
        style: textStyle,
        child: Row(
          children: [
            Expanded(child: content),
            const SizedBox(width: 8),
            icon,
          ],
        ),
      ),
    );

    if (!_isEnabled) {
      field = Opacity(opacity: 0.6, child: field);
    }

    return CompositedTransformTarget(
      link: _layerLink,
      child: Semantics(
        button: true,
        enabled: _isEnabled,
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
              onInvoke: (_) {
                _toggleMenu();
                return null;
              },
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
                    _toggleMenu();
                  }
                : null,
            child: field,
          ),
        ),
      ),
    );
  }
}

class _BetterDropDownColors {
  const _BetterDropDownColors({
    required this.fill,
    required this.border,
    required this.focusedBorder,
    required this.menu,
    required this.selected,
    required this.hover,
    required this.muted,
  });

  final Color fill;
  final Color border;
  final Color focusedBorder;
  final Color menu;
  final Color selected;
  final Color hover;
  final Color muted;
}
