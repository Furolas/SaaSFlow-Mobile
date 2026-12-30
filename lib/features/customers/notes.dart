import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/components.dart';
import '../../core/http/api_models.dart';
import '../auth/models.dart';
import 'models.dart';
import 'providers.dart';
import 'widgets.dart';

class CustomerNotes extends ConsumerStatefulWidget {
  const CustomerNotes(this.user, this.customer, {super.key});
  final UserProfile user;
  final CustomerKey customer;
  @override
  ConsumerState<CustomerNotes> createState() => _CustomerNotesState();
}

class _CustomerNotesState extends ConsumerState<CustomerNotes> {
  final draft = TextEditingController();
  int page = 0;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    draft.dispose();
    super.dispose();
  }

  Future<void> write({CustomerNote? remove, bool last = false}) async {
    if (busy) return;
    if (remove == null) {
      final problem = noteError(draft.text);
      if (problem != null) {
        setState(() => error = problem);
        return;
      }
    } else {
      final confirmed = await confirmDelete(
        context,
        'Not silinsin mi?',
        'Seçtiğiniz not kalıcı olarak silinecek.',
      );
      if (!confirmed || !mounted) return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    final actions = ref.read(customerActionsProvider);
    try {
      if (remove == null) {
        await actions.addNote(widget.customer, draft.text);
        if (!mounted) return;
        draft.clear();
        page = 0;
        if (!widget.user.permissions.contains('notes.read')) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Not eklendi.')));
        }
      } else {
        await actions.deleteNote(widget.customer, remove);
        if (last && page > 0) page--;
      }
    } on ApiError catch (e) {
      error = failureText(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = notesProvider((customer: widget.customer, page: page));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Müşteri notları', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 14),
        if (widget.user.permissions.contains('notes.create')) ...[
          TextField(
            controller: draft,
            enabled: !busy,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Yeni not',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: PrimaryButton(
              'Not ekle',
              onPressed: busy ? null : () => write(),
            ),
          ),
        ],
        if (busy) const LinearProgressIndicator(),
        if (error != null)
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 14),
        if (widget.user.permissions.contains('notes.read'))
          ...ref
              .watch(provider)
              .when<List<Widget>>(
                loading: () => [const LoadingState(label: 'Notlar yükleniyor')],
                error: (error, _) => [
                  ErrorState(
                    failureText(error),
                    onRetry: () => ref.invalidate(provider),
                  ),
                ],
                data: (data) => [
                  if (data.items.isEmpty) const EmptyState('Henüz not yok.'),
                  for (final note in data.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.text,
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Yazar kimliği · ${note.authorId}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(timeLabel(note.createdAt)),
                                ),
                                if (note.canDelete(widget.user))
                                  IconButton(
                                    tooltip: 'Notu sil',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: busy
                                        ? null
                                        : () => write(
                                            remove: note,
                                            last: data.items.length == 1,
                                          ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  Pager(data, (next) {
                    if (!busy) setState(() => page = next);
                  }),
                ],
              ),
      ],
    );
  }
}
