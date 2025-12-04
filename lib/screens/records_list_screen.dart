import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/health_provider.dart';
import '../providers/theme_provider.dart';
import '../models/health_record.dart';
import 'add_edit_record_screen.dart';

class RecordsListScreen extends StatefulWidget {
  const RecordsListScreen({super.key});
  @override
  State<RecordsListScreen> createState() => _RecordsListScreenState();
}

class _RecordsListScreenState extends State<RecordsListScreen> {
  DateTime? _filterDate;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final list = provider.records;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Records'),
        actions: [
          IconButton(
            icon: Icon(
                themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: _filterDate == null
                          ? 'Search by date'
                          : DateFormat.yMMMd().format(_filterDate!),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _filterDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() => _filterDate = picked);
                          }
                        },
                      ),
                    ),
                  ),
                ),

                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: ()

                  async {
                    if (_filterDate == null) {
                      await provider.loadRecords();
                    } else {
                      final iso =
                          _filterDate!.toIso8601String().substring(0, 10);
                      final res = await provider.searchByDate(iso);
                      // replace displayed list temporarily
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => _ResultsSheet(results: res),
                      );
                    }
                  },
                ),

                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _filterDate = null),
                ),


              ]),
            ),
            Expanded(
              child: provider.loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final r = list[i];
                        return ListTile(
                          title: Text(DateFormat.yMMMd()
                              .format(DateTime.parse(r.date))),
                          subtitle: Text(
                              'Steps: ${r.steps}  •  Calories: ${r.calories}  •  Water: ${r.water} ml'),
                          trailing:
                              Row(mainAxisSize: MainAxisSize.min, children: [

                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => Navigator.push(
                                context,


                                MaterialPageRoute(
                                    builder: (_) =>


                                        AddEditRecordScreen(record: r)),
                              ),
                            ),

                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => showDialog(
                                context: context,


                                builder: (_) => AlertDialog(
                                  title: const Text('Delete'),
                                  content: const Text('Delete this record?'),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('No')),
                                    TextButton(
                                      onPressed: () async {
                                        await provider.deleteRecord(r.id!);
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Yes'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultsSheet extends StatelessWidget {
  final List<HealthRecord> results;
  const _ResultsSheet({required this.results});
  @override
  Widget build(BuildContext context) {
    if (results.isEmpty)
      return const Padding(
          padding: EdgeInsets.all(16), child: Text('No records found.'));
    return ListView(
      children: results
          .map((r) => ListTile(
                title: Text(DateFormat.yMMMd().format(DateTime.parse(r.date))),
                subtitle: Text(
                    'Steps: ${r.steps}  •  Calories: ${r.calories}  •  Water: ${r.water} ml'),
              ))
          .toList(),
    );
  }
}
