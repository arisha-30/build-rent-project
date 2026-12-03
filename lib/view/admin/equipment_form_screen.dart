import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../constants/images.dart';
import '../../controllers/equipment_form_controller.dart';
import '../../model/equipment_model.dart';

class EquipmentFormScreen extends StatefulWidget {
  const EquipmentFormScreen({super.key, this.item});
  final Equipment? item;
  @override
  State<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends State<EquipmentFormScreen> {
  late final EquipmentFormController c;
  @override
  void initState() {
    super.initState();
    c = EquipmentFormController(widget.item);
  }

  @override
  void dispose() {
    c.onClose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.item == null ? 'Add Equipment' : 'Edit Equipment'),
    ),
    body: Form(
      key: c.formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _field('Equipment name', c.name),
          const SizedBox(height: 16),
          const Text('Category'),
          const SizedBox(height: 8),
          Obx(
            () => Wrap(
              spacing: 8,
              children: [
                for (final value in EquipmentFormController.categories)
                  ChoiceChip(
                    label: Text(value),
                    selected: c.category.value == value,
                    onSelected: (_) => c.category.value = value,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _field('Description', c.description, lines: 3),
          const SizedBox(height: 16),
          TextFormField(
            controller: c.price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Price per day (Rs.)',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
            validator: (v) {
              final n = int.tryParse(v?.trim() ?? '');
              return n == null || n <= 0 || n > 100000000
                  ? 'Enter a price between 1 and 100,000,000'
                  : null;
            },
          ),
          const SizedBox(height: 16),
          _field('Location', c.location),
          const SizedBox(height: 16),
          const Text('Condition'),
          Obx(
            () => Wrap(
              spacing: 8,
              children: [
                for (final value in ['Excellent', 'Good', 'Fair'])
                  ChoiceChip(
                    label: Text(value),
                    selected: c.condition.value == value,
                    onSelected: (_) => c.condition.value = value,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Equipment photo',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Obx(
            () => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final image in Images.equipment.entries)
                  Semantics(
                    label: 'Select ${image.key} photo',
                    selected: c.photo.value == image.key,
                    child: InkWell(
                      onTap: () => c.photo.value = image.key,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: c.photo.value == image.key
                                ? AppColors.orange
                                : Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                            width: 3,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            image.value,
                            width: 84,
                            height: 72,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Obx(
            () => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Available for booking'),
              subtitle: const Text(
                'Customers can request available equipment.',
              ),
              activeThumbColor: AppColors.orange,
              value: c.available.value,
              onChanged: (v) => c.available.value = v,
            ),
          ),
          const SizedBox(height: 20),
          Obx(
            () => ElevatedButton(
              onPressed: c.saving.value ? null : c.save,
              child: Text(c.saving.value ? 'Saving…' : 'Save Equipment'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );
  Widget _field(
    String label,
    TextEditingController controller, {
    int lines = 1,
  }) => TextFormField(
    controller: controller,
    maxLines: lines,
    maxLength: lines == 1 ? 100 : 1000,
    decoration: InputDecoration(labelText: label, counterText: ''),
    validator: (v) =>
        v == null || v.trim().isEmpty ? '$label is required' : null,
  );
}
