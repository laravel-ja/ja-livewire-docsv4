Livewire v4は、可能な限り後方互換性を維持しながら、いくつかの改善と最適化を導入しています。このガイドでは、Livewire v3からv4へのアップグレードを支援します。

> [!tip] スムーズなアップグレードパス
> ほとんどのアプリケーションは、最小限の変更でv4にアップグレードできます。破壊的変更は主に設定の更新とメソッドシグネチャの変更であり、高度な使い方にのみ影響します。
>
> 時間を節約したい場合は、[Laravel Shift](https://laravelshift.com)を使用してアプリケーションのアップグレードを自動化できます。

## インストール

`composer.json`を更新してLivewire v4を要求します。

```bash
composer require livewire/livewire:^4.0
```

更新後、アプリケーションのキャッシュをクリアします。

```bash
php artisan optimize:clear
```

> [!info] GitHubですべての変更を確認
> v3とv4のすべてのコード変更の完全な概要については、GitHubで完全な差分を確認できます：[3.xとmainを比較 →](https://github.com/livewire/livewire/compare/3.x...main)

## v4.0からv4.1へのアップグレード

### `wire:model`修飾子の動作変更

`.blur`や`.change`などの修飾子が、ネットワークのタイミングだけでなく、クライアント側の状態を同期するタイミングも制御するようになりました。これらの修飾子を使用していて以前の動作が必要な場合は、前に`.live`を追加してください（例：`wire:model.live.blur`）。

[詳細を下記で確認 →](#wiremodel-modifiers-now-control-client-side-sync-timing)

---

以下の変更は、v3からv4へアップグレードするときに適用されます。

## 影響度の高い変更

これらの変更はアプリケーションに影響を与える可能性が最も高いため、注意深く確認してください。

### 設定ファイルの更新

Livewireは、いくつかの設定キーの名前を変更したり、再構成したり、新しいデフォルト値を設定したりしています。`config/livewire.php`ファイルを更新してください。

> [!tip] 完全な設定ファイルを確認
> 参考として、GitHubで完全なv4設定ファイルを確認できます：[livewire.php →](https://github.com/livewire/livewire/blob/main/config/livewire.php)

#### 名前を変更した設定キー

**レイアウト設定：**
```php
// Before (v3)
'layout' => 'components.layouts.app',

// After (v4)
'component_layout' => 'layouts::app',
```

レイアウトはデフォルトで`layouts::`名前空間を使用するようになり、`resources/views/layouts/app.blade.php`を指します。

**プレースホルダ設定：**
```php
// Before (v3)
'lazy_placeholder' => 'livewire.placeholder',

// After (v4)
'component_placeholder' => 'livewire.placeholder',
```

#### 変更したデフォルト

**スマートなwire:keyの動作：**
```php
// 現在は true がデフォルト（v3 では false だった）
'smart_wire_keys' => true,
```

これは、深くネストしたコンポーネントでのwire:keyの問題を防ぐのに役立ちます。注意：ループ内では引き続き`wire:key`を手作業で追加する必要があります。この設定でその要件がなくなるわけではありません。

[wire:keyの詳細はこちら →](/docs/4.x/nesting#rendering-children-in-a-loop)

#### 新しい設定オプション

**コンポーネントの場所：**
```php
'component_locations' => [
    resource_path('views/components'),
    resource_path('views/livewire'),
],
```

Livewireが単一ファイルおよびマルチファイル（ビューベース）コンポーネントを検索する場所を定義します。

**コンポーネントの名前空間：**
```php
'component_namespaces' => [
    'layouts' => resource_path('views/layouts'),
    'pages' => resource_path('views/pages'),
],
```

ビューベースのコンポーネントを整理するためのカスタム名前空間を作成します（例：`<livewire:pages::dashboard />`）。

**makeコマンドのデフォルト：**
```php
'make_command' => [
    'type' => 'sfc',  // Options: 'sfc', 'mfc', or 'class'
    'emoji' => true,   // ⚡ 絵文字プレフィックスを使用するかどうか
],
```

デフォルトのコンポーネント形式と絵文字の使用を設定します。v3の動作に合わせるには、`type`を`'class'`に設定します。

**CSPセーフモード：**
```php
'csp_safe' => false,
```

`unsafe-eval`違反を避けるためにContent Security Policyモードを有効にします。有効にすると、Livewireは[Alpine CSPビルド](https://alpinejs.dev/advanced/csp)を使用します。注意：このモードでは、`wire:click="addToCart($event.detail.productId)"`のようなディレクティブ内の複雑なJavaScript式や、`window.location`のようなグローバル参照を制限します。

### ルーティングの変更

フルページコンポーネントでは、推奨するルーティング方法が変わりました。

```php
// 以前（v3） - まだ動作するが推奨されない
Route::get('/dashboard', Dashboard::class);

// After (v4) - recommended for all component types
Route::livewire('/dashboard', Dashboard::class);

// For view-based components, you can use the component name
Route::livewire('/dashboard', 'pages::dashboard');
```

`Route::livewire()`の使用が推奨される方法になり、単一ファイルおよびマルチファイルコンポーネントがフルページコンポーネントとして正しく動作するために必要です。

[ルーティングの詳細はこちら →](/docs/4.x/components#page-components)

### `wire:model`がデフォルトで子イベントを無視するようになりました

v3では、`wire:model`は子要素からバブルアップしたinput/changeイベントに応答していました。これにより、フォーム入力を含むコンテナ要素（モーダルやアコーディオンなど）で`wire:model`を使用すると予期しない動作が発生しました。内部の入力をクリアするとイベントがバブルアップし、モーダルが閉じてしまう可能性がありました。

v4では、`wire:model`は要素自体から直接発生したイベントのみをリッスンします（`.self`修飾子の動作と同等）。

子要素からのイベントキャプチャに依存するコードがある場合は、`.deep`修飾子を追加してください。

```blade
<!-- Before (v3) - listened to child events by default -->
<div wire:model="value">
    <input type="text">
</div>

<!-- 以降（v4） - 古い動作を復元するには .deep を追加-->
<div wire:model.deep="value">
    <input type="text">
</div>
```

> [!tip] ほとんどのアプリでは変更不要
> この変更は、コンテナ要素に対する`wire:model`の非標準的な使用に主に影響します。標準的なフォーム入力バインディング（input、select、textarea）は影響を受けません。

### `wire:navigate:scroll`を使用する

v3で`wire:navigate`リクエスト間でスクロール可能なコンテナのスクロール位置を保持するために`wire:scroll`を使用していた場合は、v4では代わりに`wire:navigate:scroll`を使用する必要があります。

```
@persist('sidebar')
    <div class="overflow-y-scroll" wire:scroll> <!-- [tl! remove] -->
    <div class="overflow-y-scroll" wire:navigate:scroll> <!-- [tl! add] -->
        <!-- … -->
    </div>
@endpersist
```

### コンポーネントタグを閉じる必要があります

v3では、Livewireコンポーネントタグは正しく閉じていなくてもレンダしました。v4ではスロットサポートを追加したため、コンポーネントタグを正しく閉じる必要があります。そうしないと、Livewireは後続のコンテンツをスロットコンテンツとして解釈し、コンポーネントはレンダしません。

```blade
<!-- Before (v3) - unclosed tag -->
<livewire:component-name>

<!-- 以降（v4） - 自己終了タグ-->
<livewire:component-name />
```

[コンポーネントのレンダリングの詳細はこちら →](/docs/4.x/components#rendering-components)

[スロットの詳細はこちら →](/docs/4.x/nesting#slots)

## 影響度が中程度の変更

これらの変更は、使用している機能によってアプリケーションの特定の部分に影響する可能性があります。

### `wire:model`修飾子がクライアント側の同期タイミングを制御するようになりました

v3では、`.blur`や`.change`などの修飾子は、ネットワークリクエストを送信するタイミングのみを制御していました。入力の値は、ユーザーが入力すると常に即座にクライアント側の状態（`$wire.property`）に同期していました。

v4では、これらの修飾子がクライアント側の状態を同期するタイミングも制御するようになりました。これにより、ユーザーが入力し終えてEnterを押すかタブで離れるまで入力が更新されないといった、新しいUIパターンが可能になります。

**移行：** `.blur`または`.change`を使用していて以前の動作が必要な場合は、修飾子の前に`.live`を追加してください。

```blade
<!-- v3 -->
<input wire:model.blur="title">

<!-- v4 equivalent -->
<input wire:model.live.blur="title">
```

| v3の構文 | v4の同等の構文 |
|-----------|---------------|
| `wire:model.blur` | `wire:model.live.blur` |
| `wire:model.change` | `wire:model.live.change` |

> [!info] `.lazy`は後方互換性があります
> `wire:model.lazy`はv3と同じように動作し続けます。移行は不要です。

**v4の新機能：** ネットワークリクエストを送信せずにクライアント側の更新を遅延できるようになりました。

```blade
<!-- ユーザーがタブを離れた場合にのみ $wire.width を更新-->
<input wire:model.blur="width">

<!-- Update on Enter key or blur -->
<input wire:model.blur.enter="search">
```

[wire:modelの詳細はこちら →](/docs/4.x/wire-model)

### `wire:transition`がView Transitions APIを使用するようになりました

v3では、`wire:transition`はAlpineの`x-transition`ディレクティブのラッパーであり、`.opacity`、`.scale`、`.duration.200ms`、`.origin.top`などの修飾子をサポートしていました。

v4では、`wire:transition`は代わりにブラウザのネイティブな[View Transitions API](https://developer.mozilla.org/en-US/docs/Web/API/View_Transitions_API)を使用します。基本的な使用方法は引き続き機能しますが（要素は滑らかにフェードイン・フェードアウトします）、すべての修飾子を削除しました。

```blade
<!-- This still works in v4 -->
<div wire:transition>...</div>

<!-- These modifiers are no longer supported -->
<div wire:transition.opacity>...</div> <!-- [tl! remove] -->
<div wire:transition.scale.origin.top>...</div> <!-- [tl! remove] -->
<div wire:transition.duration.500ms>...</div> <!-- [tl! remove] -->
```

[wire:transitionの詳細はこちら →](/docs/4.x/wire-transition)

### パフォーマンスの改善

Livewire v4は、リクエスト処理システムの大幅なパフォーマンス改善を含んでいます。

- **ノンブロッキングポーリング**：`wire:poll`が他のリクエストをブロックしたり、他のリクエストが`wire:poll`をブロックしたりしなくなりました
- **並列ライブ更新**：`wire:model.live`リクエストを並行して実行するようになり、入力が速く、結果が素早く返ります

これらの改善は自動的に適用されます。コードの変更は不要です。

### 更新フックが配列/オブジェクトの変更を統合

フロントエンドから配列またはオブジェクト全体を置き換える場合（例：`$wire.items = ['new', 'values']`）、Livewireはインデックスごとの細かい更新ではなく、単一の統合した更新を送信するようになりました。

**変更前：** 4項目の配列で`$wire.items = ['a', 'b']`を設定すると、`updatingItems`/`updatedItems`フックが複数回（各インデックスの変更ごと、および`__rm__`の削除ごとに1回）発火していました。

**変更後：** 同じ操作でフックは新しい配列値全体を伴って1回だけ発火し、v2の動作と一致します。

配列全体を置き換えるときに個別のインデックスフックの発火に依存するコードがある場合は、調整が必要になることがあります。単一項目の変更（`wire:model="items.0"`など）は、期待どおりに細かいフックを発火します。

### メソッドシグネチャの変更

Livewireのコア機能を拡張したり、これらのメソッドを直接呼び出したりしている場合は、次のシグネチャの変更に注意してください。

**ストリーミング：**

`stream()`メソッドのパラメータの順序が変わりました。

```php
// Before (v3)
$this->stream(to: '#container', content: 'Hello', replace: true);

// After (v4)
$this->stream(content: 'Hello', replace: true, el: '#container');
```

名前付きパラメータを使用している場合（上記のように）は、`to:`を`el:`に名前変更したことに注意してください。位置パラメータを使用している場合は、次のように更新する必要があります。

```php
// Before (v3) - positional parameters
$this->stream('#container', 'Hello');

// After (v4) - positional/named parameters
$this->stream('Hello', el: '#container');
```

[ストリーミングの詳細はこちら →](/docs/4.x/wire-stream)

**コンポーネントのマウント（内部）：**

`LivewireManager`を拡張したり、`mount()`メソッドを直接呼び出したりしている場合。

```php
// Before (v3)
public function mount($name, $params = [], $key = null)

// After (v4)
public function mount($name, $params = [], $key = null, $slots = [])
```

この変更により、コンポーネントをマウントするときにスロットを渡せるようになり、一般的にはほとんどのアプリケーションに影響しません。

## 影響度の低い変更

これらの変更は、高度な機能やカスタマイズを使用しているアプリケーションにのみ影響します。

### `wire:model`がブラケット記法をサポートするようになりました

`wire:model`式が、ネストしたプロパティにアクセスするためのブラケット記法をサポートするようになりました。

```blade
<input type="text" wire:model="foo['bar']['baz']">

<input type="text" wire:model="items[0].name">
```

つまり、`wire:model`値の角括弧（`[`と`]`）をプロパティアクセサとして解釈するようになりました。v3では、これらをリテラル文字として扱っていました。プロパティキーに角括弧が含まれている場合は、競合を避けるために名前を変更してください。

[wire:modelの詳細はこちら →](/docs/4.x/wire-model#accessing-nested-properties)

### LivewireのアセットとエンドポイントURLの変更

すべてのLivewire URLは、`APP_KEY`から派生した一意のハッシュを含むようになりました。プレフィックスは`/livewire/`から`/livewire-{hash}/`に変わりました。

```
# v3                          # v4
/livewire/update        →     /livewire-{hash}/update
/livewire/upload-file   →     /livewire-{hash}/upload-file
/livewire/livewire.js   →     /livewire-{hash}/livewire.js
```

ファイアウォールルール、CDN設定、またはミドルウェアが`/livewire/`パスを参照している場合は、新しいプレフィックスに対応するように更新してください。

`setUpdateRoute`を使用している場合は、`$path`パラメータを使用してハッシュベースのエンドポイントを維持してください。

```php
// Before (v3)
Livewire::setUpdateRoute(function ($handle) {
    return Route::post('/livewire/update', $handle);
});

// After (v4)
Livewire::setUpdateRoute(function ($handle, $path) {
    return Route::post($path, $handle);
});
```

[Livewireのエンドポイントのカスタマイズの詳細はこちら →](/docs/4.x/installation#customizing-livewires-update-endpoint)

### JavaScriptの非推奨化

#### 非推奨：`$wire.$js()`メソッド

JavaScriptアクションを定義するための`$wire.$js()`メソッドは非推奨になりました。

```js
// Deprecated (v3)
$wire.$js('bookmark', () => {
    // Toggle bookmark...
})

// New (v4)
$wire.$js.bookmark = () => {
    // Toggle bookmark...
}
```

新しい構文はより簡潔で直感的です。

#### 非推奨：接頭辞のない`$js`

`$wire.$js`または`this.$js`の接頭辞なしでスクリプト内で`$js`を使用することは非推奨になりました。

```js
// Deprecated (v3)
$js('bookmark', () => {
    // Toggle bookmark...
})

// New (v4)
$wire.$js.bookmark = () => {
    // Toggle bookmark...
}
// Or
this.$js.bookmark = () => {
    // Toggle bookmark...
}
```

> [!tip] 古い構文も引き続き機能します
> `$wire.$js('bookmark', ...)`と`$js('bookmark', ...)`の両方は、後方互換性のためにv4でも引き続き機能しますが、便利なときに新しい構文へ移行してください。

#### 非推奨：`commit`および`request`フック

`commit`および`request`フックは、より細かい制御と優れたパフォーマンスを提供する新しいインターセプタシステムの導入に伴い、非推奨になりました。

> [!tip] 古いフックも引き続き機能します
> 非推奨のフックは、後方互換性のためにv4でも引き続き機能しますが、便利なときに新しいシステムへ移行してください。

#### `commit`フックからの移行

古い`commit`フック。

```js
// OLD - Deprecated
Livewire.hook('commit', ({ component, commit, respond, succeed, fail }) => {
    respond(() => {
        // レスポンス受信後、処理前に実行
    })

    succeed(({ snapshot, effects }) => {
        // Runs after successful response
    })

    fail(() => {
        // Runs if request failed
    })
})
```

新しい`interceptMessage`に置き換える必要があります。

```js
// NEW - Recommended
Livewire.interceptMessage(({ component, message, onFinish, onSuccess, onError, onFailure }) => {
    onFinish(() => {
        // respond() と同等
    })

    onSuccess(({ payload }) => {
        // Equivalent to succeed()
        // payload.snapshot でスナップショットにアクセス
        // Access effects via payload.effects
    })

    onError(() => {
        // Equivalent to fail() for server errors
    })

    onFailure(() => {
        // Equivalent to fail() for network errors
    })
})
```

#### `request`フックからの移行

古い`request`フック。

```js
// OLD - Deprecated
Livewire.hook('request', ({ url, options, payload, respond, succeed, fail }) => {
    respond(({ status, response }) => {
        // レスポンス受信時に実行
    })

    succeed(({ status, json }) => {
        // Runs on successful response
    })

    fail(({ status, content, preventDefault }) => {
        // Runs on failed response
    })
})
```

新しい`interceptRequest`に置き換える必要があります。

```js
// NEW - Recommended
Livewire.interceptRequest(({ request, onResponse, onSuccess, onError, onFailure }) => {
    // request.uri で URL にアクセス
    // Access options via request.options
    // Access payload via request.payload

    onResponse(({ response }) => {
        // Equivalent to respond()
        // Access status via response.status
    })

    onSuccess(({ response, responseJson }) => {
        // Equivalent to succeed()
        // Access status via response.status
        // Access json via responseJson
    })

    onError(({ response, responseBody, preventDefault }) => {
        // Equivalent to fail() for server errors
        // Access status via response.status
        // Access content via responseBody
    })

    onFailure(({ error }) => {
        // Equivalent to fail() for network errors
    })
})
```

#### 主な違い

1. **より細かいエラー処理**：新しいシステムはネットワーク障害（`onFailure`）とサーバエラー（`onError`）を分離します
2. **より優れたライフサイクルフック**：メッセージインターセプタは`onSync`、`onMorph`、`onRender`などの追加フックを提供します
3. **キャンセルサポート**：メッセージとリクエストの両方をキャンセル/中止できます
4. **コンポーネントスコープ**：メッセージインターセプタは`$wire.intercept(...)`を使用して特定のコンポーネントにスコープできます

新しいインターセプタシステムの完全なドキュメントについては、[JavaScriptインターセプタのドキュメント](/docs/4.x/javascript#interceptors)を参照してください。

## Voltのアップグレード

Livewire v4は単一ファイルコンポーネントをサポートするようになりました。これはVoltのクラスベースコンポーネントと同じ構文を使用します。つまり、VoltからLivewireの組み込み単一ファイルコンポーネントへ移行できます。

### コンポーネントのインポートを更新

`Livewire\Volt\Component`のすべてのインスタンスを`Livewire\Component`に置き換えます。

```php
// Before (Volt)
use Livewire\Volt\Component;

new class extends Component { ... }

// After (Livewire v4)
use Livewire\Component;

new class extends Component { ... }
```

### ルート定義を更新

ルートファイルで`Volt::route()`を`Route::livewire()`に置き換えます。

```php
// Before (Volt)
use Livewire\Volt\Volt;

Volt::route('/dashboard', 'dashboard');

// After (Livewire v4)
use Illuminate\Support\Facades\Route;

Route::livewire('/dashboard', 'dashboard');
```

### テストファイルを更新

`Livewire\Volt\Volt`のすべてのインスタンスを`Livewire\Livewire`に置き換え、`Volt::test()`を`Livewire::test()`に変更します。

```php
// Before (Volt)
use Livewire\Volt\Volt;

Volt::test('counter')

// After (Livewire v4)
use Livewire\Livewire;

Livewire::test('counter')
```

### Voltサービスプロバイダを削除

Voltサービスプロバイダファイルを削除します。

```bash
rm app/Providers/VoltServiceProvider.php
```

次に、`bootstrap/providers.php`のproviders配列からそれを削除します。

```php
// Before
return [
    App\Providers\AppServiceProvider::class,
    App\Providers\VoltServiceProvider::class,
];

// After
return [
    App\Providers\AppServiceProvider::class,
];
```

### Voltパッケージを削除

Voltパッケージをアンインストールします。

```bash
composer remove livewire/volt
```

### Livewire v4をインストール

上記の変更を完了したら、Livewire v4をインストールします。既存のVoltクラスベースコンポーネントは、Livewireの単一ファイルコンポーネントと同じ構文を使用しているため、変更なしで動作します。

## v4の新機能

Livewire v4は、すぐに使い始められるいくつかの強力な新機能を導入しています。

### コンポーネント機能

**単一ファイルおよびマルチファイルコンポーネント**

v4は、従来のクラスベースのアプローチに加えて新しいコンポーネント形式を導入しています。単一ファイルコンポーネントはPHPとBladeを1つのファイルにまとめ、マルチファイルコンポーネントはPHP、Blade、JavaScript、テストをディレクトリに整理します。

デフォルトでは、ビューベースのコンポーネントファイルは、エディタや検索で通常のBladeファイルと区別できるように⚡絵文字が接頭辞として付きます。これは`make_command.emoji`設定で無効にできます。

```bash
php artisan make:livewire create-post        # Single-file (default)
php artisan make:livewire create-post --mfc  # Multi-file
php artisan livewire:convert create-post     # Convert between formats
```

[コンポーネント形式の詳細はこちら →](/docs/4.x/components)

**スロットと属性のフォワーディング**

コンポーネントはスロットと、`{{ $attributes }}`を使用した属性バッグの自動フォワーディングをサポートするようになり、コンポーネントの構成がより柔軟になりました。

[コンポーネントのネストの詳細はこちら →](/docs/4.x/nesting)

**ビューベースコンポーネント内のJavaScript**

ビューベースコンポーネントは、`@script`ラッパーなしで`<script>`タグを含められるようになりました。Livewireは、パフォーマンス向上と自動的な`$wire`バインディングのために、これらのスクリプトを個別のキャッシュファイルとして提供します。

```blade
<div>
    <!-- Your component template -->
</div>

<script>
    // $wire is automatically bound as 'this'
    this.count++  // Same as $wire.count++

    // 必要なら $wire も引き続き利用可能
    $wire.save()
</script>
```

[コンポーネント内のJavaScriptの詳細はこちら →](/docs/4.x/javascript)

### アイランド

アイランドを使用すると、コンポーネント内に独立して更新される孤立した領域を作成でき、別の子コンポーネントを作成せずにパフォーマンスを劇的に改善できます。

```blade
@island(name: 'stats', lazy: true)
    <div>{{ $this->expensiveStats }}</div>
@endisland
```

[アイランドの詳細はこちら →](/docs/4.x/islands)

### ローディングの改善

**遅延ロード**

ビューポートベースの遅延ロードに加えて、コンポーネントを初回ページロード直後にロードするよう遅延できるようになりました。

```blade
<livewire:revenue defer />
```

```php
#[Defer]
class Revenue extends Component { ... }
```

**バンドルロード**

複数の遅延コンポーネントを並行してロードするか、一緒にバンドルしてロードするかを制御します。

```blade
<livewire:revenue lazy.bundle />
<livewire:expenses defer.bundle />
```

```php
#[Lazy(bundle: true)]
class Revenue extends Component { ... }
```

[遅延ロードと遅延コンポーネントの詳細はこちら →](/docs/4.x/lazy)

### 非同期アクション

`.async`修飾子または`#[Async]`属性を使用して、他のリクエストをブロックせずにアクションを並行して実行します。

```blade
<button wire:click.async="logActivity">Track</button>
```

```php
#[Async]
public function logActivity() { ... }
```

[非同期アクションの詳細はこちら →](/docs/4.x/actions#parallel-execution-with-async)

### 新しいディレクティブと修飾子

**`wire:sort` - ドラッグ＆ドロップによる並べ替え**

ドラッグ＆ドロップによる並べ替え可能なリストを組み込みでサポートします。

```blade
<ul wire:sort="updateOrder">
    @foreach ($items as $item)
        <li wire:sort:item="{{ $item->id }}" wire:key="{{ $item->id }}">{{ $item->name }}</li>
    @endforeach
</ul>
```

[wire:sortの詳細はこちら →](/docs/4.x/wire-sort)

**`wire:intersect` - ビューポート交差**

要素がビューポートに入るか離れるときにアクションを実行します。Alpineの[`x-intersect`](https://alpinejs.dev/plugins/intersect)と似ています。

```blade
<!-- 基本的な使い方-->
<div wire:intersect="loadMore">...</div>

<!-- 修飾子付き-->
<div wire:intersect.once="trackView">...</div>
<div wire:intersect:leave="pauseVideo">...</div>
<div wire:intersect.half="loadMore">...</div>
<div wire:intersect.full="startAnimation">...</div>
<div wire:intersect.half.dwell.500ms="trackImpression">...</div>

<!-- オプション付き-->
<div wire:intersect.margin.200px="loadMore">...</div>
<div wire:intersect.threshold.50="trackScroll">...</div>
<div wire:intersect.parent="loadWithinScroller">...</div>
```

利用可能な修飾子。
- `.once` - 1回だけ発火する
- `.dwell.Xms` - 指定時間の連続した交差を要求する（デフォルトは250ms）
- `.half` - 半分が見えるまで待機する
- `.full` - 完全に見えるまで待機する
- `.threshold.X` - カスタムの可視率（0-100）
- `.margin.Xpx`または`.margin.X%` - 交差マージン
- `.parent` - 要素の親を基準に監視する
- `.renderless` - アクション後にレンダをスキップする
- `.async` - アクションを並行して実行する
- `.preserve-scroll` - ページのスクロール位置を保持する

[wire:intersectの詳細はこちら →](/docs/4.x/wire-intersect)

**`wire:ref` - 要素参照**

テンプレート内の要素を簡単に参照して操作できます。

```blade
<div wire:ref="modal">
    <!-- Modal content -->
</div>

<button wire:click="$js.scrollToModal">Scroll to modal</button>

<script>
    this.$js.scrollToModal = () => {
        this.$refs.modal.scrollIntoView()
    }
</script>
```

[wire:refの詳細はこちら →](/docs/4.x/wire-ref)

**`.renderless`修飾子**

テンプレートから直接、コンポーネントの再レンダをスキップします。

```blade
<button wire:click.renderless="trackClick">Track</button>
```

これは、UIを更新する必要がないアクションに対する`#[Renderless]`属性の代替です。

**`.preserve-scroll`修飾子**

更新中のスクロール位置を保持して、レイアウトのジャンプを防ぎます。

```blade
<button wire:click.preserve-scroll="loadMore">Load More</button>
```

**`data-loading`属性**

ネットワークリクエストをトリガーするすべての要素は自動的に`data-loading`属性を受け取るため、Tailwindでローディング状態を簡単にスタイルできます。

```blade
<button wire:click="save" class="data-loading:opacity-50 data-loading:pointer-events-none">
    Save Changes
</button>
```

[ローディング状態の詳細はこちら →](/docs/4.x/loading-states)

### JavaScriptの改善

**`$errors`マジックプロパティ**

JavaScriptからコンポーネントのエラーバッグにアクセスします。

```blade
<div wire:show="$errors.has('email')">
    <span wire:text="$errors.first('email')"></span>
</div>
```

[バリデーションの詳細はこちら →](/docs/4.x/validation)

**`$intercept`マジック**

JavaScriptからLivewireリクエストをインターセプトして変更します。

```blade
<script>
this.$intercept('save', ({ ... }) => {
    // …
})
</script>
```

[JavaScriptインターセプタの詳細はこちら →](/docs/4.x/javascript#interceptors)

**JavaScriptからのアイランドターゲティング**

テンプレートから直接アイランドのレンダをトリガーします。

```blade
<button wire:click="loadMore" wire:island.append="stats">
    Load more
</button>
```

[アイランドの詳細はこちら →](/docs/4.x/islands)

## ヘルプ

アップグレード中に問題が発生した場合。

- 詳細な機能ガイドについては、[ドキュメント](https://livewire.laravel.com)を確認してください
- コミュニティサポートについては、[GitHubディスカッション](https://github.com/livewire/livewire/discussions)にアクセスしてください
