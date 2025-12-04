import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../application/dto/output/todo_detail.dart';
import '../../../../application/use_case/query/todo/fetch_todo_detail.dart';

/// 詳細画面のTODO情報保持
///
/// AsyncErrorは[FetchTodoDetailException]を保持
final todoDetailFamilyAsyncProvider = FutureProvider.autoDispose
    .family<TodoDetail, String>((final ref, final todoId) async {
      /// 詳細を取得するクエリユースケースを呼び出し、成功時のみDTOを返す。
      final result = await ref
          .read(getTodoDetailQueryProvider)
          .call(id: todoId);
      return result.match((final failure) => throw failure, (final dto) => dto);
    });
