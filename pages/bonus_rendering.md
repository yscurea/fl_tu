---
layout: summary
---

## 描画の仕組み

---
layout: section
---

### 具体的な描画の仕組み

これまで使ってきた`Widget`は画面の設定を行っているものであり、実は描画を行っているのは`Widget`ではありません。\
結論を言えば、<span style="text-decoration-line: underline; text-decoration-color: cyan;">`Widget`に対応する`Element`が`RenderObject`に命令して描画しています。</span>\
Flutterには`Widget`ツリー以外に`Element`ツリーと`RenderObject`ツリーが存在しており、それぞれ以下のような関係です。

- `Widget`ツリーはあくまでUIを構築するための設定を持つ程度であり、その設定に対応するように`Element`ツリーが存在する
- `Element`ツリーは`Widget`ツリーと1対1に対応しており、`Widget`ツリーの設定を反映した状態になる\
  実際の状態(変数)を`StateObject`として持つ
- `RenderObject`ツリーは`Element`によって生成され、画面への描画を担当する\
  これは`Element`と1対1に対応しているわけではない

<br/>

<div grid="~ cols-3 gap-6">

<div>

<CodeCaption>Widgetツリー: ただの設定</CodeCaption>

```mermaid
graph
  WidgetA-->WidgetB
  WidgetA-->WidgetC
  WidgetB-->WidgetD
  WidgetB-->WidgetE
  WidgetC-->WidgetF
  WidgetC-->WidgetG
```
</div>

<div>

<CodeCaption>Elementツリー: 実際に状態管理と描画命令を行う</CodeCaption>

```mermaid
graph
  ElementA-->ElementB
  ElementA-->ElementC
  ElementB-->ElementD
  ElementB-->ElementE
  ElementC-->ElementF
  ElementC-->ElementG
```

</div>

<div>

<CodeCaption>RenderObjectツリー: 実際に描画処理を実行する</CodeCaption>

```mermaid
graph
  RenderObjectA-->RenderObjectB
  RenderObjectA-->RenderObjectC
  RenderObjectB-->RenderObjectD
  RenderObjectD-->RenderObjectI
  RenderObjectI-->RenderObjectJ
  RenderObjectB-->RenderObjectE
  RenderObjectC-->RenderObjectF
  RenderObjectC-->RenderObjectG
  RenderObjectG-->RenderObjectH
```

</div>
</div>

---

### 具体的な描画の仕組み

前述した通り`Widget`は所詮設定を持つ程度であるため、実は`Widget`そのものの再構築はたいしたコストになりません。\
一番コストになるのは`Element`の再構築です。

これは`Element`が実際に状態を管理していたり、`Widget`や`RenderObject`も管理していたりと、\
様々な役割を持つオブジェクトであるためです。

つまり、パフォーマンスの最適化のためには<span style="text-decoration-line: underline; text-decoration-color: cyan;">`Element`の再構築を最小限に抑える</span>ことが重要となります。

以下は更新時の挙動です。これを念頭に置いて、次頁でパフォーマンス改善方法の意味を考えましょう。

1. `Element`は`StateObject`に変化があるとdirtyとしてマークする
2. マークされた箇所は次フレームで`Widget`の`build`を呼び出し、`Widget`ツリーを再構築する
3. 最新の`Widget`ツリーのそれぞれの`Widget`で、**位置・runtimeType・keyを比較**して、同一のものかどうかを判断する
4. 同一であれば対応する`Element`は使いまわし、異なれば新しい`Element`を生成する\
  (`Element`が新しくなったとき、`RenderObject`も新しく生成される)

---

### 具体的な描画の仕組み: パフォーマンスについて考える

Elementツリーの再構築を抑えるためには、以下のことを行います。

- そもそもdirtyとしてマークされないようにする\
  <span style="font-size: 0.8em;">Consumerやクラス分割で`ref`の範囲を狭めることで、必要最低限のdirtyマークで済む\
  selectを使って監視する値を絞り、dirtyマークされる条件を減らす</span>
- マークされたときに、比較対象を減らす\
  <span style="font-size: 0.8em;">constをつけるとWidgetの比較がそれより下のWidgetでは行われなくなる</span>
- 頻繁な`Widget`ツリーの再構築を減らす\
  <span style="font-size: 0.8em;">ifによる条件分岐でWidgetを構築すると、条件に当てはまるときと当てはまらないときで`Element`も再生成される\
  これを防ぐために`Visibility`などを使用してツリー構造の変更を減らす\
  非表示な状態がほとんどの場合は、`Visibility`を使用するよりも`if`を使用して、そもそも`Element`を構築しないほうが良いこともある</span>
- `Key`を適切に使用して、`Widget`の同一性を明確にする\
  <span style="font-size: 0.8em;">`Key`が違えば別の`Widget`として扱われて`Element`を再構築する必要が出てくるため、基本は`Key`をつけない</span>

`Element`の再構築を抑えるという視点で実装すると、他にも方法があるかもしれません。\
より良いパフォーマンスのためには`Element`(と`RenderObject`)を意識してみると良いでしょう。
