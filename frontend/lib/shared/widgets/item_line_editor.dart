import 'package:flutter/material.dart';

import 'party_picker_field.dart';

class ItemLineDraft {
  ItemLineDraft({this.item, double quantityKg = 0, double rate = 0})
    : quantityController = TextEditingController(text: quantityKg == 0 ? '' : quantityKg.toString()),
      rateController = TextEditingController(text: rate == 0 ? '' : rate.toString());

  PickerOption? item;
  final TextEditingController quantityController;
  final TextEditingController rateController;

  double get quantity => double.tryParse(quantityController.text.trim()) ?? 0;
  double get rate => double.tryParse(rateController.text.trim()) ?? 0;
  double get amount => quantity * rate;

  void dispose() {
    quantityController.dispose();
    rateController.dispose();
  }
}

/// Editable item/quantity/rate line grid used by the Sales and Purchase
/// entry forms, matching the legacy voucher's item + weight + rate layout.
class ItemLineEditor extends StatefulWidget {
  const ItemLineEditor({super.key, required this.itemOptions, required this.onChanged});

  final List<PickerOption> itemOptions;
  final ValueChanged<List<ItemLineDraft>> onChanged;

  @override
  State<ItemLineEditor> createState() => ItemLineEditorState();
}

class ItemLineEditorState extends State<ItemLineEditor> {
  final List<ItemLineDraft> _lines = [ItemLineDraft()];

  List<ItemLineDraft> get lines => _lines;

  @override
  void dispose() {
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  void _notify() => widget.onChanged(_lines);

  void _addLine() {
    setState(() => _lines.add(ItemLineDraft()));
    _notify();
  }

  void _removeLine(int index) {
    setState(() {
      _lines[index].dispose();
      _lines.removeAt(index);
    });
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    final total = _lines.fold<double>(0, (sum, line) => sum + line.amount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Items', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        for (var i = 0; i < _lines.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 4,
                  child: PartyPickerField(
                    label: 'Steel item',
                    options: widget.itemOptions,
                    initialOption: _lines[i].item,
                    onSelected: (option) {
                      _lines[i].item = option;
                      _notify();
                    },
                    validator: (value) => value == null ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _lines[i].quantityController,
                    decoration: const InputDecoration(labelText: 'Weight (kg)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.right,
                    onChanged: (_) => setState(_notify),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _lines[i].rateController,
                    decoration: const InputDecoration(labelText: 'Rate'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.right,
                    onChanged: (_) => setState(_notify),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      _lines[i].amount.toStringAsFixed(2),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove line',
                  onPressed: _lines.length > 1 ? () => _removeLine(i) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
          ),
        Row(
          children: [
            TextButton.icon(
              onPressed: _addLine,
              icon: const Icon(Icons.add),
              label: const Text('Add line'),
            ),
            const Spacer(),
            Text(
              'Total: ${total.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
      ],
    );
  }
}
