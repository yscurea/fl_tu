---
layout: summary
---

## Flutter + Riverpod + Hooks のアーキテクチャを考える

---
layout: section_lr
---

::title::

### Riverpodで扱うProviderとWidget (UI) の関係

::left::

```dart
@immutable
class Sample {
  const Sample({this.field = ''});
  final String field;
  Sample copyWith({final String? field}) {
    return Sample(field: field ?? this.field);
  }
}
final sampleProvider = NotifierProvider(() => SampleNotifier());
class SampleNotifier extends Notifier<Sample> {
  @override
  Sample build() => Sample();
  void updateField(String newValue) {
    state = state.copyWith(field: newValue);
  }
}
class SampleWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton(
      child: ref.watch(sampleProvider).field,
      onPressed: () {
        ref.read(sampleProvider.notifier).updateField('sample');
      },
    );
  }
}
```

::right::

```mermaid
flowchart
    subgraph Widget[Widget]
        W[Widget]
    end
  subgraph Notifier[Provider]
    N[Notifier<SampleState>]
    subgraph State[State]
      S[SampleState]
    end
  end
  W -- "ref.read(provider.notifier).method()" --> N
  N -- "state = ..." --> S
  S -- "値の変化をwatch" --> W
    classDef widget fill:#fdf6e3,stroke:#657b83,color:#073642
    classDef notifier fill:#e0f7fa,stroke:#006064,color:#004d40
    classDef state fill:#e8f5e9,stroke:#2e7d32,color:#1b5e20
    class W widget
    class N notifier
    class S state
```

---
layout: section_lr
---

::title::

### Flutter + Riverpod + Hooks のアーキテクチャを考える

::left::

基本はクリーンアーキテクチャを採用しつつ、MVVM的な考え、MVC的な考えを取り入れたもの

::right::

<Transform :scale=0.91>

```mermaid
flowchart TB
    subgraph Presentation["Presentation Layer"]
        UI[Widgets]
        NOTI[Notifier]
        CTRL[Controller]
    end
    subgraph Application["Application Layer"]
        QRY[Queries]
        CMD[Commands]
        DTO[DTOs]
    end
    subgraph Domain["Domain Layer"]
        REPOI[Repository Interfaces]
        DOMSVC[Domain Services]
        MODEL[Entities / Value Objects]
    end
    subgraph Infrastructure["Infrastructure Layer"]
        REPO[Repository Impl]
        SVC[Domain Service Impl]
        API[API Clients]
        EXT[External Services]
        DB[(Database)]
    end
    UI --> NOTI
    UI --> CTRL
    CTRL --> NOTI
    NOTI --> QRY
    CTRL --> CMD
    QRY --> REPOI
    CMD --> DOMSVC
    CMD --> REPOI
    REPOI --> REPO
    DOMSVC --> SVC
    REPO --> API
    REPO --> DB
    REPO --> EXT
    SVC --> API
    SVC --> EXT
    classDef pres fill:#fdf6e3,stroke:#657b83,color:#073642
    classDef app fill:#e0f7fa,stroke:#006064,color:#004d40
    classDef dom fill:#e8f5e9,stroke:#2e7d32,color:#1b5e20
    classDef infra fill:#f3e5f5,stroke:#6a1b9a,color:#4a148c
    class UI,NOTI,CTRL pres
    class QRY,CMD,DTO app
    class MODEL,DOMSVC,REPOI dom
    class REPO,API,DB,EXT,SVC infra
```

</Transform>

---
layout: section_lr
---

::title::

### ファイル構成

::content::

::left::

```txt
lib/src/
|-- presentation/
|   |-- widget/
|   |-- theme/
|   |-- notifier/
|   |-- state/
|   |-- navigation/
|   |-- i18n/
|   |-- controller/
|-- application/
|   |-- use_case/
|   |   |-- command/
|   |   |-- query/
|   |-- dto/
|   |   |-- input/
|   |   |-- output/
|-- domain/
|   |-- model/
|   |-- repository/
|   |-- service/
|-- infrastructure/
|   |-- repository/
|   |-- service/
```

::right::

<Transform :scale=0.91>

