import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/health_provider.dart';
import '../models/health_record.dart';
import 'add_edit_record_screen.dart';

class RecordsListScreen extends StatefulWidget {
const RecordsListScreen({super.key});

@override
RecordsListScreenState createState() => RecordsListScreenState();
}

class RecordsListScreenState extends State<RecordsListScreen> {
final _searchController = TextEditingController();
List<HealthRecord> filtered = [];
bool _loading = true;

@override
void initState() {
super.initState();
_load();
}

Future<void> _load() async {
await Provider.of<HealthProvider>(context, listen: false).loadAll();
_apply();
if (!mounted) return;
setState(() => _loading = false);
}

void _apply() {
final all = Provider.of<HealthProvider>(context, listen: false).records;
final q = _searchController.text.trim();

if (q.isEmpty) {  
  filtered = all;  
} else {  
  try {  
    final parsed = DateFormat.yMMMMd().parseLoose(q);  
    final iso = DateFormat('yyyy-MM-dd').format(parsed);  
    filtered = all.where((r) => r.date == iso).toList();  
  } catch (e) {  
    filtered = all.where((r) => r.date.contains(q)).toList();  
  }  
}  

if (mounted) setState(() {});  

}

@override
Widget build(BuildContext context) {
final hp = Provider.of<HealthProvider>(context);

return Scaffold(  
  appBar: AppBar(title: const Text('Records')),  
  body: _loading  
      ? const Center(child: CircularProgressIndicator())  
      : Column(  
          children: [  
            Padding(  
              padding: const EdgeInsets.all(12),  
              child: Row(  
                children: [  
                  Expanded(  
                    child: TextField(  
                      controller: _searchController,  
                      decoration: const InputDecoration(  
                        labelText: 'Search by date (e.g., 2025-11-29 or November 29, 2025)',  
                      ),  
                      onSubmitted: (_) => _apply(),  
                    ),  
                  ),  
                  const SizedBox(width: 8),  
                  IconButton(icon: const Icon(Icons.search), onPressed: _apply),  
                  const SizedBox(width: 8),  
                  IconButton(icon: const Icon(Icons.clear), onPressed: () {  
                    _searchController.clear();  
                    _apply();  
                  }),  
                ],  
              ),  
            ),  
            Expanded(  
              child: RefreshIndicator(  
                onRefresh: () async {  
                  await hp.loadAll();  
                  _apply();  
                },  
                child: ListView.builder(  
                  itemCount: filtered.length,  
                  itemBuilder: (ctx, i) {  
                    final r = filtered[i];  

                    return Dismissible(  
                      key: UniqueKey(), 
                      background: Container(  
                        color: Colors.red,  
                        alignment: Alignment.centerLeft,  
                        padding: const EdgeInsets.only(left: 16),  
                        child: const Icon(Icons.delete, color: Colors.white),  
                      ),  
                      secondaryBackground: Container(  
                        color: Colors.red,  
                        alignment: Alignment.centerRight,  
                        padding: const EdgeInsets.only(right: 16),  
                        child: const Icon(Icons.delete, color: Colors.white),  
                      ),  
                      onDismissed: (_) async {  
                        setState(() {  
                          filtered.removeAt(i);  
                        });  

                        if (r.id != null) await hp.delete(r.id!);  

                        if (!mounted) return;  
                        ScaffoldMessenger.of(context).showSnackBar(  
                          const SnackBar(content: Text('Record deleted')),  
                        );  
                      },  
                      child: ListTile(  
                        title: Text(DateFormat.yMMMd().format(DateTime.parse(r.date))),  
                        subtitle: Text('${r.steps} steps • ${r.calories} kcal • ${r.water} ml'),  
                        onTap: () => Navigator.of(context).push(  
                          MaterialPageRoute(builder: (_) => AddEditRecordScreen(record: r)),  
                        ),  
                      ),  
                    );  
                  },  
                ),  
              ),  
            ),  
          ],  
        ),  
);  

}
}
