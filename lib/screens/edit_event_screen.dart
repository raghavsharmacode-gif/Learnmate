import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/event_item.dart';
import '../services/db_service.dart';

class EditEventScreen extends StatefulWidget {
  final DateTime date;
  final EventItem? existing;

  const EditEventScreen({super.key, required this.date, this.existing});

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _note = TextEditingController();
  late String _dateKey;

  @override
  void initState() {
    super.initState();
    _dateKey = DateFormat('yyyy-MM-dd').format(widget.date);
    if (widget.existing != null) {
      _title.text = widget.existing!.title;
      _note.text = widget.existing!.note;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now().millisecondsSinceEpoch;

    if (widget.existing == null) {
      final item = EventItem(
        dateKey: _dateKey,
        title: _title.text.trim(),
        note: _note.text.trim(),
        createdAt: now,
        updatedAt: now,
      );
      await DbService.I.insert(item);
    } else {
      final item = EventItem(
        id: widget.existing!.id,
        dateKey: _dateKey,
        title: _title.text.trim(),
        note: _note.text.trim(),
        createdAt: widget.existing!.createdAt,
        updatedAt: now,
      );
      await DbService.I.update(item);
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final humanDate = DateFormat('EEE, d MMM y').format(widget.date);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Note' : 'Edit Note'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(humanDate, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _note,
                decoration: const InputDecoration(
                  labelText: 'Note',
                  border: OutlineInputBorder(),
                ),
                maxLines: 6,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
