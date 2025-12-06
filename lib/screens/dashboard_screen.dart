import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/health_provider.dart';
import '../providers/auth_provider.dart';
import 'records_list_screen.dart';
import 'add_edit_record_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  bool _loading = true;
  String _username = "";

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final hp = Provider.of<HealthProvider>(context, listen: false);

    await hp.loadAll();
    _username = await auth.getUsername();

    if (!mounted) return;
    setState(() => _loading = false);

    _checkHydration(hp.todayWater());
  }

  /// Water reminder
  void _checkHydration(int waterIntake) {
    if (waterIntake < 2000) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Hydration Reminder 💧"),
            content: Text(
              "You have consumed only $waterIntake ml today.\n"
              "Try to drink at least 3 liters of water.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text("Got it!"),
              ),
            ],
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hp = Provider.of<HealthProvider>(context);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final today = DateFormat.yMMMMd().format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('HealthMate — Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RecordsListScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              auth.logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddEditRecordScreen()),
          );
        },
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await hp.loadAll();
                _username = await auth.getUsername();
                setState(() {});
                _checkHydration(hp.todayWater());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${_username.isEmpty ? "User" : _username} 👋',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(today,
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _coloredStat('Water', '${hp.todayWater()} ml',
                            Colors.blue, Icons.local_drink),
                        _coloredStat('Steps', '${hp.todaySteps()}',
                            Colors.green, Icons.directions_walk),
                        _coloredStat(
                            'Calories',
                            '${hp.todayCalories()}',
                            Colors.orange,
                            Icons.local_fire_department),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 6,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Recent Entries',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 12),

                            ...hp.records.take(3).map(
                                  (r) => ListTile(
                                    leading: const Icon(Icons.event_note,
                                        color: Colors.deepPurple),
                                    title: Text(DateFormat.yMMMd()
                                        .format(DateTime.parse(r.date))),
                                    subtitle: Text(
                                      '${r.steps} steps • '
                                      '${r.calories} kcal • '
                                      '${r.water} ml',
                                    ),
                                  ),
                                ),

                            if (hp.records.isEmpty)
                              const Text(
                                'No records yet. Tap + to add.',
                                style: TextStyle(color: Colors.grey),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Features',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: [
                        _featureCard(
                          'View Records',
                          'Search, edit & delete',
                          Icons.list_alt,
                          Colors.purple,
                          () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const RecordsListScreen()),
                            );
                          },
                        ),
                        _featureCard(
                          'Add Record',
                          'Steps, Calories & Water',
                          Icons.add_circle,
                          Colors.teal,
                          () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const AddEditRecordScreen()),
                            );
                          },
                        ),
                        _featureCard(
                          'Tips & Info',
                          'Health tips',
                          Icons.info,
                          Colors.indigo,
                          () {},
                        ),
                        _featureCard(
                          'Profile',
                          'Manage account',
                          Icons.person,
                          Colors.deepOrange,
                          () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
  Widget _coloredStat(
      String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            color.withAlpha((0.7 * 255).round()),
            color,
          ]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha((0.4 * 255).round()),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style:
                  const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureCard(String title, String subtitle, IconData icon,
      Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient:
              LinearGradient(colors: [color.withAlpha((0.7 * 255).round()), color]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha((0.4 * 255).round()),
              blurRadius: 6,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style:
                  const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
