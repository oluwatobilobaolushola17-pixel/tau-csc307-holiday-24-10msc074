import 'package:flutter/material.dart';
import '../models/note.dart';

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() =>
      _AddEditNoteScreenState();
}

class _AddEditNoteScreenState
    extends State<AddEditNoteScreen> {
  final titleController = TextEditingController();
  final bodyController = TextEditingController();

  bool isPinned = false;
  bool isCompleted = false;

  @override
  void initState() {
    super.initState();

    if (widget.note != null) {
      titleController.text = widget.note!.title;
      bodyController.text = widget.note!.body;
      isPinned = widget.note!.isPinned;
      isCompleted = widget.note!.isCompleted;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  void saveNote() {
    final title = titleController.text.trim();
    final body = bodyController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a title'),
        ),
      );
      return;
    }

    final now = DateTime.now();

    final note = Note(
      id: widget.note?.id ??
          now.microsecondsSinceEpoch.toString(),
      title: title,
      body: body,
      createdAt: widget.note?.createdAt ?? now,
      updatedAt: now,
      isPinned: isPinned,
      isCompleted: isCompleted,
    );

    Navigator.pop(context, note);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.note != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit Note' : 'Create Note'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: saveNote,
            icon: const Icon(Icons.save),
            tooltip: 'Save note',
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Note title',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: TextField(
                controller: bodyController,
                expands: true,
                maxLines: null,
                minLines: null,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  labelText: 'Write your note here...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            SwitchListTile(
              title: const Text('Pin this note'),
              value: isPinned,
              onChanged: (value) {
                setState(() {
                  isPinned = value;
                });
              },
            ),

            SwitchListTile(
              title: const Text('Mark as completed'),
              value: isCompleted,
              onChanged: (value) {
                setState(() {
                  isCompleted = value;
                });
              },
            ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: saveNote,
                icon: const Icon(Icons.save),
                label: const Text('Save Note'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