```mermaid
flowchart TB
    subgraph Presentation["Presentation Layer"]
        UI[Widgets]
        NOTI[Notifier]
        CTRL[Controller]
    end
    subgraph Application["Application Layer"]
        QRY[Queries]
        CMD[Commands]
        DTO[DTOs]
    end
    subgraph Domain["Domain Layer"]
        REPOI[Repository Interfaces]
        DOMSVC[Domain Services]
        MODEL[Entities / Value Objects]
    end
    subgraph Infrastructure["Infrastructure Layer"]
        REPO[Repository Impl]
        SVC[Domain Service Impl]
        API[API Clients]
        EXT[External Services]
        DB[(Database)]
    end
    UI --> NOTI
    UI --> CTRL
    CTRL --> NOTI
    NOTI --> QRY
    CTRL --> CMD
    QRY --> REPOI
    CMD --> DOMSVC
    CMD --> REPOI
    REPOI --> REPO
    DOMSVC --> SVC
    REPO --> API
    REPO --> DB
    REPO --> EXT
    SVC --> API
    SVC --> EXT
    classDef pres fill:#fdf6e3,stroke:#657b83,color:#073642
    classDef app fill:#e0f7fa,stroke:#006064,color:#004d40
    classDef dom fill:#e8f5e9,stroke:#2e7d32,color:#1b5e20
    classDef infra fill:#f3e5f5,stroke:#6a1b9a,color:#4a148c
    class UI,NOTI,CTRL pres
    class QRY,CMD,DTO app
    class MODEL,DOMSVC,REPOI dom
    class REPO,API,DB,EXT,SVC infra
```

</Transform>

---
layout: section
---

::title::

### Flutter+Riverpodで実装するときに遭遇する問題

::content::

- ひとつのNotifierで状態を管理しようとすると、他で取り回しがしづらくなる
  - (大きな状態管理をしているとselectしないと再描画判定範囲が肥大化する)
- 画面/UI状態・UIロジック・エラーハンドリングなど、処理が1つのNotifierに集中しがち
- Hookとの重複管理: ごく小規模な状態管理までNotifierで定義することになり複雑化
- ドメインロジックがNotifierに漏れやすくなる

---
layout: section_lr
---

::title::

#### 課題: ひとつのNotifierで状態を管理しようとすると、他で取り回しがしづらくなる

::left::

単純に分割するのが効果的\
分割前

```dart
@immutable
class AppUiState {
  const AppUiState({
    this.count = 0,
    this.isLoading = false,
    this.message = '',
    this.error,
  });
  final int count;
  final bool isLoading;
  final String message;
  final Object? error;
  AppUiState copyWith() {...};
}
class AppViewModel extends AutoDisposeNotifier<AppUiState> {
  @override
  AppUiState build() => const AppUiState();
  void increment() { ... }
  Future<void> submit() async { ... }
}
final appViewModelProvider = NotifierProvider.autoDispose(AppViewModel.new);
```

::right::

<br />

分割後

```dart
@immutable
class CounterState {
  const CounterState({this.count = 0, this.isLoading = false});
  final int count;
  final bool isLoading;
  CounterState copyWith({int? count, bool? isLoading}) =>
      CounterState(count: count ?? this.count, isLoading: isLoading ?? this.isLoading);
}
class CounterNotifier extends Notifier<CounterState> {
  @override
  CounterState build() => const CounterState();
  void setLoading(bool value) {...}
  void increment() {...}
  void reset() {...}
}
final counterStateProvider =
  NotifierProvider.autoDispose(CounterNotifier.new);
// その他messageなどを別に定義
```

---
layout: section_lr
---

::title::

##### 解決法: 1つのNotifierが管理する状態を分割する

::left::

他で同じ部品を扱うときにそのまま使えるため、\
UIでriverpodを使ったコンポーネントを作成できる

また、`autoDispose`によって`ref.watch`されなくなったものが解放されるので分割されていると余計なメモリを食わないようにもできる

```dart
@immutable
class CounterState {
  const CounterState({
    this.count = 0,
  });
  final int count;
  CounterState copyWith({int? count}) {...}
}
class CounterNotifier extends Notifier<CounterState> {
  @override
  CounterState build() => const CounterState();
  void increment() {...}
  void reset() {...}
}
final counterStateProvider = NotifierProvider.autoDispose(
  CounterNotifier.new,
);
```

::right::

**同じように状態を保持したいけど他のとは完全に別物として状態を保持したい**、という場合は2点どちらかを使う

- その部品用のIDなどをキーにしたfamily providerとして定義する
- 以下のようにProviderScopeとoverrideWithを使用して独立させる

