import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Bold label above a rounded text field (forms in the design).
/// Set [isPassword] for the eye toggle.
class LabeledTextField extends StatefulWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autofillHints,
    this.isPassword = false,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final Iterable<String>? autofillHints;
  final bool isPassword;
  final ValueChanged<String>? onSubmitted;

  @override
  State<LabeledTextField> createState() => _LabeledTextFieldState();
}

class _LabeledTextFieldState extends State<LabeledTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final multiline = widget.maxLines > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTextStyles.label),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          keyboardType: multiline ? TextInputType.multiline : widget.keyboardType,
          textInputAction: multiline ? TextInputAction.newline : widget.textInputAction,
          validator: widget.validator,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          autofillHints: widget.autofillHints,
          obscureText: widget.isPassword && _obscure,
          enableSuggestions: !widget.isPassword,
          autocorrect: !widget.isPassword,
          onFieldSubmitted: widget.onSubmitted,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: widget.hint,
            counterText: '',
            suffixIcon: widget.isPassword
                ? IconButton(
                    tooltip: _obscure ? l.showPassword : l.hidePassword,
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Bold label above a rounded dropdown.
class LabeledDropdown extends StatelessWidget {
  const LabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textPrimary),
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          borderRadius: BorderRadius.circular(12),
          dropdownColor: AppColors.surface,
          items: [
            for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}

/// Shared validators. Each one returns a validator function for a form field,
/// with the error message in the current language.
class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _phone = RegExp(r'^\+?[0-9 ()-]{6,20}$');

  static FormFieldValidator<String> required(String message) =>
      (v) => (v == null || v.trim().isEmpty) ? message : null;

  static FormFieldValidator<String> email(AppLocalizations l) => (v) {
        if (v == null || v.trim().isEmpty) return l.emailRequired;
        return _email.hasMatch(v.trim()) ? null : l.emailInvalid;
      };

  static FormFieldValidator<String> password(AppLocalizations l) => (v) {
        if (v == null || v.isEmpty) return l.passwordRequired;
        return v.length < 8 ? l.passwordTooShort : null;
      };

  static FormFieldValidator<String> phone(AppLocalizations l) => (v) {
        if (v == null || v.trim().isEmpty) return null; // optional
        return _phone.hasMatch(v.trim()) ? null : l.phoneInvalid;
      };
}
