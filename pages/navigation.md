---
layout: section
---

## 画面遷移(Navigation)

---


### 画面遷移について

さて、ここまでで状態管理について学んできましたが、複数画面のあるアプリケーションを作る場合は、当然画面遷移が必要になります。\
Flutterの画面遷移について軽く学びましょう。

Flutterでは最初、単純なスタックを使った画面遷移をサポートしていました。

<div style="font-size: 0.6em; display: flex; align-items: center; gap: 10px; padding-top: 10px; padding-bottom: 10px;">

<div style="display: flex; flex-direction: column; align-items: center; border: 2px solid gray; width: 128px; border-top: none;">
<div style="opacity: 0; border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">NewPage2</div>
<div style="opacity: 0;border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">NewPage1</div>
<div style="opacity: 1;border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">BasePage</div>
</div>

<div style="font-size: 2em; display: flex; flex-direction: column; align-items: center; justify-content: center; width: 50px;">
  <div>→</div>
  <div style="font-size: 0.5em;">push</div>
</div>

<div style="display: flex; flex-direction: column; align-items: center; border: 2px solid gray; width: 128px; border-top: none;">
<div style="opacity: 0; border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">NewPage2</div>
<div style="opacity: 1;border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">NewPage1</div>
<div style="opacity: 1;border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">BasePage</div>
</div>

<div style="font-size: 2em; display: flex; flex-direction: column; align-items: center; justify-content: center; width: 50px;">
  <div>→</div>
  <div style="font-size: 0.5em;">push</div>
</div>

<div style="display: flex; flex-direction: column; align-items: center; border: 2px solid gray; width: 128px; border-top: none;">
<div style="opacity: 1; border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">NewPage2</div>
<div style="opacity: 1;border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">NewPage1</div>
<div style="opacity: 1;border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">BasePage</div>
</div>

<div style="font-size: 2em; display: flex; flex-direction: column; align-items: center; justify-content: center; width: 50px;">
  <div>→</div>
  <div style="font-size: 0.5em;">pop</div>
</div>

<div style="display: flex; flex-direction: column; align-items: center; border: 2px solid gray; width: 128px; border-top: none;">
<div style="opacity: 0; border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">NewPage2</div>
<div style="opacity: 1;border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">NewPage1</div>
<div style="opacity: 1;border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">BasePage</div>
</div>

<div style="font-size: 2em; display: flex; flex-direction: column; align-items: center; justify-content: center; width: 50px;">
  <div>→</div>
  <div style="font-size: 0.5em;">replace</div>
</div>

<div style="display: flex; flex-direction: column; align-items: center; border: 2px solid gray; width: 128px; border-top: none;">
<div style="opacity: 0; border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">NewPage1</div>
<div style="opacity: 1;border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">NewPage2</div>
<div style="opacity: 1;border: 1px solid gray; padding: 5px; width: 120px; text-align: center;">BasePage</div>
</div>

</div>

```dart
Navigator.push(context, MaterialPageRoute(builder: (context) => NewPage()));
Navigator.pop(context);
```

このようなコードでページを追加して画面遷移していました。

ですが、この単純な方法のページ遷移では様々な問題があります。\
一番の問題はディープリンクです。特定のページへ直接移動する手法がスタックの遷移では難しかったのです。

そこで改良されたものが<span style="text-decoration-line: underline; text-decoration-color: cyan;">Router(Navigator2.0)</span>です。\
<span style="font-size: 0.8em; opacity: 0.8;">ちなみに、この単純なスタックによる画面遷移についてはNavigator(Navigator1.0)と呼ばれ、現在でも使用でき、Routerと併用できます。</span>

---

### Navigator 2.0

しかし、改良版であるRouterは、そのまま使うには複雑すぎてNavigatorのように簡単に扱えないです。😭

<div style="display: flex;">

<div style="width: 38%;">

