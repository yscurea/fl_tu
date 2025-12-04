---
layout: summary
---

## Flutter テスト

---
layout: section
---

::title::

### Flutterのテストの基本

::content::

ここまでで実装だけならできるようになったと思います。実際にアプリを作ってみるといいでしょう。\
ですが、実装だけでなくテストも重要です。Flutterにおけるテストには以下のようなものがあります。

<div style="font-size: 0.9em;">

| 単体テスト(Unit Test)           | コードの最小単位である関数やメソッドをテストする   |
| ------------------------------- | -------------------------------------------------- |
| ウィジェットテスト(Widget Test) | ウィジェットの描画やイベント処理をテストする       |
| 統合テスト(Integration Test)    | 複数のコンポーネントが組み合わされた状態でのテスト |

</div>

<br/>

テスト用のコードはtestディレクトリの中に配置し、名前は`*_test.dart`という名前にします。

```
├── lib
└── test
    └── unit
        └── sample_test.dart
```

`*_test.dart`という名前にしないとテストとして認識されないので注意しましょう。


---

### 単体テスト

単体テストはコードの最小単位である関数やメソッドをテストするものです。一番単純なものですね。

`equals`などはMatcherと呼ばれるもので、`expect`の引数に渡してあげることでテストを行うことができます。\
Matcherの種類は多すぎるので、都度[こちら](https://api.flutter.dev/flutter/package-matcher_matcher/package-matcher_matcher-library.html)から確認しましょう。

<CodeCaption>単体テストの例</CodeCaption>

```dart
void main() {
  test('sample function test', () {
    final sample = SampleClass();
    expect(sample.sampleFunction(3), equals(6));
    expect(sample.sampleFunction(1), equals(2));
  });
}
```

<div style="display: flex;">
<div style="width: 65%; padding-right: 32px;">

テストの実行は以下のようにコマンドで実行するか、\
VSCodeのテストボタンから実行できます。

```bash
flutter test test/unit/sample_test.dart
```

</div>
<div style="padding-top: 16px;">

<img src="/test.png" width="250">

</div>
</div>

---

### 単体テスト: プロバイダーを使用する

`ProviderContainer`というものを使用して、プロバイダーをテストすることもできます。

```dart
ProviderContainer createContainer({
  ProviderContainer? parent,
  List<Override> overrides = const [],
  List<ProviderObserver>? observers,
}) {
  final container = ProviderContainer(
    parent: parent,
    overrides: overrides,
    observers: observers,
  );
  // containerのdisposeが行われるようにする
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('sample provider test', () async {
    final container = createContainer();
    // containerでreadする
    expect(container.read(sampleProvider), equals(100));
  });
}
```

---

### Widgetテスト

Widgetテストは、`Widget`の描画やイベント処理をテストするものです。\
基本的には`Finder`で`Widget`を探して、その`Widget`が存在するかどうかや、タップなどのイベントをシミュレートして結果が正しいかどうかをテストします。

`Finder`や`Matcher`など、テストに関連する情報は必要な時に[公式ページ](https://docs.flutter.dev/cookbook/testing/widget/introduction)を見返すようにすると良いでしょう。

```dart
class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text('100');
  }
}

void main() {
  testWidgets('SampleWidget test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SampleWidget()), // MaterialAppで囲んでおくと良い
    );
    expect(find.text('100'), findsOneWidget); // 100のテキストを持つWidgetが1つだけあることを確認
  });
}

```

---

### Widgetテスト: プロバイダーを使用する

<div grid="~ cols-2 gap-6">

<div>

プロバイダーを使用している場合は、`ProviderScope`で囲むことで、`Widget`テストでもプロバイダーを使用できるようになります。

```dart
void main() {
  testWidgets('SampleWidget', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SampleWidget()),
      ),
    );
    expect(find.text('100'), findsOneWidget);
  });
}
```

</div>

<div>

また、プロバイダーのモックを作るには、以下のようにoverrideを使用します。

```dart
final sampleProvider = Provider<int>((ref) => 100);

void main() {
  test('sample provider test', () async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SampleWidget()),
        overrides: [
          sampleProvider.overrideWith((ref) => 200),
        ],
      ),
    );
    expect(find.text('200'), findsOneWidget);
  });
}
```

</div>
</div>

---

### Notifierのモックは作らない

Notifierを直接モックするのではなく、Notifierが依存している抽象をモックすることでテストします。\
以下のようにNotifierをRepositoryに依存させることで、テストではRepositoryをoverrideします。

```dart
final repositoryProvider = Provider<Repository>(
  (ref) => throw UnimplementedError(),
);
abstract class Repository {
  Future<int> fetch();
}

final sampleProvider = NotifierProvider<SampleStateNotifier, int>(SampleStateNotifier.new);
class SampleStateNotifier extends Notifier<int> {
  @override
  int build() {
    return 0;
  }
  Future<void> fetch() async {
    final res = await ref.read(repositoryProvider).fetch();
    state = state.whenData((data) => data + res);
  }
}
```

プロバイダーのテストについて、より詳細な情報が必要であれば[こちら](https://riverpod.dev/ja/docs/essentials/testing)を参照してください。
