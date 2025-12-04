part of 'todo_detail.dart';

class _DescriptionSection extends HookConsumerWidget
    with TextEditingControllerUtilMixin {
  const _DescriptionSection();

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final isEditing = useState(false);
    final todoId = ref.read(_todoIdProvider);
    final theme = Theme.of(context);

    if (isEditing.value) {
      return HookBuilder(
        builder: (final context) {
          final descriptionController = useTextEditingController();
          watchControllerValue(
            controller: descriptionController,
            currentValue: ref.watch(
              todoDetailFamilyProvider(
                todoId,
              ).select((final val) => val.description),
            ),
          );
          final submit = useCallback(() async {
            final rawText = descriptionController.text.trim();
            final nextDescription = rawText.isEmpty ? null : rawText;
            await ref
                .read(todoDetailController(todoId).notifier)
                .updateDescription(nextDescription);
            isEditing.value = false;
          }, [todoId, descriptionController, isEditing]);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.t.todo.todoEditor.descriptionLabel,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descriptionController,
                autofocus: true,
                minLines: 3,
                maxLines: 5,
                textInputAction: TextInputAction.newline,
                onSubmitted: (_) => unawaited(submit()),
                decoration: InputDecoration(
                  hintText: context.t.todo.todoEditor.descriptionHint,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 4,
                  children: [
                    IconButton(
                      tooltip: context.t.todo.save,
                      icon: const Icon(Icons.check),
                      onPressed: () => unawaited(submit()),
                    ),
                    IconButton(
                      tooltip: context.t.todo.cancel,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        isEditing.value = false;
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
    }

    final description = ref.watch(
      todoDetailFamilyProvider(todoId).select((final val) => val.description),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.t.todo.todoEditor.descriptionLabel,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                isEditing.value = true;
              },
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (description?.isNotEmpty ?? false)
          Text(description!, style: theme.textTheme.bodyLarge)
        else
          Text(
            context.t.todo.notSet,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }
}
