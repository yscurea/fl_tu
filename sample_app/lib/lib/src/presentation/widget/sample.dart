import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

@immutable
class Sample {
  const Sample({this.field = ''});
  final String field;
  Sample copyWith({final String? field}) {
    return Sample(field: field ?? this.field);
  }
}

final sampleProvider = NotifierProvider(SampleNotifier.new);

class SampleNotifier extends Notifier<Sample> {
  @override
  Sample build() => const Sample();
  void updateField() {
    state = state.copyWith();
  }
}

class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    return Text(ref.watch(sampleProvider).field);
  }
}
