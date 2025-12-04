import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import 'package:intl/intl.dart';
import '../models/health_record.dart';
import '../providers/health_provider.dart';
import '../providers/theme_provider.dart';


class AddEditRecordScreen extends StatefulWidget {

  final HealthRecord? record;
  const AddEditRecordScreen({this.record, super.key});
  @override
  State<AddEditRecordScreen> createState() => _AddEditRecordScreenState();

}

class _AddEditRecordScreenState extends State<AddEditRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _date;
  final _stepsCtrl = TextEditingController();
  final _calCtrl = TextEditingController();
  final _waterCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    _date = r != null ? DateTime.parse(r.date) : DateTime.now();
    _stepsCtrl.text = r?.steps.toString() ?? '';
    _calCtrl.text = r?.calories.toString() ?? '';
    _waterCtrl.text = r?.water.toString() ?? '';
  }

  @override
  void dispose() {
    _stepsCtrl.dispose();
    _calCtrl.dispose();
    _waterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<HealthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final isEdit = widget.record != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Record' : 'Add Record'),
        actions: [

          IconButton(
            icon: Icon(
                themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
          ),

        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(children: [
            ListTile(
              title: Text(DateFormat.yMMMd().format(_date)),


              trailing: IconButton(
                icon: const Icon(Icons.calendar_today),


                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
            ),
            TextFormField(
              controller: _stepsCtrl,
              decoration: const InputDecoration(labelText: 'Steps walked'),
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || v.isEmpty) ? 'Enter steps' : null,
            ),
            TextFormField(
              controller: _calCtrl,
              decoration: const InputDecoration(labelText: 'Calories burned'),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Enter calories' : null,
            ),
            TextFormField(
              controller: _waterCtrl,
              decoration: const InputDecoration(labelText: 'Water intake (ml)'),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Enter water intake' : null,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: Text(isEdit ? 'Update' : 'Add'),
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final record = HealthRecord(
                  id: widget.record?.id,
                  date: _date.toIso8601String().substring(0, 10),
                  steps: int.parse(_stepsCtrl.text),
                  calories: int.parse(_calCtrl.text),
                  water: int.parse(_waterCtrl.text),
                );
                if (isEdit) {
                  await provider.updateRecord(record);
                } else {
                  await provider.addRecord(record);
                }
                if (mounted) Navigator.pop(context);
              },
            ),
          ]),
        ),
      ),
    );
  }
}
