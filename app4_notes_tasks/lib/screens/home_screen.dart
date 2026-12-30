import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/note_storage.dart';
import 'add_edit_note_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NoteStorage storage = NoteStorage();

  List<Note> notes = [];
  String searchText = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> loadNotes() async {
    final savedNotes = await storage.loadNotes();

    if (!mounted) return;

    setState(() {
      notes = savedNotes;
      isLoading = false;
    });
  }

  Future<void> saveNotes() async {
    await storage.saveNotes(notes);
  }

  Future<void> openNote({Note? note}) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditNoteScreen(note: note),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      final index = notes.indexWhere(
            (item) => item.id == result.id,
      );

      if (index == -1) {
        notes.add(result);
      } else {
        notes[index] = result;
      }
    });

    await saveNotes();
  }

  Future<void> deleteNote(Note note) async {
    final index = notes.indexOf(note);

    setState(() {
      notes.remove(note);
    });

    await saveNotes();

    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${note.title} deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            setState(() {
              notes.insert(
                index.clamp(0, notes.length),
                note,
              );
            });

            await saveNotes();
          },
        ),
      ),
    );
  }

  Future<void> togglePin(Note note) async {
    setState(() {
      note.isPinned = !note.isPinned;
    });

    await saveNotes();
  }

  Future<void> toggleCompleted(Note note) async {
    setState(() {
      note.isCompleted = !note.isCompleted;
      note.updatedAt = DateTime.now();
    });

    await saveNotes();
  }

  List<Note> get filteredNotes {
    final result = notes.where((note) {
      final titleMatch = note.title
          .toLowerCase()
          .contains(searchText.toLowerCase());

      final bodyMatch = note.body
          .toLowerCase()
          .contains(searchText.toLowerCase());

      return titleMatch || bodyMatch;
    }).toList();

    result.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }

      return b.updatedAt.compareTo(a.updatedAt);
    });

    return result;
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  Widget buildNoteCard(Note note) {
    return Dismissible(
      key: ValueKey(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      onDismissed: (_) => deleteNote(note),

      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: ListTile(
          onTap: () => openNote(note: note),

          title: Text(
            note.title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              decoration: note.isCompleted
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),

          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5),

              Text(
                note.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              Text(
                'Updated: ${formatDate(note.updatedAt)}',
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),

          leading: Checkbox(
            value: note.isCompleted,
            onChanged: (_) => toggleCompleted(note),
          ),

          trailing: IconButton(
            tooltip: note.isPinned ? 'Unpin note' : 'Pin note',
            icon: Icon(
              note.isPinned
                  ? Icons.push_pin
                  : Icons.push_pin_outlined,
              color: note.isPinned ? Colors.teal : null,
            ),
            onPressed: () => togglePin(note),
          ),

          isThreeLine: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedNotes = filteredNotes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes & Tasks'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search notes or tasks...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchText.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      searchText = '';
                    });
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),

          Expanded(
            child: displayedNotes.isEmpty
                ? Center(
              child: Text(
                searchText.isEmpty
                    ? 'No notes yet. Add your first note!'
                    : 'No matching notes found.',
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              itemCount: displayedNotes.length,
              itemBuilder: (context, index) {
                return buildNoteCard(
                  displayedNotes[index],
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openNote(),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Note'),
      ),
    );
  }
}


