import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/health_provider.dart';
import '../providers/theme_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final today = DateFormat.yMMMd().format(DateTime.now());
    final water = provider.totalWaterToday();
    return Scaffold(
      appBar: AppBar(
        title: const Text('HealthMate'),
        actions: [
          IconButton(
            icon: Icon(
                themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Dashboard Summary', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(today, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: const Icon(Icons.local_drink, color: Colors.blue),
                title: const Text('Water intake (today)'),
                trailing: Text('$water ml'),
              ),
            ),
            const SizedBox(height: 15),
            Card(
              child: ListTile(
                leading: const Icon(Icons.directions_walk, color: Colors.green),
                title: const Text('Steps (latest)'),
                trailing: Text(provider.records.isNotEmpty
                    ? provider.records.first.steps.toString()
                    : '0'),
              ),

            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading:
                    const Icon(Icons.local_fire_department, color: Colors.red),
                title: const Text('Calories (latest)'),
                trailing: Text(provider.records.isNotEmpty
                    ? provider.records.first.calories.toString()
                    : '0'),
              ),
            ),


          ]),
        ),
      ),
    );
  }
}
