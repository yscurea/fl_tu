import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../application/use_case/query/auth/current_signed_in_user.dart';
import '../../infrastructure/repository/signed_in_user_repository.dart';
import '../i18n/translations.g.dart';
import '../widget/auth/sign_in_page.dart';
import '../widget/todo/detail/todo_detail.dart';
import '../widget/todo/list/todo_list.dart';

/// ナビゲーション用のグローバルキー
///
/// GoRouterによる管理下で使用できることが保障されるキー
final globalNavigationKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (final ref) => GlobalKey<NavigatorState>(),
);

/// プレゼンテーション層のルーティング設定
final appRouterProvider = Provider((final ref) {
  final authState = ref.watch(currentSignedInUserProvider);
  final repository = ref.watch(signedInUserRepositoryProvider);
  final refreshListenable = _GoRouterRefreshStream(repository.watch());
  ref.onDispose(refreshListenable.dispose);

  return GoRouter(
    navigatorKey: ref.watch(globalNavigationKeyProvider),
    initialLocation: '/list',
    refreshListenable: refreshListenable,
    redirect: (final context, final state) {
      if (authState.isLoading) {
        return null;
      }
      final isSignedIn = authState.asData?.value != null;
      final loggingIn = state.matchedLocation == '/sign-in';
      if (!isSignedIn) {
        return loggingIn ? null : '/sign-in';
      }
      if (loggingIn && isSignedIn) {
        return '/list';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/sign-in',
        builder: (final context, final state) => const SignInPage(),
      ),
      GoRoute(
        path: '/list',
        builder: (final context, final state) {
          return const TodoListWidget();
        },
        routes: [
          GoRoute(
            path: 'detail/:id',
            builder: (final context, final state) {
              final todoId = state.pathParameters['id'];
              if (todoId == null || todoId.isEmpty) {
                return Scaffold(
                  body: Center(
                    child: Text(context.t.todo.navigation.missingTodoId),
                  ),
                );
              }
              return TodoDetailWidget(todoId: todoId);
            },
          ),
        ],
      ),
    ],
  );
});

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(final Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