[右図](https://qiita.com/vsuine/items/9cf7c2dc9f94b16d85ae)には、Navigator2.0で実装するメソッドの流れが示されているのですが、すぐに理解できる人は少ないでしょう。

この複雑さを隠蔽してくれるパッケージが作成されています。😎\
メジャーなのは以下の２つです。

- [go_router](https://pub.dev/packages/go_router): 公式で使用が推奨されている
- [auto_route](https://pub.dev/packages/auto_route)

<span style="font-size: 0.8em; opacity: 0.8;">しかし、より複雑な制御をする時はこのようなパッケージではできないこともあります。いずれRouterを理解する必要が出てくるかもしれません。少し詳しく書かれてる[記事](https://qiita.com/vsuine/items/9cf7c2dc9f94b16d85ae)を載せておきます。</span>


</div>

<div>

```mermaid {scale: 0.3}
sequenceDiagram
    participant OS
    participant BackButtonDispatcher
    participant RouteInformationProvider
    participant RouteInformationParser
    participant RouterDelegate
    participant Router
    participant AppState
    opt アプリ起動、URL入力、ブラウザの「戻る」「進む」押下
        OS->>RouteInformationProvider: アプリ起動、URL入力通知
        RouteInformationProvider->>RouteInformationParser: RouteInformationを渡す
        RouteInformationParser->>RouteInformationParser: parseRouteInformation でパス解析
        RouteInformationParser-->>RouterDelegate: 解析して得たユーザー定義クラスを渡す
        RouterDelegate-->>AppState: 得たクラスから setNewRoutePath で状態更新
    end
    opt 戻るボタン押下
        OS->>BackButtonDispatcher: 戻るボタン押下通知
        BackButtonDispatcher->>RouterDelegate: 戻るボタン押下通知
        RouterDelegate->>RouterDelegate: popRoute
        RouterDelegate->>AppState: 状態更新
    end
    AppState->>Router: 状態更新通知
    Router->>RouterDelegate: 経路更新通知
    RouterDelegate->>RouterDelegate: currentConfiguration で現在の状態を解析
    RouterDelegate->>Router: 現在の状態から rebuild
    RouterDelegate->>RouterDelegate: restoreRouteInformation で RouteInformation 復元
    RouterDelegate->>RouteInformationParser: 復元したパスを渡す
    RouteInformationParser->>RouteInformationProvider: 受け取ったパスを使ってルート更新依頼
    RouteInformationProvider->>OS: ルート更新依頼
```

</div>
</div>

---

### go_routerの使用例

go_routerでは、先にどのようなページ遷移があるかを事前に記述してから、その遷移先を指定することで画面遷移を行います。\
[公式のコード例](https://pub.dev/packages/go_router/example)のままですが、以下のようになります。例を見つつ実装してみましょう。


````md magic-move
```dart
// step1: まずは画面を用意する
class HomeScreen extends StatelessWidget {
  ...
}
class DetailsScreen extends StatelessWidget {
  ...
}
```
```dart
class HomeScreen extends StatelessWidget { ... }
class DetailsScreen extends StatelessWidget { ... }
// step2: ページの構成を記述する
final GoRouter _router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const HomeScreen();
      },
      routes: <RouteBase>[
        GoRoute(
          path: 'details',
          builder: (BuildContext context, GoRouterState state) {
            return const DetailsScreen();
          },
        ),
      ],
    ),
  ],
);
```
```dart
// step3: MaterialAppをMaterialApp.routerにして、routerConfigに渡す
class HomeScreen extends StatelessWidget { ... }
class DetailsScreen extends StatelessWidget { ... }
final GoRouter _router = GoRouter(...)

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
    );
  }
}
void main() => runApp(const MyApp());
```
```dart
// step4: context.goで画面遷移するコードを記述する
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home Screen')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => context.go('/details'),
          child: const Text('Go to the Details screen'),
        ),
      ),
    );
  }
}
```
````
