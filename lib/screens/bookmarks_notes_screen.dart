import 'package:flutter/material.dart';
import '../data/learning_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_widgets.dart';
import 'lesson_detail_screen.dart';

class BookmarksNotesScreen extends StatelessWidget {
  final AppState appState;

  const BookmarksNotesScreen({super.key, required this.appState});

  void _showNoteDialog(BuildContext context, {PersonalNote? existing}) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: existing?.title ?? '');
    final contentController =
        TextEditingController(text: existing?.content ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Note' : 'Edit Note'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: contentController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Note'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a note' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              if (existing == null) {
                appState.addNote(
                  titleController.text,
                  contentController.text,
                );
              } else {
                appState.updateNote(
                  existing.id,
                  titleController.text,
                  contentController.text,
                );
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkedLessons = LearningData.lessons
        .where((l) => appState.bookmarkedLessonIds.contains(l.id))
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Bookmarks & Notes',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            indicatorColor: AppTheme.rosePink,
            labelColor: AppTheme.vibrantPurple,
            tabs: [
              Tab(text: 'Bookmarks'),
              Tab(text: 'Personal Notes'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showNoteDialog(context),
          backgroundColor: AppTheme.rosePink,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Note'),
        ),
        body: TabBarView(
          children: [
            // Bookmarks Tab
            bookmarkedLessons.isEmpty
                ? const Center(
                    child: Text('No bookmarked lessons yet.'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: bookmarkedLessons.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final lesson = bookmarkedLessons[index];
                      return Card(
                        child: ListTile(
                          leading: const GradientIconBadge(
                            icon: Icons.bookmark_rounded,
                            gradient: AppTheme.bluePurpleGradient,
                            size: 42,
                          ),
                          title: Text(
                            lesson.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${lesson.level} • ${lesson.subtitle}'),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.bookmark_remove_rounded,
                              color: AppTheme.rosePink,
                            ),
                            onPressed: () =>
                                appState.toggleBookmarkLesson(lesson.id),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LessonDetailScreen(
                                  lesson: lesson,
                                  appState: appState,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),

            // Personal Notes Tab
            appState.notes.isEmpty
                ? const Center(
                    child: Text('No personal notes yet. Tap Add Note!'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: appState.notes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final note = appState.notes[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      note.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_rounded,
                                      color: AppTheme.royalBlue,
                                    ),
                                    onPressed: () => _showNoteDialog(
                                      context,
                                      existing: note,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppTheme.errorCoral,
                                    ),
                                    onPressed: () =>
                                        appState.deleteNote(note.id),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(note.content),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
