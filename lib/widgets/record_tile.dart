import 'package:flutter/material.dart';
import '../models/health_record.dart';
import 'package:intl/intl.dart';

class RecordTile extends StatelessWidget {
  final HealthRecord record;
  final VoidCallback? onTap;
  const RecordTile({Key? key, required this.record, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(DateFormat.yMMMd().format(DateTime.parse(record.date))),
      subtitle: Text('${record.steps} steps • ${record.calories} kcal • ${record.water} ml'),
      onTap: onTap,
    );
  }
}
