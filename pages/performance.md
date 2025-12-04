---
layout: section
---

## パフォーマンス考慮

---

### constによる再描画判定の阻止

ここからは状態管理におけるパフォーマンス改善のお話です。まずは最も単純なところです。

`Widget`のコンストラクタでLinterに`const`を付けるように注意されている場合、`const`をつけておきましょう。\
`Widget`インスタンスが使い回されることで、ある程度のパフォーマンス改善が期待できるため必ず実施してください。

その他にもLinterによって注意されている部分については、可能な限り対応しておきましょう。

```dart
class SampleWidget extends StatelessWidget {
  const SampleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sample Title'), // ここも
      ),
      body: const Center( // ここも
        child: Text('sample text'),
      ),
    );
  }
}
```


---

### Riverpodのパフォーマンス向上: refの範囲を絞る

小さな範囲で`ref`を使うことで、再構築処理を行う範囲を狭めることができます。\
例えば、`ConsumerWidget`を継承するclassを分割して定義することで範囲を絞ることができます。\
しかし、classを細かく定義しすぎると可読性が下がるため、`Consumer`を使用することも検討してください。

<div grid="~ cols-2 gap-4">

<div>

<CodeCaption>ConsumerWidget継承例</CodeCaption>
```dart
class Sample1Widget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('sample'),
        const Sample2Widget(),
      ],
    );
  }
}
class Sample2Widget extends ConsumerWidget {
  const SampleWidget({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.watch(sampleProvider));
  }
}
```

</div>

<div>

<CodeCaption>Consumer使用例</CodeCaption>

```dart
class SampleWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Consumer(
          builder: (context, ref, child) {
            return Text(ref.watch(sampleProvider));
          },
        ),
        const Text('sample'),
      ],
    );
  }
}
```

</div>
</div>

---

### Riverpodのパフォーマンス向上: selectを使用する

`select`を使用して必要な値だけを監視することで、必要最低限の時だけ再構築するようにします。\
以下コード例では`x`だけを監視しており、`SampleState`の参照が変わったり`y`が変わったりしても更新されないようになります。

```dart
class SampleState {
  const SampleState({
    required this.x,
    required this.y,
  });
  final int x;
  final int y;
}
// sampleProviderはSampleStateを提供するProvider
// 詳細は省略する
class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(
      ref.watch(sampleProvider.select((val) => val.x.toString())),
    );
  }
}
```

---

### Riverpodのパフォーマンス向上: Providerを挟む

考え方は`select`と同じで、UI側で必要とする部分だけを監視するために`Provider`を挟みます。\
これは`select`と違って、複雑な計算が必要になる場合などで使用することが多いです。

`select`だと`Widget`内で記述することになるため、ロジックを書かなければならない場合にはこの方法が適しています。

```dart
final calcResultProvider = Provider<String>((ref) {
  var tmp = ref.watch(sampleProvider);
  // ここで複雑な計算やフィルタ処理などを行う
  return tmp.x.toString();
});

class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.watch(calcResultProvider));
  }
}
```

---

### Riverpodのパフォーマンス向上: selectAsyncを使用する

`select`では`AsyncValue`を監視するときに記述量が多くなり面倒になりがちです。\
そこで、`selectAsync`を使用することでFutureを取得することができるのでこれも活用してみましょう。

```dart
final sampleProvider = FutureProvider<int>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  return 10;
});

final sample2Provider = FutureProvider<String>((ref) async {
  final sample = await ref.watch(sampleProvider.selectAsync((val) => val));
  return (sample * 2).toString();
});

class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.watch(sample2Provider));
  }
}
```

---


### FlutterHooksのパフォーマンス向上

考え方はプロバイダーの`select`と同様で、再描画処理の範囲を狭めるために可能な限り小さな範囲で`use**`を使用しましょう。\
また、細かくしすぎると読みづらいコードになるので、HookBuilderの使用も検討してください。

<div grid="~ cols-2 gap-4">

<div>

<CodeCaption>class分割例</CodeCaption>

```dart
class SampleHookWidget extends HookWidget {
  const SampleHookWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isEnabled = useState<bool>(false);
    final controller = useTextEditingController();
    return TextField(
      enabled: isEnabled.value,
      controller: controller,
    );
  }
}
```
</div>

<div>

<CodeCaption>HookBuilder使用例</CodeCaption>

```dart
class SampleHookWidget extends StatelessWidget {
  const SampleHookWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return HookBuilder(
      builder: (context) {
        final isEnabled = useState<bool>(false);
        final controller = useTextEditingController();
        return TextField(
          enabled: isEnabled.value,
          controller: controller,
        );
      },
    );
  }
}
```

</div>
</div>
