---
layout: summary
---

## Riverpod

---
layout: section
---

### Riverpodとは

[Riverpod](https://riverpod.dev/ja/): Flutter(dart)のパッケージで、プロバイダーというものを使って、どの`Widget`からもアクセスできる状態を管理します。

<span style="text-decoration-line: underline; text-decoration-color: cyan;">状態とは、有り体に言えば「変数」です。</span>\
<span style="font-size: 0.8em;">例えば、画面に表示する数字をボタンを押すことでカウントアップさせるなどの場合、その数字を保持する変数が状態です。</span>

Riverpodのパッケージは以下の3つがありますが、今回はFlutterを使用しつつflutter_hooksも使用するため[hooks_riverpod](https://pub.dev/packages/hooks_riverpod)を選択します。

<div style="display: flex;">

<div style="width: 60%; font-size: 0.8em;">

| [riverpod](https://pub.dev/packages/riverpod)                 | Dartのみ使用する場合                  |
| ------------------------------------------------------------- | ------------------------------------- |
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) | FlutterでRiverpodのみ使用する場合     |
| [hooks_riverpod](https://pub.dev/packages/hooks_riverpod)     | Riverpodとflutter_hooksを使用する場合 |

</div>

<div style="width: 37%;">

<img src="https://github.com/rrousselGit/riverpod/raw/master/resources/icon/Facebook%20Cover%20A.png?raw=true" alt="Riverpod logo" style="display: block; margin: 0 auto;"/>

</div>
</div>

flutter_hooksも状態管理のためのライブラリで、後に使い方も紹介します。\
まずはFlutterプロジェクトで以下のコマンドを実行して、最新のriverpodを使用できるようにしておきましょう。

```bash
flutter pub add hooks_riverpod hooks_riverpod
```

---

### Riverpodによる状態管理の基本

<div grid="~ cols-2 gap-4">

<div>

Riverpodの構成要素は大きく分けて2つあります。

- プロバイダー\
  変数を制御・提供するための入れ物
- refオブジェクト\
  プロバイダーにアクセスするために使用するオブジェクト\
  `Widget`の中やプロバイダーの中で手に入る

</div>

<div style="text-align: center; padding-top: 1.5em;">

```mermaid
flowchart LR

subgraph プロバイダー
  変数
end

subgraph Widget
  direction TB
  ref-->|"変数を操作"|変数
  変数-->|"変数を取得"|ref
end
```

</div>
</div>

<span style="text-decoration-line: underline; text-decoration-color: cyan;">プロバイダーによって変数を提供し、refによってその変数に対して取得・操作する</span>というのがRiverpodのざっくりとした使い方です。

このプロバイダーを使い始めるためには、以下のように一番上の`Widget`を`ProviderScope`で囲む必要があります。\
忘れずに記述しましょう。

```dart
void main() {
  runApp(
    const ProviderScope(
      child: SampleWidget(),
    ),
  );
}
```


---

### プロバイダーの種類

プロバイダーには様々な種類があり、一覧で記述しておきます。\
次頁以降で各プロバイダーの詳細を見ていきましょう。

| Provider                                          | 最も単純なプロバイダー                                                                                     |
| ------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| NotifierProvider                                  | クラスで提供する値を制御するプロバイダー                                                                   |
| FutureProvider                                    | AsyncValue\<T\>を提供するプロバイダー                                                                      |
| StreamProvider                                    | Streamで変化する値をAsyncValue\<T\>として提供するプロバイダー                                              |
| AsyncNotifierProvider                             | クラスで提供する値を制御するFutureProvider                                                                 |
| StreamNotifierProvider                            | クラスで提供する値を制御するStreamProvider                                                                 |
| <span style="opacity: 0.6;">ChangeNotifier</span> | <span style="opacity: 0.6;">mutableで複雑な状態管理を行うプロバイダー (※基本的に使用することがない)</span> |

<div style="padding-top: 10px; font-size: 13px; text-align: right; opacity: 0.8;">
(※StateProviderとStateNotifierProviderは旧バージョンで使用されていたもので、現在は非推奨です。)
</div>

---


### プロバイダーの種類：Provider

<div grid="~ cols-2">

<div>

`Provider`を使った基本的なコードを記述します。

<div style="font-size: 15px;">

- Providerが提供する型をジェネリクスに指定しつつ、提供する値を計算する関数を記述する
- `ConsumerWidget`を継承して手に入る`ref`オブジェクトを使って`ref.watch`することで、Providerが提供する値を読み取ることができる

<br/>

</div>


<CodeCaption>Providerの基本のサンプルコード</CodeCaption>

```dart
final sampleProvider = Provider<String>((ref) => 'aaa');

// widget
class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key});

  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.watch(sampleProvider)); // 「aaa」が表示される
  }
}
```

</div>

<div style="display: flex; justify-content: center; padding-top: 1.2em;">

```mermaid {scale: 0.9}
sequenceDiagram
  sampleProvider ->> sampleProvider: 初期化:'aaa'を保持する
  sampleProvider ->> Widget: ref.watchによる状態の監視
  Widget ->> Widget: 取得できた値で画面描画
```

</div>
</div>

しかし、これは一定の値(計算結果)を提供するだけであり、`Provider`だけでは画面を動的に変化させることができません。\
そこで、値を操作するためのメソッドも一緒に提供するプロバイダーがあり、それが次頁で説明する`NotifierProvider`です。


---

### プロバイダーの種類：NotifierProvider

`NotifierProvider`は`Provider`とは違い、<span style="text-decoration-line: underline; text-decoration-color: cyan;">提供する値を更新するメソッドも提供します</span>。\
また、`ref.read(**.notifier)`で提供されるメソッドにアクセスできます。


<CodeCaption>NotifierProviderの基本のサンプルコード: カウンターを表すint型を提供している</CodeCaption>

```dart {1-10|11-19}
final counterProvider = NotifierProvider<CounterNotifier, int>(CounterNotifier.new); // プロバイダーを定義
class CounterNotifier extends Notifier<int> {
  @override
  int build() {
    return 0;
  }
  void increment() {
    state += 1;
  }
}
// Widgetでプロバイダーを使用
TextButton(
  child: Text(
    'カウンター: ${ref.watch(counterProvider)}'
  ),
  onPressed: () {
    ref.read(counterProvider.notifier).increment(); // increment呼び出し
  },
)
```

---

### プロバイダーの種類：NotifierProvider

<div style="display:flex;">

<div style="width:55%;">

前頁のコードで出てきた`state`というのは、プロバイダーが提供する値そのものを指します。\
この`state`を更新することで提供する値に変化が生じます。

そして、`state`を更新するメソッドなどを定義しているのが`notifier`で\
`ref.read(**.notifier)`のように`notifier`にアクセスすることで、メソッドにアクセスできます。

`state`が変化したことは`ref.watch`しているものに通知され、\
<span style="text-decoration-line: underline; text-decoration-color: cyan;">自動で画面を更新してくれます</span>。

右図に前頁例の動作の流れを示しておきます。\
<span style="font-size: 0.8em; opacity: 0.8;">プロバイダーが提供する値の初期化は自動で行われます。</span>

</div>

<div>

```mermaid {scale: 0.69, alt: 'A simple sequence diagram'}
sequenceDiagram
  counterProvider ->> counterProvider: 初期値0を保持する
  counterProvider ->> Widget: ref.watchによる状態の監視
  Widget ->> Widget: 取得できた値で画面描画
  Widget ->> counterProvider: ref.readでincrement呼び出し
  counterProvider ->> counterProvider: stateに+1する
  counterProvider ->> Widget: ref.watchしているものに通知
  Widget ->> Widget: 新しい値で画面を再描画
```

</div>
</div>

---

### プロバイダーの種類：NotifierProvider

`state`と`notifier`、`Widget`の関係は図にすると以下のようになります。

```mermaid
flowchart LR

subgraph sampleProvider
  Notifier-->|"stateを変更"|state
end

subgraph ConsumerWidget
  direction TB
  SampleWidget-->|"ref.read(sampleProvider.notifier)"|Notifier
  state-->|"ref.watch(sampleProvider)"|SampleWidget
end
```

`notifier`に`state`への変更ロジックを記述することで、`Widget`からロジックを切り離して管理できます。

ちなみに、`ref.read(sampleProvider)`のような記述をしても`state`を取得できます。\
しかし、<span style="text-decoration-line: underline; text-decoration-color: red;">`ref.watch`で監視していないと状態が変更されても画面を更新できない</span>ため注意してください。\
とあるメソッド内で現時点の`state`を取得して使用するといった状況以外では、基本的に`ref.watch`を使用することを推奨します。

逆に`notifier`はその場でメソッドを呼び出したいだけで監視する必要がないため、`ref.read`でメソッドにアクセスしています。



---


### プロバイダーの種類：FutureProvider

次に紹介するのは`FutureProvider`です。これまでのプロバイダーだけでは非同期処理を行うのが難しいです。\
この`FutureProvider`は`Provider`のFuture版で、\
非同期的に値を取得するため、<span style="text-decoration-line: underline; text-decoration-color: cyan;">`AsyncValue<T>`</span>として値を提供するプロバイダーです。

<CodeCaption>FutureProviderの基本のサンプルコード</CodeCaption>

```dart
final sampleProvider = FutureProvider<int>((ref) async {
  await Future.delayed(const Duration(seconds: 1)); // 非同期処理を待ってから初期値を返す
  return 10;
});

class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncVal = ref.watch(sampleProvider);
    return switch (asyncVal) {
      AsyncData<int>(:final value) => Text('$value'),
      AsyncError<int>(:final error) => Text('$error'),
      _ => CircularProgressIndicator(),
    };
  }
}
```

---

### プロバイダーの種類：FutureProvider (AsyncValueについて)

`AsyncValue`を一言で表すなら<span style="text-decoration-color: cyan; text-decoration-line: underline;">非同期でデータを取得するときに発生し得る全ての状態を表現するためのクラス</span>です。

<div style="display: flex;">

<div style="width: 60%;">

右図は非同期処理において起こり得る状態遷移を表しています。🤮

図のような非同期処理において起こり得る状態をクラスひとつで表現できるようにしたものが`AsyncValue`ですが、\
すぐに全て把握するのは難しく、まずはざっくりと３つの状態があることを把握しておきましょう。

- データ取得中のとき
- データを保持しているとき
- 取得中にエラーが発生したとき

複雑ですが、どのような状況で画面にどういった情報を表示するかを制御することができるようになるため重要なクラスです。

</div>

<div>

```mermaid {scale: 0.47}
graph TD;
  A(初回取得中)-->|成功|B[データ取得完了]
  A-->|失敗|C[エラー発生];

  B-->|再取得|D(再取得中_前回のデータ持ち);
  B-->|異なる条件で取得|F(取得中_前回のデータ持ち);

  C-->|異なる条件で取得|G(取得中_前回のエラー持ち);
  C-->|再取得|E(再取得中_前回のエラー持ち);

  D-->|成功|B;
  D-->|失敗|H[前回のデータを持つエラー];

  E-->|成功|B;
  E-->|失敗|C;

  F-->|成功|B;
  F-->|失敗|H[前回のデータを持つエラー];

  G-->|成功|B;
  G-->|失敗|C;

  H-->|再取得|J(再取得中_前回のデータとエラーを持つ);
  H-->|異なる条件で取得|K(取得中_前回のデータとエラーを持つ);

  J-->|成功|B
  J-->|失敗|H

  K(取得中_前回のデータとエラーを持つ)-->|成功|B;
  K-->|失敗|H;
```

</div>

</div>




---

### プロバイダーの種類：FutureProvider (AsyncValueについて)

`AsyncValue`の正体は抽象クラスで、3つの具象クラスに分けられています。

- `AsyncLoading`: データ取得中のとき
- `AsyncData`: データを保持しているとき
- `AsyncError`: 取得中にエラーが発生したとき

また、それぞれが3つのパラメータを持っています。

- `value`(`hasValue`で存在するかどうかチェックできる)\
  `AsyncData`の場合は常に`null`ではない
- `error`(`hasError`で存在するかどうかチェックできる)\
  `AsyncError`の場合は常に`null`ではなく、`AsyncData`の場合は常に`null`
- `isLoading`\
  `AsyncLoading`の場合は常に`true`

これらを組み合わせて前頁の図のような様々な状態を表現しています。\
`AsyncData`でも`isLoading`が`true`、`AsyncError`でも`isLoading`が`true`などが存在し得ます。

---

### プロバイダーの種類：FutureProvider (AsyncValueについて)

`FutureProvider`の場合、後から値を変更するメソッドがないので、以下の流れを把握できていれば十分です。

<div style="text-align: center;">

```mermaid {scale: 0.62}
graph LR
  A[AsyncLoading] -->|成功| B[AsyncData]
  A -->|失敗| C[AsyncError]
  B -->|ref.invalidate| D[AsyncData: isLoading]
  C -->|ref.invalidate| E[AsyncError: isLoading]
  D -->|成功| F[AsyncData]
  D -->|失敗| G[AsyncError:isLoading,hasValue]
  E -->|成功| H[AsyncData]
  E -->|失敗| I[AsyncError]
```

</div>

最初の非同期処理を終えた後`AsyncData`か`AsyncError`になってから、`FutureProvider`を初期化した時に`isLoading`が`true`になり、再度非同期処理を行います。初期化は`invalidate()`を使用します。\
これはプロバイダーの保持している状態をリセットするために使用します。

```dart
ref.invalidate(sampleProvider);
```

---

### プロバイダーの種類：FutureProvider (AsyncValueについて)

初期化して`isLoading`が`true`となっても前回の値は保持されています。\
これは、前回取得できていた値や発生していたエラーを表示しつつ、新しい値を取得中であることを表すためです。

`Widget`側で、受け取った`AsyncValue`を先述の6状態で分岐させて書くには以下のように記述します。

<CodeCaption>switch式による分岐の例：毎回全て書く必要はなく、適宜省略して書いてください</CodeCaption>

```dart
Widget build(BuildContext context, WidgetRef ref) {
  final asyncVal = ref.watch(sampleProvider);
  return switch(asyncVal) {
    AsyncData<String>(:final value, isLoading: false) => Text(value),
    AsyncData<String>(:final value, isLoading: true) => Text('has $value, but isLoading'),
    AsyncError<String>(:final error, isLoading: false) => Text('$error'),
    AsyncError<String>(:final error, isLoading: true, hasValue: false) => Text('has $error, but isLoading'),
    AsyncError<String>(:final error, hasValue: true, :final value?, isLoading: true) => Text('has $error & $value, but isLoading'),
    _ => const CircularProgressIndicator(), // その他
  };
}
```

<div style="font-size: 0.9em; opacity: 0.8;">

dartのswitch式については[こちら](https://dart.dev/language/branches)を参照してください。多少癖がある書き方なので、慣れるまで時間がかかるかもしれません。\
`AsyncValue`を扱う上では頻繁に使用するものなので習得できることが望ましいです。

</div>

---

### プロバイダーの種類：FutureProvider (AsyncValueについて)

switch式で分岐できるようになる前は、以下のように`when`によって分岐させていました。今でも使用されています。

```dart
return asyncVal.when(
  data: (value) => Text('$value'),
  error: (error, stack) => Text('$error'),
  loading: () => const CircularProgressIndicator(),
);
```

`when`では以下の引数によって制御するため、細かく制御するのは面倒でした。

<div style="font-size: 0.8em; opacity: 0.8;">

- `skipLoadingOnReload`: 他のプロバイダーを`ref.watch`していて、依存先が変わった時にloading扱いにしない
- `skipLoadingOnRefresh`: `invalidate`した場合に、loading扱いにしない
- `skipError`: `AsyncError`でも`value`があればdata扱いにする

</div>

```dart
return asyncVal.whenOrNull(
  skipLoadingOnReload: true,
  data: (value) => Text('$value'),
  error: (error, stack) => Text('$error'),
  loading: () => const CircularProgressIndicator(),
);
```

今では、switch式による完全な制御が行えるので、そちらの使用を推奨します。

---

### プロバイダーの種類：StreamProvider

次に紹介するのは`Provider`のStream版です。`FutureProvider`と同じで非同期な値を提供するため、`AsyncValue<T>`として値を提供するプロバイダーです。
Streamについては[こちら](https://dart.dev/tutorials/language/streams)を参照してください。\
`invalidate()`の挙動は`FutureProvider`と同じですが、<span style="text-decoration-line: underline; text-decoration-color: red;">`yield`で値が返った後に次のデータを取得するまでの間の処理中は`isLoading`でも`AsyncLoading`でもないです</span>。次のデータが取得できたら`AsyncData`から`AsyncData`になるだけです。

<div style="display: flex;">

<div style="text-align: center; width: 40%;">

```mermaid {scale: 0.60}
graph TD
  A[AsyncLoading] -->|成功| B[AsyncData_1]
  A[AsyncLoading] -->|失敗| G[AsyncError]
  B -->|次も成功: isLoadingは挟まらない| C[AsyncData_2]
  C -->|次も成功: isLoadingは挟まらない| D[AsyncData_3]
```

</div>

<div>

```dart
final sampleStreamProvider = StreamProvider<String>((ref) async* {
  final streamList = Stream.fromIterable(['sample', 'sample2', 'sample3']);
  await for (final value in streamList) {
    yield value;
  }
});
class SampleStreamWidget extends ConsumerWidget {
  const SampleStreamWidget({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(sampleStreamProvider)) {
      AsyncData(:final value) => Text(value),
      AsyncError(:final error) => Text(error.toString()),
      _ => const CircularProgressIndicator(),
    };
  }
}
```

</div>
</div>


---

### プロバイダーの種類：AsyncNotifierProvider

次は最も苦戦するであろうプロバイダーです。`AsyncValue`を提供する`NotifierProvider`です。\
`FutureProvider`と違い、取得後に任意のメソッドで`state`に変更を加えることができます。

```dart
final sampleProvider = AsyncNotifierProvider<SampleNotifier, int>(
  SampleNotifier.new,
);
class SampleNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    await Future.delayed(const Duration(seconds: 1)); // 非同期処理を待ってから初期値を返す
    return 0;
  }
  void increment() {
    state = state.whenData((data) => data + 1)
  }
}
// widget側
return switch (ref.watch(sampleProvider)) {
  AsyncData<int>(:final value) => Text('$value'),
  AsyncError<int>(:final error) => Text('$error'),
  _ => CircularProgressIndicator(),
};
ref.read(sampleProvider.notifier).increment();
```

---

### プロバイダーの種類：AsyncNotifierProvider

`state`を自由に変更できてしまうため、変更処理には気を付けないといけません。\
<span style="font-size: 0.8em; opacity: 0.8;">例えば、`FutureProvider`では初回の非同期処理中にだけ`AsyncLoading`になっていましたが、
`state`に直接`AsyncLoading()`を代入することで、任意のタイミングで`AsyncLoading`になってしまいます。</span>\
`AsyncValue`を後から変更するための便利なメソッドはいくつか用意されているので、それらを駆使して実装しましょう。

<div grid="~ cols-2 gap-4">

<div>

<CodeCaption>guard: 発生したエラーをAsyncErrorに変換、エラーがなければAsyncDataに変換</CodeCaption>

```dart
state = await AsyncValue.guard<String>(() async {
  await Future<dynamic>.delayed(const Duration(seconds: 1));
  return 'Hello World';
});
```

<br/>

<CodeCaption>copyWithPrevious: 前回の状態を保持して更新</CodeCaption>

```dart
// 再取得前にローディングにする
state = const AsyncLoading<String>().copyWithPrevious(state);
// 条件を変えて取得する前にローディングにする
state = const AsyncLoading<String>().copyWithPrevious(
  state,
  isRefresh: false,
);
```

</div>

<div>

<CodeCaption>whenData: stateがAsyncDataの時だけdataに変更を加える</CodeCaption>
```dart
state = state.whenData((data) {
  final newString = '$data!';
  return newString;
});
```

<br/>

<CodeCaption>unwrapPrevious: 前回までの状態を消す</CodeCaption>

```dart
state = state.unwrapPrevious();
```

</div>
</div>

---

### プロバイダーの種類：AsyncNotifierProvider (AsyncValueについて)

ほとんどの場合、`FutureProvider`で紹介したときの条件分岐ができていれば十分だと思いますが、\
ひとつ注意点があります。

`state = AsyncLoading<T>().copyWithPrevious(state, isRefresh: false);`とすると、前回の値やエラーが保持されることには変わりませんが、
クラスが`AsyncData`や`AsyncError`ではなく、`AsyncLoading`になることに注意してください。\
<span style="font-size: 0.8em; opacity: 0.8;">`state = copyWithPrevious(state);`とすると`AsyncData`か`AsyncError`の`isLoading`が`true`になるだけで、`AsyncLoading`にはならない。</span>

これは、リフレッシュではない（同じ条件での取得でない）と指定していることになっており、
新しい条件で新しい値を取得しようとしているので、<span style="text-decoration-line: underline; text-decoration-color: cyan;">初回取得(`AsyncLoading`)であるように扱われています</span>。
前回の値は`AsyncLoading`の`value`に保持されています。

この挙動はページングのような次のデータを取得する（条件は変わるが前回の値は使う）といった事例で有用です。

`isRefresh`を`true`のまま`copyWithPrevious`で上書きしても保持しているデータが同じだからといって、\
<span style="text-decoration-line: underline; text-decoration-color: red;">雑に全てリフレッシュ扱いとすると、UIとの齟齬が生まれるので複数人で開発するときは特に注意してください。</span>

<div style="font-size: 0.8em; opacity: 0.8;">

`AsyncValue`では、\
クラスが`AsyncData`(or `AsyncError`)で`isLoading`が`true`のときをリフレッシュと呼び、\
クラスが`AsyncLoading`で`value`(or `error`)を保持しているときをリロードと呼んでいます。

</div>

---

### プロバイダーの種類：AsyncNotifierProvider (AsyncValueについて)

内部的に`AsyncValue`を使用しているプロバイダーについては、`invalidate()`によって自動で`isLoading`を`true`にしてくれるなど行ってくれています。\
そのため、やむを得ない場合を除き、直接`AsyncValue`を使用するのは避けましょう。<span style="font-size: 0.9em; opacity: 0.8;">実装者の負担が増えます。😢</span>

<div grid="~ cols-2 gap-4">

<div>

<CodeCaption>推奨：AsyncNotifierProviderの例</CodeCaption>

```dart
final sampleProvider = AsyncNotifierProvider<
  SampleNotifier,
  int
>(SampleNotifier.new);

class SampleNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    await Future.delayed(const Duration(seconds: 1));
    return 0;
  }
}
```

</div>

<div>

<CodeCaption>非推奨：NotifierProviderでAsyncValueを直接使用する例</CodeCaption>

```dart
final sampleProvider = NotifierProvider<
  SampleNotifier,
  AsyncValue<int>
>(SampleNotifier.new);

class SampleNotifier extends Notifier<AsyncValue<int>> {
  @override
  AsyncValue<int> build() async {
    return AsyncData(0);
  }
}
```

</div>

</div>


---

### プロバイダーの種類：StreamNotifierProvider

<span style="font-size: 0.9em; opacity: 0.8;">これはあまり使用する場面はないと思いますが、存在していることは紹介しておきます。</span>\
`StreamProvider`の`NotifierProvider`版です。\
Stream処理における状態を管理するための`AsyncValue`を提供する`NotifierProvider`です。

```dart
final sampleProvider = StreamNotifierProvider<SampleNotifier, int>(SampleNotifier.new);

class SampleNotifier extends StreamNotifier<int> {
  @override
  Stream<int> build() async* {
    final streamList = Stream<int>.fromIterable(List<int>.generate(10, (i) => i + 1));
    await for (final val in streamList) {
      await Future.delayed(const Duration(seconds: 1));
      yield val;
    }
  }
}
// widget側
return switch (ref.watch(sampleProvider)) {
  AsyncData<int>(:final value) => Text('$value'),
  AsyncError<int>(:final error) => Text('$error'),
  _ => CircularProgressIndicator(),
};
```

---

### プロバイダー全般の注意点: 定義場所

ここまで紹介してきたプロバイダーについて、いくつか注意点があります。\
まず、プロバイダーを<span style="text-decoration-line: underline; text-decoration-color: red;">必ずグローバルに定義する</span>ようにしてください。\
[Riverpodの公式ドキュメント](https://riverpod.dev/ja/docs/essentials/do_dont)でも指摘されているように、ローカルに定義するとメモリリークなどの原因になります。

<br/>

<div grid="~ cols-2 gap-4">

<div>

<CodeCaption><span style="color: red; font-weight: bold;">x</span> ローカルに定義した例</CodeCaption>

```dart
class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key});

  Widget build(BuildContext context, WidgetRef ref) {
    final sampleProvider = Provider<int>((ref) => 0);
    return Text(ref.watch(sampleProvider));
  }
}
```


</div>

<div>

<CodeCaption><span style="color: green; font-weight: bold;">o</span> グローバルに定義した例</CodeCaption>

```dart
final sampleProvider = Provider<int>((ref) => 0);

class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key});

  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.watch(sampleProvider));
  }
}
```


</div>

</div>

---

### プロバイダー全般の注意点: 定義場所

とはいえ、プロバイダーがグローバルに定義されることによって、依存関係が煩雑になりがちです。\
その問題への対処法のひとつを紹介します。それが、<span style="text-decoration-line: underline; text-decoration-color: cyan;">`mixin`</span>を使用することです。

どのプロバイダーがどこの`Widget`からアクセスされているかといった依存関係を整理するために、\
`mixin`を使用して「このクラスにこのプロバイダーが関係している」といったことを、コード上に記述することができるようになります。

記述するかどうかは実装者に委ねられるので明確なものではありませんが、\
プロジェクトで使用を強制してみるなどの検討を行う価値はあると思われます。

```dart
mixin class SampleState {
  int sampleValue(WidgetRef ref) => ref.watch(sampleProvider);
}

class SampleWidget extends ConsumerWidget with SampleState {
  const SampleWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text('${sampleValue(ref)}');
  }
}
```

---

### プロバイダー全般の注意点: 定義場所

もし、特定の`Widget`でのみ使用する状態が必要であれば、後述する`Hooks`を使用してください。\
「特定の`Widget`でのみ使用するが、どうしてもプロバイダーで管理したい」といった場合は`ProviderScope`を使用してください。

<div grid="~ cols-2 gap-4">

<div>

```dart
final sampleProvider = Provider<int>((ref) => 100);

// widget側
@override
Widget build(BuildContext context, WidgetRef ref) {
  // ここで使えるrefは、ProviderScope外のものなので注意!!!
  print(ref.watch(sampleProvider).toString()); // 100
  return ProviderScope(
    overrides: [
      // Providerを上書き
      sampleProvider.overrideWith((ref) => 0),
    ],
    child: Consumer(
      builder: (context, ref, child) {
        // ここで使えるrefは、ProviderScope内のもの。0が取れる
        return Text(ref.watch(sampleProvider).toString());
      },
    ),
  );
}
```


</div>

<div>

```dart
// ProviderScopeで上書きしないとUnimplementedErrorを投げる
// これによって実質的にグローバルに定義されないことになる
final sampleNotifierProvider = NotifierProvider<SampleNotifier,
  int>(() => throw UnimplementedError());

// widget側
return ProviderScope(
  overrides: [
    // NotifierProviderを上書き
    sampleNotifierProvider.overrideWith(SampleNotifier.new),
  ],
  child: Consumer(
    builder: (context, ref, child) {
      return Text(
        ref.watch(sampleNotifierProvider).toString(),
      );
    },
  ),
);
```

</div>

</div>


---

### プロバイダー全般の注意点: 参照の更新

次の注意点は、状態変化による画面の自動更新についてです。\
プロバイダーは`ref.watch`することで自動で画面を更新してくれる便利なものですが、\
`state`がクラスのような参照を表すものの場合、<span style="text-decoration-line: underline; text-decoration-color: red;">参照が変更されなければ値が更新されたとして判定されない</span>ことに注意してください。

<div grid="~ cols-2 gap-4">

<div>

<CodeCaption><span style="color: red; font-weight: bold;">x</span> 間違った例</CodeCaption>

```dart
class SampleState {
  SampleState({required this.x});
  int x;
}

final sampleProvider = NotifierProvider<
  SampleStateNotifier,
  SampleState
>(SampleStateNotifier.new);
class SampleStateNotifier extends Notifier<SampleState> {
  @override
  SampleState build() {
    return SampleState(x: 0);
  }
  void increment() {
    state.x += 1; // 参照が更新されないため、watchしても更新されない
  }
}
```

</div>

<div>


<CodeCaption><span style="color: green; font-weight: bold;">o</span> 正しい例</CodeCaption>

```dart
class SampleState {
  const SampleState({required this.x});
  final int x;
}

final sampleProvider = NotifierProvider<
  SampleStateNotifier,
  SampleState
>(SampleStateNotifier.new);
class SampleStateNotifier extends Notifier<SampleState> {
  @override
  SampleState build() {
    return SampleState(x: 0);
  }
  void increment() {
    state = SampleState(x: state.x + 1);
  }
}
```

</div>
</div>

---

### プロバイダー全般の注意点: 参照の更新

こういった参照の更新問題のために、`copyWith`メソッドをクラスに定義しておくことがよくあります。\
([freezed](https://pub.dev/packages/freezed)パッケージを使用すると`copyWith`など便利なメソッドを生成できます。)

```dart
@immutable
class SampleState {
  const SampleState({required this.x, required this.y});
  final int x;
  final int y;
  SampleState copyWith({int? x, int? y}) {
    return SampleState(x: x ?? this.x, y: y ?? this.y);
  }
}

final sampleProvider = NotifierProvider<SampleStateNotifier, SampleState>(SampleStateNotifier.new);
class SampleStateNotifier extends Notifier<SampleState> {
  @override
  SampleState build() {
    return SampleState(x: 0, y: 0);
  }
  void increment() {
    state = state.copyWith(x: state.x + 1); // 参照が更新されるため、UIも更新される
  }
}
```

---

### プロバイダー全般の注意点: 更新中の更新

3つ目の注意点です。\
プロバイダーは初期化時に`ref`を取得できますが、その時に別のプロバイダーを更新することはしないでください。\
してしまったらエラーになります。設計など見直しましょう。\
どうしても更新する必要があるときは`WidgetsBinding.instance.addPostFrameCallback`を使用してください。\
これは、次のフレームが描画された後に実行される関数を記述できます。

<div grid="~ cols-2 gap-4">

<div>

<CodeCaption><span style="color: red; font-weight: bold;">x</span> 誤っているコード例</CodeCaption>

```dart
final sampleProvider = NotifierProvider<
  SampleNotifier,
  int>(SampleNotifier.new);
class SampleNotifier extends Notifier<int> {
  @override
  int build() {
    // プロバイダーの更新中に他のプロバイダーを更新はダメ
    ref.read(otherProvider.notifier).increment();
    return 0;
  }
  void increment() {
    state += 1;
  }
}
```

</div>

<div>

<CodeCaption><span style="color: green; font-weight: bold;">o</span> 正しいコード例</CodeCaption>

```dart
final sampleProvider = NotifierProvider<
  SampleNotifier,
  int>(SampleNotifier.new);
class SampleNotifier extends Notifier<int> {
  @override
  int build() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(otherProvider.notifier).increment();
    });
    return 0;
  }
  void increment() {
    state += 1;
  }
}
```

</div>
</div>

---


### 各プロバイダーに付与できる修飾子について

プロバイダーには`autoDispose`と`family`という修飾子を付与でき、効果は以下の通りです。

<div style="font-size: 0.9em;">

- `autoDispose`\
  `ref.watch`するものがいなくなると保持している状態を破棄し、メモリを解放する
- `family`\
  外部のパラメータで別々のプロバイダーを作成できるようになる <span style="font-size: 0.8em; opacity: 0.8;">(例：IDによって別のプロバイダーとして使用するなど)</span>

</div>

<div grid="~ cols-2 gap-2" style="margin-top: 10px;">

<div>

<CodeCaption>autoDispose例</CodeCaption>

```dart
final sample1Provider = Provider.autoDispose<int>(
  (ref) => 10,
);

final sample2Provider = NotifierProvider.autoDispose<
  Sample2Notifier,
  int
>(Sample2Notifier.new);

class Sample2Notifier extends AutoDisposeNotifier<int> {
  @override
  int build() => 0;
}
```

</div>
<div>

<CodeCaption>family例</CodeCaption>

```dart
final sample3Provider = Provider.family<int, String>(
  (ref, arg) => 10, // arg(String)によって別の値を返すなど
);

final sample4Provider = NotifierProvider.family<
  Sample4Notifier,
  int,
  String
>(Sample4Notifier.new);

class Sample4Notifier extends FamilyNotifier<int, String> {
  @override
  int build(String arg) => 0; // argによって別の値を返すなど
}
```

</div>
</div>

---

### 各プロバイダーに付与できる修飾子について: autoDispose

プロバイダーはグローバルに定義するため、普通に定義していると常にメモリを使い続けます。\
そのため、基本的に<span style="text-decoration-line: underline; text-decoration-color: cyan;">プロバイダーには`autoDispose`を付与する</span>ことを推奨します。

逆に`autoDispose`を付与したプロバイダーは`ref.watch`しているものがいなくなったときに値を破棄してしまいます。\
`Widget`内の必要なところで`ref.watch`することはもちろんのこと、<span style="text-decoration-line: underline; text-decoration-color: red;">条件分岐で`ref.watch`が実行されなくなっても監視していないと判定されて破棄される</span>ことに注意してください。

<div grid="~ cols-2 gap-4">

<div>

<CodeCaption>sampleProviderが破棄される可能性があるコード</CodeCaption>

```dart
class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key, required this.isWatch});
  final bool isWatch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isWatch) {
      return Text(ref.watch(sampleProvider));
    } else {
      return Text('sample');
    }
  }
}
```

</div>

<div>

<CodeCaption>sampleProviderが破棄されないように書いた例</CodeCaption>

```dart
class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key, required this.isWatch});
  final bool isWatch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final val = ref.watch(sampleProvider);
    if (isWatch) {
      return Text(val.toString());
    } else {
      return Text('sample');
    }
  }
}
```

</div>
</div>

---

### 各プロバイダーに付与できる修飾子について: autoDispose(onDispose)

`autoDispose`を付与すると自動でメモリを解放しますが、このようなプロバイダーが解放される時にメソッドを呼び出すことができます。\
どのプロバイダーでも、初期化時に`ref.onDispose`を使用して記述します。

<div grid="~ cols-2 gap-4">

<div>

<CodeCaption>Provider.autoDispose</CodeCaption>

```dart
final sampleProvider = Provider.autoDispose<int>(
  (ref) {
    ref.onDispose(() {
      print('dispose!');
    });
    return 10;
  }
);
```

</div>
<div>

<CodeCaption>NotifierProvider.autoDispose</CodeCaption>

```dart
class SampleNotifier extends AutoDisposeNotifier<int> {
  @override
  int build() {
    ref.onDispose(() {
      print('dispose!');
    });
    return 10;
  }
}
```

</div>
</div>

<br/>

<div style="font-size: 0.7em; opacity: 0.6;">
(例: 通信のキャンセルやCloseなどを行うことが多いです。
<span style="text-decoration-line: underline; text-decoration-color: red;">
TextEditingControllerなどのController系のdisposeには使用せず、後述するFlutterHooksを使用してください
</span>。)
</div>


---

### 各プロバイダーに付与できる修飾子について: family

familyを使用することで、外部のパラメータで別々のプロバイダーを作成できるようになります。\
パラメータで同じようなプロバイダーを複製するといったイメージです。<span style="font-size: 0.8em; opacity: 0.8;">(例：IDによって別のプロバイダーとして使用するなど)</span>\
読み取るときは`ref.watch(sampleProvider(id))`のように、パラメータを渡して取得します。

<CodeCaption>family例</CodeCaption>

```dart
final sampleProvider = FutureProvider.family<int, String>(
  (ref, id) async {
    final res = await dio.get('sample_api/$id'); // idによって別の値を返すなどの処理
    return res.data.toString();
  },
);

class SampleWidget extends ConsumerWidget {
  const SampleWidget({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.watch(sampleProvider(id))); // `ref.watch(sampleProvider)`としないように注意する
  }
}
```

---

### 各プロバイダーに付与できる修飾子について: family

familyに渡すことができるパラメータはひとつだけなので、複数渡したいときはクラスとして定義して渡すか、<span style="text-decoration-line: underline; text-decoration-color: cyan;">Record</span>を使用します。\
Recordは匿名の構造体のようなものです。詳細は[公式](https://dart.dev/language/records)を参照してください。

名前付きでないRecordも当然渡せますが、名前付きで渡したほうが可読性が高まるのでおすすめです。

<CodeCaption>Recordを使用する例</CodeCaption>

```dart
final sampleProvider = Provider.family<String, ({String id, String name})>((ref, ({String id, String name}) arg) {
  return 'sample_${arg.id}_${arg.name}';
});

final sampleNotifierProvider = NotifierProvider.family<SampleNotifier, String, ({String id, String name})>(SampleNotifier.new);
class SampleNotifier extends FamilyNotifier<String, ({String id, String name})> {
  @override
  String build(({String id, String name}) arg) {
    return 'sample_${arg.id}_${arg.name}';
  }
}

// widget
Text(ref.watch(sampleProvider((id: '1', name: '2'))))
Text(ref.watch(sampleNotifierProvider((id: '1', name: '2'))))
```


---

### 各プロバイダーに付与できる修飾子について: autoDisposeとfamilyの併用

また、autoDisposeとfamilyは併用することが可能です。\
IDによって異なるプロバイダーを作成し、`ref.watch`していないIDのプロバイダーは破棄する、といったことができます。

<CodeCaption>FutureProviderの例</CodeCaption>

```dart
final sampleProvider = FutureProvider.autoDispose.family<int, String>( // 連結して記述するだけ
  (ref, id) async {
    return await sampleCalc(id);
  }
);
```

<CodeCaption>NotifierProviderの例</CodeCaption>

```dart
final sampleProvider = NotifierProvider.autoDispose.family<
  SampleNotifier,
  int,
  String
>(SampleNotifier.new);

class SampleNotifier extends AutoDisposeFamilyNotifier<int, String> { // 親クラス名はAutoDisposeが先になっている
  @override
  int build(String arg) => 0;
}
```



---

### refの使い方

プロバイダーにアクセスするための`ref`の使い方で、これまで`read`・`watch`・`invalidate`を紹介してきました。\
ほとんどの場合この３つで事足りると思いますが、他にも`ref`の使い方があるのでここで一覧で示しておきます。

<div style="font-size: 0.9em;">

- ref.read: プロバイダーの値を取得する
- ref.watch: プロバイダーの提供する値を監視して、変更があれば再構築する
- ref.invalidate: プロバイダーを再初期化する
- ref.invalidateSelf: 自分自身のプロバイダーをinvalidateする
- ref.listen: プロバイダーの提供する値を監視して、変更があれば任意の関数を実行する
- ref.listenSelf: 自分自身のプロバイダーの提供する値を監視して、変更があれば任意の関数を実行する

</div>


```dart
ref.read(sampleProvider); // or ref.read(sampleProvider.notifier).method();
ref.watch(sampleProvider);
ref.invalidate(sampleProvider);
ref.invalidateSelf(); // プロバイダー内で記述する
ref.listen(sampleProvider, (previous, next) {
  print('previous: $previous, next: $next');
});
ref.listenSelf((previous, next) { // プロバイダー内で記述する
  print('previous: $previous, next: $next');
});
```

<div style="font-size: 0.8em; text-align: right; opacity: 0.7;">ref.listenManualとref.refreshは非推奨</div>
