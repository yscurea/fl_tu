part of 'todo_detail.dart';

class _TitleSection extends HookConsumerWidget
    with TextEditingControllerUtilMixin {
  const _TitleSection();

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final isEditing = useState(false);
    final todoId = ref.read(_todoIdProvider);
    if (isEditing.value) {
      return HookBuilder(
        builder: (final context) {
          final titleController = useTextEditingController();
          watchControllerValue(
            controller: titleController,
            currentValue: ref.watch(
              todoDetailFamilyProvider(todoId).select((final val) {
                return val.title;
              }),
            ),
          );
          final submit = useCallback(() async {
            final newTitle = titleController.text;
            await ref
                .read(todoDetailController(todoId).notifier)
                .updateTitle(newTitle);
          }, [todoId, titleController]);
          return Row(
            children: [
              Expanded(
                child: TextField(
                  controller: titleController,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => submit(),
                  decoration: InputDecoration(
                    labelText: context.t.todo.todoEditor.titleLabel,
                  ),
                ),
              ),
              IconButton(
                tooltip: context.t.todo.save,
                icon: const Icon(Icons.check),
                onPressed: submit,
              ),
              IconButton(
                tooltip: context.t.todo.cancel,
                icon: const Icon(Icons.close),
                onPressed: () {
                  isEditing.value = false;
                },
              ),
            ],
          );
        },
      );
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            ref.watch(
              todoDetailFamilyProvider(todoId).select((final val) => val.title),
            ),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () {
            isEditing.value = true;
          },
        ),
      ],
    );
  }
}
