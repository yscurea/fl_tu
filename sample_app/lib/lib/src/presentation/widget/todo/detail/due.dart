part of 'todo_detail.dart';

class _DueDateTile extends HookConsumerWidget {
  const _DueDateTile();

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final isEditing = useState(false);
    final draft = useState<DateTime?>(null);
    final todoId = ref.read(_todoIdProvider);
    final dueDate = ref.watch(
      todoDetailFamilyProvider(todoId).select((final val) => val.dueDate),
    );
    final dueDateFormat = DateFormat('y/MM/dd');

    useEffect(() {
      if (!isEditing.value) {
        draft.value = dueDate;
      }
      return null;
    }, [isEditing.value, dueDate]);

    Future<void> selectDate() async {
      final now = DateTime.now();
      final base = draft.value ?? dueDate ?? now;
      final picked = await showDatePicker(
        context: context,
        initialDate: base,
        firstDate: DateTime(now.year - 10),
        lastDate: DateTime(now.year + 10),
      );
      if (picked != null) {
        draft.value = DateTime(picked.year, picked.month, picked.day);
      }
    }

    Future<void> submit() async {
      await ref
          .read(todoDetailController(todoId).notifier)
          .updateDueDate(draft.value);
      isEditing.value = false;
    }

    if (isEditing.value) {
      final draftText = draft.value == null
          ? context.t.todo.notSet
          : dueDateFormat.format(draft.value!);
      return ListTile(
        leading: const Icon(Icons.event),
        title: Text(context.t.todo.todoDetail.dueDateLabel),
        subtitle: Text(draftText),
        trailing: Wrap(
          spacing: 4,
          children: [
            IconButton(
              tooltip: context.t.todo.select,
              icon: const Icon(Icons.calendar_today),
              onPressed: () => unawaited(selectDate()),
            ),
            IconButton(
              tooltip: context.t.todo.clear,
              icon: const Icon(Icons.clear),
              onPressed: () {
                draft.value = null;
              },
            ),
            IconButton(
              tooltip: context.t.todo.save,
              icon: const Icon(Icons.check),
              onPressed: () => unawaited(submit()),
            ),
            IconButton(
              tooltip: context.t.todo.cancel,
              icon: const Icon(Icons.close),
              onPressed: () {
                draft.value = dueDate;
                isEditing.value = false;
              },
            ),
          ],
        ),
      );
    }

    final displayDate = dueDate == null
        ? context.t.todo.notSet
        : dueDateFormat.format(dueDate);

    return ListTile(
      leading: const Icon(Icons.event),
      title: Text(context.t.todo.todoDetail.dueDateLabel),
      subtitle: Text(displayDate),
      trailing: IconButton(
        icon: const Icon(Icons.edit),
        onPressed: () {
          draft.value = dueDate;
          isEditing.value = true;
        },
      ),
    );
  }
}
