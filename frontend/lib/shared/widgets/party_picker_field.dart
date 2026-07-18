import 'package:flutter/material.dart';

/// A selectable party/item option: an id to submit plus a label to display.
class PickerOption {
  const PickerOption({required this.id, required this.label});

  final String id;
  final String label;

  @override
  bool operator ==(Object other) => other is PickerOption && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => label;
}

/// Type-ahead field over a pre-loaded option list. Used for customer/
/// supplier/account-ledger/steel-item selection in transaction entry forms.
/// Mirrors Flutter's standard `Autocomplete` widget, matching the app's
/// existing dialog/form styling (see `_CustomerFormDialog`).
class PartyPickerField extends StatelessWidget {
  const PartyPickerField({
    super.key,
    required this.label,
    required this.options,
    required this.onSelected,
    this.initialOption,
    this.validator,
  });

  final String label;
  final List<PickerOption> options;
  final ValueChanged<PickerOption?> onSelected;
  final PickerOption? initialOption;
  final String? Function(PickerOption?)? validator;

  @override
  Widget build(BuildContext context) {
    return FormField<PickerOption>(
      initialValue: initialOption,
      validator: validator,
      builder: (state) {
        return Autocomplete<PickerOption>(
          displayStringForOption: (option) => option.label,
          initialValue: TextEditingValue(text: initialOption?.label ?? ''),
          optionsBuilder: (textEditingValue) {
            if (textEditingValue.text.trim().isEmpty) {
              return options;
            }
            final query = textEditingValue.text.trim().toLowerCase();
            return options.where((option) => option.label.toLowerCase().contains(query));
          },
          onSelected: (option) {
            state.didChange(option);
            onSelected(option);
          },
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: InputDecoration(
                labelText: label,
                errorText: state.errorText,
                suffixIcon: const Icon(Icons.search),
              ),
              onChanged: (_) {
                if (state.value != null) {
                  state.didChange(null);
                  onSelected(null);
                }
              },
            );
          },
        );
      },
    );
  }
}