```dart
// something widget class
return ProviderScope(
  overrides: [
    // 完全に独立させたいものをoverrideすることで
    // それ以下のwidgetで取得できるWidgetRefからは
    // overrideされたものにしかアクセスできなくなる
    sampleProvider.overrideWithValue(sampleValue)
  ],
  child: SampleWidget(),
);
```
---
layout: section_lr
---

::title::

##### 解決法: ひとつのNotifierで状態を管理しようとすると、他で取り回しがしづらくなる

::left::

非同期処理が絡む状態を管理するとき\
`isLoading`などを自前で用意して管理することもできますが、AsyncNotifierを使用することを推奨

```dart
final counterStateAsyncProvider = AsyncNotifierProvider.autoDispose(
  CounterNotifier.new,
);
class CounterNotifier extends AsyncNotifier<CounterState> {
  @override
  Future<CounterState> build() {...}
  Future<void> increment() async {
    await Future<void>.delay(duration: Duration(seconds: 1));
    state = AsyncLoading();
  }
}
```

::right::

参照するときはswitchによる分岐で、各状態のときの見た目を決められる

```dart
return SizedBox(
  child: switch(ref.watch(counterStateAsyncProvider)) {
    AsyncLoading() => ...,
    AsyncData(value :final syncData) => ...,
    AsyncError(:final error) => ...,
  }
);
```

<br/>
<br/>

<div style="color: gray">
AsyncValueは単純な3状態ではなく、読み込み中かつ直前に保持していた値を持つ状態や、エラーかつ直前に保持していた値を持つ状態など、非同期処理におけるあらゆる状態を管理するために設計されている

前回の状態を保持しつつリフレッシュや破棄してリフレッシュなどもできる
`ref.invalidate(asyncProvider);`\
`ref.invalidate(asyncProvider, asReload: true);`

</div>


---
layout: section_lr
---

::title::

#### 課題: 処理が1つのNotifierに集中しがち

::left::

Notifierに多くの処理を書いてしまうことで肥大化してしまう
  - 自分の状態を更新するような処理
  - モデルの操作
  - エラーハンドリング

処理が多岐にわたってしまい責務が曖昧になっていく

::right::

```dart
final appNotifierProvider = NotifierProvider<AppNotifier, AppState>(
  AppNotifier.new,
);
class AppNotifier extends Notifier<AppState> {
  @override
  AppState build() => const AppState();
  void setInput(String value) { ... }
  void toggleTheme() { ... }
  bool validate() { ... }
  void addItem() { ... }
  void removeItemAt(int index) { ... }
  Future<void> loadItemsFromApi() async {
    try {
      ...
    } catch (e) {
      ...
    } finally {
      ...
    }
  }
  Future<void> saveItemsToApi() async { ... }
  void clearError() { ... }
  bool _shouldNavigate = false;
  bool get shouldNavigate => _shouldNavigate;
  void proceedIfValid() { ... }
}
```


---
layout: section_lr
---

::title::

##### 解決法1: Notifierを責務で分割する

::left::

以下２つに分割

状態を保持し、それを変更するだけのNotifier\
状態を見てドメインロジックを実行するためのNotifier(Controller)

```dart
class AppStateNotifier extends Notifier<AppState> {
  @override
  AppState build() => const AppState();
  void setInput(String value) { ... }
  void setTheme(bool isDark) { ... }
  void setLoading(bool value) { ... }
  void setError(Object? error) { ... }
  void setItems(List<String> newItems) { ... }
}
final appStateProvider = NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);
```

::right::

```dart
class AppController extends Notifier<void> {
  @override
  void build() {}
  Future<void> loadItemsFromApi(Future<List<String>> Function() fetch) async {
    try {
      ...
    } catch (e) {
      ...
    } finally {
      ...
    }
  }
  Future<void> saveItemsToApi(Future<void> Function(List<String>) save) async {
    try {
      ...
    } catch (e) {
      ...
    } finally {
      ...
    }
  }
}
final appControllerProvider = NotifierProvider<AppController, void>(
  AppController.new,
);
```

---
layout: section_lr
---

::title::

##### 解決法2: アプリケーション層を使う

::left::

- ユースケースを定義して、アプリケーションのサービスをまとめる
- ユースケースでtry catchをしてEitherとして返すようにすることで
  Notifierでtry catchするのではなく返ってくる型による分岐で


::right::
