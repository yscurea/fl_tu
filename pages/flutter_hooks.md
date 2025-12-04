---
layout: summary
---

## Flutter Hooks

---
layout: section
---


### FlutterHooksによる状態管理

これまで紹介したRiverpodのプロバイダーではグローバルに定義されているため、基本的に`Widget`全体で共有されます。\
[FlutterHooks](https://pub.dev/packages/flutter_hooks)では特定の`Widget`の内部だけで管理できる変数の定義を`use~~`で行うことができます。\
`StatelessWidget`ではなく、<span style="text-decoration-line: underline; text-decoration-color: cyan;">`HookWidget`を継承する</span>ことで使用できるようになります。

<div style="display: flex;">

<div style="width: 52%">

<CodeCaption>Hooksの使用例</CodeCaption>

```dart
class SampleWidget extends HookWidget {
  const SampleWidget({super.key});
  Widget build(BuildContext context) {
    final isEnabledField = useState<bool>(false);
    return Column(children: [
      TextButton(
        child: Text('toggle'),
        onPressed: () {
          isEnabledField.value = !isEnabledField.value // 更新
        },
      ),
      TextField(
        enabled: isEnabledField.value, // 参照
      ),
    ])
  }
}
```

</div>

<div style="padding-left: 10px;">

<CodeCaption>refと一緒に使う例: HookConsumerWidgetを継承する</CodeCaption>

```dart
class SampleWidget extends HookConsumerWidget {
  const SampleWidget({super.key});

  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(sampleProvider);
    final isSample = useState<bool>(true);
    return Text(isSample.value ? 'sample' : 'foobar');
  }
}
```

<div style="font-size: 0.8em; opacity: 0.5; padding-top: 16px; text-align: right;">

HooksはReactを使ったことがある人にとっては馴染み深いかもしれません。

</div>

</div>
</div>

---

### FlutterHooksの使いどころ

わざわざHooksを使用しなくても全部プロバイダーで管理すればと思うかもしれませんが、\
Riverpodはあくまで<span style="text-decoration-line: underline; text-decoration-color: cyan;">`Widget`間の共通の状態を管理するために設計されています</span>。\
画面ひとつで完結してロジックも持たないような状態までプロバイダーで管理しようとすると、グローバルに定義しなければならない縛りがある以上、管理が複雑になっていきます。\
さらに、別の`Widget`から状態を変更されると困るのであれば、管理がより一層厳しくなります。
<span style="font-size: 0.8em; opacity: 0.8;">\
例えば、とあるパスワード入力欄でパスワードの表示・非表示の切り替えや、`TextEditingController`などのController系、アニメーションの制御など、どうやっても1画面で完結するような状態の管理はRiverpodには向いていません。\
</span>

もちろん、何でもかんでもHooksで記述するのも、それはそれで管理が難しくなるので控えましょう。\
どちらを積極的に使用するか（しないか）は、各プロジェクトの方針に従うようにしてください。

また、Hooksには単純に変数の管理のために使用する`useState`の他に、`useEffect`や`useMemoized`などが存在します。\
全てのuse系は紹介できませんので、詳細は[FlutterHooksの公式](https://pub.dev/packages/flutter_hooks#existing-hooks)を参照してください。

ここでは頻繁に見かける<span style="text-decoration-line: underline; text-decoration-color: cyan;">`useState`</span>・<span style="text-decoration-line: underline; text-decoration-color: cyan;">`useMemoized`</span>・<span style="text-decoration-line: underline; text-decoration-color: cyan;">`useTextEditingController`</span>・<span style="text-decoration-line: underline; text-decoration-color: cyan;">`useEffect`</span>を紹介していきます。

---

### FlutterHooks: useState

`useState`は`HookWidget`で使用できる最も単純な状態管理方法です。\
参照も更新も`.value`をつけるだけでいつもの記述方法で行うことができます。

```dart
class SampleWidget extends HookWidget {
  const SampleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isSample = useState<bool>(true); // build内でuseState
    return TextButton(
      // .valueで値を取り出す
      child: Text(isSample.value ? 'sample' : 'foobar'),
      onPressed: () {
        // .valueに対して代入することで状態が更新され、Widgetが再描画される
        isSample.value = !isSample.value;
      },
    );
  }
}
```

簡単ですね😊


---

### FlutterHooks: useMemoized

`useMemoized`は値をキャッシュして、何度も同じ計算をすることを防ぐことができます。\
アルゴリズムをかじったことがある人は聞き覚えがあるかもしれませんが、いわゆる<span style="text-decoration-line: underline; text-decoration-color: cyan;">メモ化</span>です。\
第一引数に関数、第二引数に一時保持するためのKeyを渡します。Keyが変われば再計算されます。\
第二引数に`const []`のようなものを渡すと2度と再計算されません。

```dart
class SampleWidget extends HookWidget {
  const SampleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final expensiveCalculation = useMemoized(() => expensiveCalculation(), const []);
    return Text(expensiveCalculation.toString());
  }
}
```

使用している画面そのものが破棄されるとメモ化された値も破棄されるので、アプリで<span style="text-decoration-line: underline; text-decoration-color: red;">永続化されるわけではない</span>ことに注意してください。

`FromState`の`GlobalKey`を作成するなどにも使用されており、汎用性は高いです。
```dart
final formKey = useMemoized(GlobalKey<FormState>.new, const []);
```

---

### FlutterHooks: Controller

`TextEditingController`などが代表する、Flutterで出てくるController系は\
`StatefulWidget`で使用することを前提としているため、`StatelessWidget`では基本的に使用できません。\
そこで、`HookWidget`を使用することでControllerを`StatefulWidget`なしで定義・使用できるようになります。

```dart
class SampleWidget extends HookWidget {
  const SampleWidget({super.key});

  Widget build(BuildContext context) {
    final editingController = useTextEditingController(); // 他のControllerも同じような書き方
    return TextField(
      controller: editingController,
    );
  }
}
```

<span style="text-decoration-line: underline; text-decoration-color: cyan;">Controllerは`Widget`と同じライフサイクルであるべき</span>であるため、`HookWidget`を使用することを強く推奨します。\
HooksはWidgetと同じライフサイクルで管理してくれるため最適です。

<div style="font-size: 0.9em; opacity: 0.9;">

<span style="text-decoration-line: underline; text-decoration-color: red;">RiverpodではControllerを管理しない</span>ようにしてください。\
Widgetとは異なるライフサイクルで管理しているため、`dispose()`忘れなどで最悪メモリリークなどを発生させる可能性があります。

</div>


---

### FlutterHooks: use**Controllerを自作する

既存のController以外にも、パッケージなどで定義されているControllerもあるでしょう。\
これらについても自分で`use`を使用して`use~~Controller`を定義できます。

```dart
SampleController useSampleController() {
  return use(const _SampleController());
}

class _SampleController extends Hook<SampleController> {
  const _SampleController();
  @override
  _SampleController createState() => _SampleControllerState();
}
class _SampleControllerState extends HookState<SampleController, _SampleController> {
  final SampleController _controller = SampleController();
  @override
  SampleController build(BuildContext context) {
    return _controller;
  }
  @override
  void dispose() {
    super.dispose();
  }
}
```

---

### FlutterHooks: useEffect

`useEffect`は他とは少し違って、`Widget`のライフサイクルに合わせて任意の処理を実行させることができるものです。

第二引数に与えるKeyが変わる時に実行されるというのは`useMemoized`と同じですね。

<div grid="~ cols-2 gap-4">

<div>

<CodeCaption>useEffectの内容</CodeCaption>

```dart
useEffect(
  () {
    // 与えるKeyが変わる時に実行される処理を記述
    return () {
      // Widgetが破棄される時に実行される処理
    };
  },
  [ /*任意の値*/ ],
);
```

</div>

<div>

<CodeCaption>使用例</CodeCaption>

```dart
// アニメーションコントローラー用のHooks
final animationController = useAnimationController(
  duration: const Duration(seconds: 1),
);

useEffect(
  () {
    // 初回だけアニメーションさせる
    animationController.forward();
    return null;
  },
  const [],
);
```

</div>
</div>

---

### Riverpodで管理している状態をFlutterHooksと連携する

では、ここまでの内容を踏まえて、ひとつの例を記述してみます。\
プロバイダーで入力値を保持しながら、それが別のところから更新されたときにもControllerの値を同期させるという状況を考えてみます。
もし以下のコードがスラスラと読めるのであれば、状態管理にも十分慣れている証拠でしょう。👏

```dart {all|2|3|4,5,12-14|6-11|15-18|all}
Widget build(BuildContext context, WidgetRef ref) {
  final controller = useTextEditingController(); // step1: コントローラーを作成
  final currentState = ref.watch(sampleProvider); // step2: プロバイダーの値を監視
  useEffect(
    () {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) { // step4: フレーム描画後にcontrollerの値をプロバイダーの値と一致させる
        if (controller.text != currentState) { // 遅延実行なので、ここで必ずしも違うわけではないため再度チェック
          controller.text = currentState;
        }
      });
      return null;
    },
    [controller.text != currentState], // step3: プロバイダーの値が変わり、controller.textの値と異なる場合に実行
  );
  return TextField(
    controller: controller,
    onChanged: ref.read(sampleProvider.notifier).updateState, // step5: 入力値に従ってプロバイダーの値を更新するTextFieldを定義
  );
}
```
