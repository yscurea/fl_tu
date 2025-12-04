---
layout: section
---

::title::

## はじめに

::content::

本チュートリアルではFlutterの初心者がRiverpod・FlutterHooksを使用し、
フロントエンドアプリケーションを開発できるようになることを目的とします。

<div grid="~ cols-2 gap-4">

<div>

また、以下の点を前提としていることに留意してください。

- Flutterの環境構築を行っている\
  [Flutterの公式](https://docs.flutter.dev/)などを見ながら環境構築を行ってください
- プログラミング言語の基礎的な文法を理解している\
  Dart特有の文法などは知っている必要はありません\
  ([Effective Dart](https://dart.dev/effective-dart)を読むと特有の書き方を知れます)

</div>
<div>

<div style="display: flex; justify-content: center;">
<img src="https://storage.googleapis.com/cms-storage-bucket/847ae81f5430402216fd.svg" alt="Flutter logo" width="200" />
<img src="https://storage.googleapis.com/cms-storage-bucket/780e0e64d323aad2cdd5.png" alt="Riverpod logo" width="200" />
</div>
<br/>
<div style="display: flex; justify-content: center;">
<img src="/lockup_dart_horizontal.svg" alt="Dart logo" width="200" />
</div>

</div>
</div>

<br/>

また、実際にコードを書いて<span style="text-decoration-line: underline; text-decoration-color: cyan;">どこに何を書くとどうなるかという試行錯誤をしながら学ぶ</span>ことを推奨します。

---
layout: section
---

::title::

## VSCodeの準備

::content::

<div grid="~ cols-2">

<div>

以下の拡張機能をインストールしてください。

- 必須
  - [Dart](https://marketplace.visualstudio.com/items?itemName=Dart-Code.dart-code)
  - [Flutter](https://marketplace.visualstudio.com/items?itemName=Dart-Code.flutter)
- おすすめ
  - パス入力の補完：[Path Intellisense](https://marketplace.visualstudio.com/items?itemName=christian-kohler.path-intellisense)

<div style="font-size: 14px;">

<br/>

また、複数人で管理されているコードであれば `.vscode/extensions.json`ファイルに従って推奨されている拡張機能を適宜インストールしてください。

<div style="font-size: 12px;">
Extensionsタブを開き(Ctrl+Shift+X)、「@recommended」で検索すると推奨されている拡張機能が一覧で見れます。
</div>

</div>

</div>

<div>

<br/>

<a href="https://marketplace.visualstudio.com/items?itemName=Dart-Code.dart-code"><img src="/dart_extension.png" alt="VSCodeの拡張機能" width="250" style="display: block; margin: 0 auto;"/></a>
<a href="https://marketplace.visualstudio.com/items?itemName=Dart-Code.flutter"><img src="/flutter_extension.png" alt="VSCodeの拡張機能" width="250" style="display: block; margin: 0 auto;" /></a>
<a href="https://marketplace.visualstudio.com/items?itemName=christian-kohler.path-intellisense"><img src="/path_intellisense_extension.png" alt="VSCodeの拡張機能" width="250" style="display: block; margin: 0 auto;"/></a>

<img src="/recommended_extensions.png" alt="VSCodeの拡張機能" width="300" style="display: block; margin: 0 auto;" />

</div>

</div>
