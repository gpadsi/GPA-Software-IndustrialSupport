import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design_system/colors.dart';
import '../design_system/typography.dart';
import 'app_field.dart';
import 'app_icon.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.helper,
    this.controller,
    this.onChanged,
    this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.autofillHints,
    this.textInputAction,
    this.onFieldSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.inputFormatters,
    this.autofocus = false,
    this.isRequired = false,
    this.isCode = false,
    this.large = false,
  });

  final String label;
  final String? hint;

  /// Ayuda breve bajo el campo (qué escribir o qué pasa si se deja vacío).
  final String? helper;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final FormFieldValidator<String>? validator;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;

  /// Se ve y se puede seleccionar el texto, pero no se edita (a diferencia de
  /// `enabled: false`, que lo atenúa como si no estuviera disponible).
  final bool readOnly;

  /// Varias líneas: `maxLines: null, minLines: 3` crece con el contenido.
  final int? maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final bool isRequired, isCode;

  /// Campo de 44 px con letra de 15, como en el inicio de sesión.
  final bool large;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final _focus = FocusNode();
  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppFieldFrame(
    label: widget.label,
    isRequired: widget.isRequired,
    enabled: widget.enabled,
    helper: widget.helper,
    child: TextFormField(
      focusNode: _focus,
      autofocus: widget.autofocus,
      controller: widget.controller,
      onChanged: widget.onChanged,
      obscureText: widget.obscureText,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      keyboardType:
          widget.keyboardType ??
          (widget.maxLines == 1 ? null : TextInputType.multiline),
      inputFormatters: widget.inputFormatters,
      enableSuggestions: !widget.obscureText,
      autocorrect: false,
      validator: widget.validator,
      errorBuilder: (_, message) => AppFieldError(message),
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      style:
          (widget.isCode
                  ? AppTypography.code(context)
                  : Theme.of(context).textTheme.bodyMedium)
              ?.copyWith(
                fontSize: widget.large ? 15 : 14,
                height: widget.large ? 20 / 15 : 20 / 14,
                color: context.colors.text,
              ),
      decoration: InputDecoration(
        isDense: true,
        hintText: widget.hint,
        // El ejemplo de un código se ve en la misma letra que el código.
        hintStyle: widget.isCode
            ? AppTypography.code(context).copyWith(
                fontSize: 14,
                height: 20 / 14,
                color: context.colors.textMuted,
              )
            : null,
        prefixIcon: widget.prefixIcon == null
            ? null
            : AppIcon(
                widget.prefixIcon,
                size: 18,
                color: context.colors.action,
              ),
        suffixIcon: widget.suffixIcon == null
            ? null
            : IconButtonTheme(
                data: IconButtonThemeData(
                  style: IconButtonTheme.of(context).style?.copyWith(
                    minimumSize: const WidgetStatePropertyAll(Size.square(44)),
                    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                child: IconTheme(
                  data: IconThemeData(size: 18, color: context.colors.action),
                  child: widget.suffixIcon!,
                ),
              ),
        fillColor: widget.enabled
            ? context.colors.surface
            : context.colors.background,
        prefixIconConstraints: const BoxConstraints(
          minWidth: 44,
          minHeight: 44,
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 44,
          minHeight: 44,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
    ),
  );
}
