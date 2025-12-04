import 'package:hooks_riverpod/hooks_riverpod.dart';

final loadingStateProvider =
    NotifierProvider.autoDispose<LoadingStateNotifier, bool>(
      LoadingStateNotifier.new,
    );

class LoadingStateNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  set isLoading(final bool value) => state = value;
}
