import 'package:hooks_riverpod/hooks_riverpod.dart';

final applicationNameProvider = Provider.autoDispose(
  (final ref) => 'Todo Sample App',
);
