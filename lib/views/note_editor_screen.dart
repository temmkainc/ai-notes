import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../data/note_storage.dart';
import '../services/open_router_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;
  const NoteEditorScreen({super.key, this.note});
  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _noteTextController;
  late final TextEditingController _titleTextController;
  final openRouterService = OpenRouterService(
    apiKey: dotenv.env['OPENROUTER_API_KEY']!,
  );
  String? _noteSummary;
  @override
  void initState() {
    super.initState();
    _noteTextController = TextEditingController(
      text: widget.note?.original ?? '',
    );
    _titleTextController = TextEditingController(
      text: widget.note?.title ?? '',
    );
  }

  void _saveNote() async {
    if (_noteTextController.text.isEmpty) return;
    final note = widget.note != null
        ? widget.note!.copyWith(
            title: _titleTextController.text.isEmpty
                ? 'Text Note ${DateTime.now().toLocal()}'
                : _titleTextController.text,
            original: _noteTextController.text,
          )
        : Note(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: _titleTextController.text.isEmpty
                ? 'Text Note ${DateTime.now().toLocal()}'
                : _titleTextController.text,
            original: _noteTextController.text,
            createdAt: DateTime.now(),
            summary: _noteSummary,
            tags: [],
          );
    await NoteStorage.saveNote(note);
  }

  void _generateSummary() async {
    final text = _noteTextController.text;
    if (text.isEmpty) return;
    setState(() {
      ;
      _noteTextController.text = 'Structurizing your note...';
    });
    final summary = await openRouterService.summarizeNote(text);
    if (summary != null) {
      setState(() {
        _noteSummary = summary;
        _noteTextController.text = _noteSummary!;
      });
    }
  }

  @override
  void dispose() {
    _noteTextController.dispose();
    _titleTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 14, 13, 13),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _saveNote();
            Navigator.pop(context);
          },
        ),
        title: TextField(
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          controller: _titleTextController,
          maxLines: 1,
          showCursor: true,
          decoration: const InputDecoration(
            hintText: 'Title',
            hintStyle: TextStyle(color: Colors.white54),
            border: InputBorder.none,
          ),
        ),
        backgroundColor: Colors.black45,
        actions: [
          IconButton(
            onPressed: _generateSummary,
            icon: const Icon(Icons.read_more),
          ),
          if (widget.note != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete note?'),
                    content: const Text(
                      'Are you sure you want to delete this note?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await NoteStorage.deleteNote(widget.note!.id);
                  if (!mounted) return;
                  Navigator.of(context).pop();
                }
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          autofocus: true,
          controller: _noteTextController,
          maxLines: null,
          showCursor: true,
          decoration: const InputDecoration(border: InputBorder.none),
        ),
      ),
    );
  }
}
