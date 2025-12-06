import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/health_record.dart';
import '../providers/health_provider.dart';

class AddEditRecordScreen extends StatefulWidget {
  final HealthRecord? record;
  const AddEditRecordScreen({super.key, this.record});

  @override
  AddEditRecordScreenState createState() => AddEditRecordScreenState();
}

class AddEditRecordScreenState extends State<AddEditRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _dateController;
  int steps = 0;
  int calories = 0;
  int water = 0;

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    final initialDate = r?.date ?? DateTime.now().toIso8601String().substring(0, 10);
    steps = r?.steps ?? 0;
    calories = r?.calories ?? 0;
    water = r?.water ?? 0;
    _dateController = TextEditingController(text: DateFormat.yMMMMd().format(DateTime.parse(initialDate)));
  }

  Future<void> _pickDate() async {
    final parsed = DateFormat.yMMMMd().parseLoose(_dateController.text);
    final picked = await showDatePicker(
      context: context,
      initialDate: parsed,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _dateController.text = DateFormat.yMMMMd().format(picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    final isoDate = DateFormat('yyyy-MM-dd').format(DateFormat.yMMMMd().parseLoose(_dateController.text));
    final provider = Provider.of<HealthProvider>(context, listen: false);
    if (widget.record == null) {
      await provider.insert(HealthRecord(date: isoDate, steps: steps, calories: calories, water: water));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Record added')));
    } else {
      final updated = HealthRecord(id: widget.record!.id, date: isoDate, steps: steps, calories: calories, water: water);
      await provider.update(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Record updated')));
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.record != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Record' : 'Add Record')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(children: [
            TextFormField(
              controller: _dateController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Date'),
              onTap: _pickDate,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: steps.toString(),
              decoration: const InputDecoration(labelText: 'Steps'),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || int.tryParse(v) == null ? 'Enter steps' : null,
              onSaved: (v) => steps = int.parse(v ?? '0'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: calories.toString(),
              decoration: const InputDecoration(labelText: 'Calories (kcal)'),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || int.tryParse(v) == null ? 'Enter calories' : null,
              onSaved: (v) => calories = int.parse(v ?? '0'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: water.toString(),
              decoration: const InputDecoration(labelText: 'Water (ml)'),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || int.tryParse(v) == null ? 'Enter water in ml' : null,
              onSaved: (v) => water = int.parse(v ?? '0'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: Text(isEdit ? 'Update' : 'Add')),
          ]),
        ),
      ),
    );
  }
}
