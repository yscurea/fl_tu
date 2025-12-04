---
layout: summary
---

## Widgetの基本

---
layout: section
---

### WidgetによるUI構築

Flutterでは`Widget`というクラスを使用してUIの構成要素を指定して画面を描画します。\
`Widget`というのは`Text`や`Checkbox`、`Column`や`Row`などUI構造や要素など、<span style="text-decoration-line: underline; text-decoration-color: cyan;">UIを構成するパーツ</span>を指します。\
UIの描画は、以下のように`Widget`をツリー状に配置することで、Flutterが自動で行ってくれます。

<div grid="~ cols-2 gap-4">

<div style="text-align: center;">

```mermaid {scale: 0.7}
graph TD
  MaterialApp-->Scaffold
  Scaffold-->Column
  Column-->Row
  Row-->Checkbox
  Row-->Text_1
  Column-->Text_2
```

</div>

<div>

```dart {4-17}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Column(children: [
          Row(children: [
            Checkbox(
              value: true,
              onChanged: (value) {},
            ),
            Text('sample text1'),
          ]),
          Text('sample text2'),
        ],
      )),
    );
  }
}
```

</div>
</div>

---

### Widgetを使用してアプリケーションを実行する

dart言語も他の言語と同じで、最初に`main`関数が呼び出されます。\
この`main`関数で`runApp`関数に用意されている`Widget`を渡すことで、作成した`Widget`を基にアプリケーションが実行されます。

<div grid="~ cols-2 gap-4">

<div>

<CodeCaption>main関数のサンプルコード</CodeCaption>

````md magic-move {duration: 1}
```dart
void main() {
  runApp(
    // step1: マテリアルデザインのために、まずはMaterialAppを渡す
    const MaterialApp(
      home: ...,
    ),
  );
}
```
```dart
void main() {
  runApp(
    MaterialApp(
      // step2: 各Widgetを配置してUIを構築する
      home: Scaffold( // 土台を置く
        appBar: AppBar( // アプリの上部バーを表示
          title: const Text('Sample'),
        ),
        body: const Center( // 中央に配置
          child: Text('sample'), // 「sample」という文字を表示
        ),
      ),
    );
  );
}
```
````

</div>

<div>

用意されているUIのパーツは[公式](https://docs.flutter.dev/ui/widgets)で見ることができます。\
レイアウトやMaterial ComponentsなどのUIのパーツがあり、\
便利なものも多いため活用してください。\
個別のWidgetの詳細はここでは解説しません。

<img src="/material_components.png" alt="Widgetの一覧" width="300" style="display: block; margin: 0 auto;" />



</div>
</div>


---

### StatelessWidgetでWidgetを自作する

全て`runApp`に直接記述するのは現実的でないため、自分である程度の単位に分割した`Widget`を作成していきます。\
自分で`Widget`を作成するには、基本的には`StatelessWidget`を継承して`Widget`を作成し、画面を構築していきます。\
分割して作成した`Widget`は使い回すことで、コードの重複を減らすことができます。

<div grid="~ cols-2 gap-4">

<div>

````md magic-move
```dart
// step1: StatelessWidgetを継承したクラスを定義
class MyTextWidget extends StatelessWidget {
  const MyTextWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Text('sample'); // シンプルに文字を表示するWidgetを配置
  }
}
```
```dart {8-}
class MyTextWidget extends StatelessWidget {
  const MyTextWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Text('sample');
  }
}
// step2: 別のWidgetも定義する
class SampleWidget extends StatelessWidget {
  const SampleWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Center(
        child: Placeholder(),
      ),
    );
  }
}
```
```dart {1,7,14-15}
class MyTextWidget extends StatelessWidget {
  const MyTextWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Text('sample');
  }
}
class SampleWidget extends StatelessWidget {
  const SampleWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Center(
        // step3: 自作したMyTextWidgetを渡す
        child: MyTextWidget(),
      ),
    );
  }
}
```
```dart {12-}
class SampleWidget extends StatelessWidget {
  const SampleWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Center(
        child: MyTextWidget(),
      ),
    );
  }
}
void main() {
  runApp(
    const MaterialApp(
      // step4: runAppにSampleWidgetを渡す
      home: SampleWidget(),
    ),
  );
}
```
````

</div>
<div>

左記のコードのように、用意されている`Widget`を使って`Widget`を自作し、別の`Widget`の中で使用していくことを繰り返して、最終的に一つのツリー状の画面を形成します。

</div>
</div>


---

### StatefulWidgetは使用しない

次に、画面に動的な変化を与えるようにしていきたいです。(例: 画面に表示する数字をボタンを押すことでカウントアップさせるなど)

`StatelessWidget`はその名の通り<span style="text-decoration-line: underline; text-decoration-color: cyan;">状態を持つことができない</span>ため、これだけでは画面を動的に更新することができません。\
そこで用意されているのが`StatefulWidget`です。\
`StatefulWidget`は`StatelessWidget`と違い、継承することで変数を管理して画面を動的に更新できるようになります。

<div style="display:flex;">

<div style="width:60%;">

しかし、これにはいくつも<span style="color: red;">欠点</span>があり、参考までに右に記載しておきます。

右記のような問題を解決するためにあるのが<span style="text-decoration-line: underline; text-decoration-color: cyan;">Riverpod</span>であり、\
本チュートリアルではRiverpodを使用します。\
そのため、`StatefulWidget`は存在の紹介をするだけにとどめます。

</div>
<div style="font-size: 14px; padding-left: 1em; opacity: 0.7; border: 1px solid gray;">

<div>欠点例</div>

- 状態の再利用性が低い\
  手動で親子間で変数の授受を行わなければならない
- 状態の永続化が困難\
  状態がWidgetと直接紐づいているため永続化しづらい
- 再描画効率の悪さ\
  setStateによって状態を更新すると、そのWidget全体が再描画される可能性がある
- 可読性の低下\
  Widget内部にロジックが書かれやすいため、可読性が悪くなりがちである
- ステートの解放が手動\
  disposeやinitStateを手動で行って初期化・解放する必要があり非効率
- テストが難しい\
  ロジックとUIが絡み合ってしまい、ユニットテストしづらい

</div>
</div>
