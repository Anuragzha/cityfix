import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons/cityfix_icons.dart';
import '../models/india_location.dart';
import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';

/// Standard CityFix form input field with dark surface styling (`8px` radius).
class CityFixTextField extends StatelessWidget {
  const CityFixTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.autofillHints,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onTap;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (label != null && label!.trim().isNotEmpty) ...<Widget>[
          Text(
            label!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: CityFixTypography.labelMedium.copyWith(
              color: CityFixColors.textSecondary,
            ),
          ),
          const SizedBox(height: CityFixSpacing.xs),
        ],
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          obscureText: obscureText,
          readOnly: readOnly,
          enabled: enabled,
          maxLines: obscureText ? 1 : maxLines,
          minLines: obscureText ? 1 : minLines,
          maxLength: maxLength,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          onTap: onTap,
          autofillHints: autofillHints,
          style: CityFixTypography.bodyLarge.copyWith(
            color: CityFixColors.textPrimary,
          ),
          cursorColor: CityFixColors.primaryAccent,
          decoration: InputDecoration(
            hintText: hintText,
            helperText: helperText,
            errorText: errorText,
            counterStyle: CityFixTypography.labelSmall,
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20) : null,
            suffixIcon: suffixIcon != null
                ? IconButton(
                    icon: Icon(suffixIcon, size: 20),
                    onPressed: onSuffixTap,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Search bar widget matching CityFix mobile home and admin header search.
class CityFixSearchBar extends StatefulWidget {
  const CityFixSearchBar({
    super.key,
    this.controller,
    this.hintText = 'Search issues...',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.onFilterTap,
    this.readOnly = false,
    this.onTap,
  });

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final VoidCallback? onFilterTap;
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  State<CityFixSearchBar> createState() => _CityFixSearchBarState();
}

class _CityFixSearchBarState extends State<CityFixSearchBar> {
  late final TextEditingController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _controller.text.isNotEmpty;

    return TextField(
      controller: _controller,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: TextInputAction.search,
      style: CityFixTypography.bodyMedium.copyWith(
        color: CityFixColors.textPrimary,
      ),
      cursorColor: CityFixColors.primaryAccent,
      decoration: InputDecoration(
        hintText: widget.hintText,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: CityFixSpacing.sm,
          vertical: CityFixSpacing.sm,
        ),
        prefixIcon: const Icon(CityFixIcons.search, size: 20),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (hasText)
              IconButton(
                tooltip: 'Clear search',
                icon: const Icon(CityFixIcons.close, size: 18),
                onPressed: () {
                  _controller.clear();
                  widget.onChanged?.call('');
                  widget.onClear?.call();
                },
              ),
            if (widget.onFilterTap != null)
              IconButton(
                tooltip: 'Filters',
                icon: const Icon(CityFixIcons.filter, size: 18),
                onPressed: widget.onFilterTap,
              ),
          ],
        ),
      ),
    );
  }
}

/// Specialized 6-digit Indian PIN code field with deterministic region lookup.
class CityFixPinCodeField extends StatefulWidget {
  const CityFixPinCodeField({
    super.key,
    this.controller,
    this.label = 'Indian PIN Code',
    this.hintText = 'e.g. 173205',
    this.lookupService = const OfflineIndiaPinLookupService(),
    this.onPinResolved,
    this.onChanged,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String? label;
  final String hintText;
  final LocationLookupService lookupService;
  final ValueChanged<PinCodeResolution?>? onPinResolved;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  @override
  State<CityFixPinCodeField> createState() => _CityFixPinCodeFieldState();
}

class _CityFixPinCodeFieldState extends State<CityFixPinCodeField> {
  late final TextEditingController _controller;
  late final bool _ownsController;
  PinCodeResolution? _resolution;
  String? _validationError;
  int _lookupGeneration = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    if (_controller.text.isNotEmpty) {
      unawaited(_handleInput(_controller.text, notifyCallback: false));
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _handleInput(String value, {bool notifyCallback = true}) async {
    final trimmed = value.trim();
    final currentGen = ++_lookupGeneration;

    if (trimmed.isEmpty) {
      setState(() {
        _resolution = null;
        _validationError = null;
      });
      if (notifyCallback) widget.onPinResolved?.call(null);
      return;
    }

    if (trimmed.length < 6) {
      setState(() {
        _resolution = null;
        _validationError = null;
      });
      if (notifyCallback) widget.onPinResolved?.call(null);
      return;
    }

    if (!widget.lookupService.isValidPinFormat(trimmed)) {
      setState(() {
        _resolution = null;
        _validationError = 'Enter a valid 6-digit Indian PIN code (starts 1-8)';
      });
      if (notifyCallback) widget.onPinResolved?.call(null);
      return;
    }

    final resolved = await widget.lookupService.lookupPinCode(trimmed);
    if (!mounted || currentGen != _lookupGeneration) return;

    setState(() {
      _resolution = resolved;
      _validationError = resolved == null
          ? 'PIN prefix is outside recognized Indian postal circles'
          : null;
    });
    if (notifyCallback) widget.onPinResolved?.call(resolved);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        CityFixTextField(
          controller: _controller,
          label: widget.label,
          hintText: widget.hintText,
          enabled: widget.enabled,
          errorText: _validationError,
          prefixIcon: CityFixIcons.pinCode,
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          onChanged: (value) {
            widget.onChanged?.call(value);
            unawaited(_handleInput(value));
          },
        ),
        if (_resolution != null) ...<Widget>[
          const SizedBox(height: CityFixSpacing.xs),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: CityFixSpacing.sm,
              vertical: CityFixSpacing.xxs + 2,
            ),
            decoration: BoxDecoration(
              color: CityFixColors.tint(CityFixColors.primaryAccent, 0.12),
              borderRadius: CityFixRadii.badgeRadius,
              border: Border.all(
                color: CityFixColors.borderTint(CityFixColors.primaryAccent),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  CityFixIcons.location,
                  size: 14,
                  color: CityFixColors.primaryAccent,
                ),
                const SizedBox(width: CityFixSpacing.xxs + 2),
                Flexible(
                  child: Text(
                    '${_resolution!.city}, ${_resolution!.state.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CityFixTypography.labelSmall.copyWith(
                      color: CityFixColors.primaryAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
