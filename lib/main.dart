import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'state/sensor_cubit.dart';
import 'theme/app_theme.dart';
import 'db/database_helper.dart';
import 'models/sensor_reading.dart';

void main() => runApp(
  MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => SensorCubit()),
      BlocProvider(create: (_) => ThemeCubit()),
    ],
    child: const SiagaApp(),
  ),
);

class SiagaApp extends StatelessWidget {
  const SiagaApp({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<ThemeCubit, ThemeMode>(
    builder: (context, mode) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Siaga Bencana',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      home: const DashboardPage(),
    ),
  );
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Future<void> saveReadings() async {
    final now = DateTime.now();
    await DatabaseHelper.instance.create(
      SensorReading(
        jenisSensor: 'ketinggian_air',
        nilai: 126.5,
        lokasiPos: 'Pos Sungai Citarum',
        waktu: now.toIso8601String(),
      ),
    );
    await DatabaseHelper.instance.create(
      SensorReading(
        jenisSensor: 'curah_hujan',
        nilai: 38.2,
        lokasiPos: 'Pos Dayeuhkolot',
        waktu: now.add(const Duration(milliseconds: 1)).toIso8601String(),
      ),
    );
    if (!mounted) return;
    context.read<SensorCubit>().recordLatest();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pembacaan berhasil disimpan.')),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Siaga Bencana'),
      actions: [
        IconButton(
          tooltip: 'Ganti tema',
          onPressed: () => context.read<ThemeCubit>().toggle(),
          icon: const Icon(Icons.dark_mode_outlined),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Pemantauan Sensor',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        const Text('Kondisi pos pemantauan'),
        const SizedBox(height: 14),
        BlocBuilder<SensorCubit, Map<String, double>>(
          builder: (context, values) => Column(
            children: [
              SensorCard(
                title: 'Ketinggian air',
                location: 'Pos Sungai Citarum',
                value: '${values['ketinggian_air']!.toStringAsFixed(1)} cm',
                icon: Icons.water,
              ),
              SensorCard(
                title: 'Pergeseran tanah',
                location: 'Pos Lembang',
                value: '${values['pergeseran_tanah']!.toStringAsFixed(1)} mm',
                icon: Icons.terrain,
              ),
              SensorCard(
                title: 'Curah hujan',
                location: 'Pos Dayeuhkolot',
                value: '${values['curah_hujan']!.toStringAsFixed(1)} mm',
                icon: Icons.cloud,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: saveReadings,
          icon: const Icon(Icons.save_outlined),
          label: const Text('Simpan pembacaan terbaru'),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const HistoryPage()),
      ),
      icon: const Icon(Icons.history),
      label: const Text('Riwayat Sensor'),
    ),
  );
}

class SensorCard extends StatelessWidget {
  const SensorCard({
    super.key,
    required this.title,
    required this.location,
    required this.value,
    required this.icon,
  });
  final String title, location, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: CircleAvatar(child: Icon(icon)),
      title: Text(title),
      subtitle: Text(location),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
  );
}

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<SensorReading>> rows;
  @override
  void initState() {
    super.initState();
    rows = DatabaseHelper.instance.readAll();
  }

  void reload() => setState(() => rows = DatabaseHelper.instance.readAll());
  String alert(List<SensorReading> data) {
    final latest = <String, double>{};
    for (final row in data) {
      latest.putIfAbsent(row.jenisSensor, () => row.nilai);
    }
    if (latest.values.any((v) => v >= 150)) return 'Siaga';
    if (latest.values.any((v) => v >= 100)) return 'Waspada';
    return 'Aman';
  }

  Future<void> edit(SensorReading row) async {
    final input = TextEditingController(text: '${row.nilai}');
    final value = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Koreksi nilai sensor'),
        content: TextField(
          controller: input,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Nilai'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              double.tryParse(input.text.replaceAll(',', '.')),
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (value != null && row.id != null) {
      await DatabaseHelper.instance.updateValue(row.id!, value);
      reload();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Riwayat Sensor')),
    body: FutureBuilder<List<SensorReading>>(
      future: rows,
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!;
        return Column(
          children: [
            ListTile(
              title: const Text('Status berdasarkan data terbaru'),
              trailing: Chip(label: Text(alert(data))),
            ),
            Expanded(
              child: data.isEmpty
                  ? const Center(
                      child: Text('Belum ada data. Simpan dari dashboard.'),
                    )
                  : ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final row = data[index];
                        return Dismissible(
                          key: ValueKey(row.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red.shade100,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete_outline),
                          ),
                          onDismissed: (_) async {
                            await DatabaseHelper.instance.delete(row.id!);
                            reload();
                          },
                          child: Card(
                            child: ListTile(
                              onTap: () => edit(row),
                              leading: const Icon(Icons.sensors),
                              title: Text(row.jenisSensor.replaceAll('_', ' ')),
                              subtitle: Text(
                                '${row.lokasiPos} • ${row.waktu.replaceFirst('T', ' ').substring(0, 19)}',
                              ),
                              trailing: Text('${row.nilai}'),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    ),
  );
}
