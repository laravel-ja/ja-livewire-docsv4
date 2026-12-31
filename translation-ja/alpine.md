
[AlpineJS](https://alpinejs.dev/) は、Webページにクライアントサイドのインタラクティビティを簡単に追加できる軽量な JavaScript ライブラリです。もともとは、Livewire のようなツールを補完するために構築され、より JavaScript 中心的なユーティリティがアプリケーション全体にインタラクティビティを散りばめるのに役立ちます。

Livewire には Alpine が標準で付属しているため、プロジェクトに別途インストールする必要はありません。

AlpineJS の使用方法について学ぶのに最適な場所は、[Alpine のドキュメント](https://alpinejs.dev)です。

## 基本的な Alpine コンポーネント

このドキュメントの基礎を築くために、Alpine コンポーネントの最もシンプルで有益な例の 1 つを紹介します。ページに数値を表示し、ユーザーがボタンをクリックしてその数値を増やすことができる、小さな「カウンター」です。

```html
<!-- JavaScript のデータオブジェクトを宣言... -->
<div x-data="{ count: 0 }">
    <!-- 現在の "count" 値を要素内にレンダリング... -->
    <h2 x-text="count"></h2>

    <!-- クリックイベントがディスパッチされたときに "count" 値を "1" ずつインクリメント... -->
    <button x-on:click="count++">+</button>
</div>
```

上記の Alpine コンポーネントは、アプリケーション内のどの Livewire コンポーネント内でも問題なく使用できます。Livewire は、Livewire コンポーネントの更新をまたいで Alpine の状態を維持します。要するに、Livewire 以外の文脈で Alpine を使うのと同じ感覚で、Livewire 内で Alpine コンポーネントを自由に使用して構いません。

## Livewire 内で Alpine を使用する

Livewire コンポーネント内で Alpine コンポーネントを使用する、より現実的な例を探ってみましょう。

以下は、データベースから投稿モデルの詳細を表示するシンプルな Livewire コンポーネントです。デフォルトでは、投稿のタイトルのみを表示します。

```html
<div>
    <h1>{{ $post->title }}</h1>

    <div x-data="{ expanded: false }">
        <button type="button" x-on:click="expanded = ! expanded">
            <span x-show="! expanded">Show post content...</span>
            <span x-show="expanded">Hide post content...</span>
        </button>

        <div x-show="expanded">
            {{ $post->content }}
        </div>
    </div>
</div>
```

Alpine を使用することで、ユーザーが「Show post content...」ボタンを押すまで投稿のコンテンツを非表示にできます。その時点で、Alpine の `expanded` プロパティが `true` になり、`x-show="expanded"` を使用して Alpine に投稿のコンテンツの表示を制御させているため、コンテンツがページに表示されます。

これは、Alpine が真価を発揮する例です。Livewire のサーバラウンドトリップを発生させることなく、アプリケーションにインタラクティビティを追加できます。

## `$wire` を使用して Alpine から Livewire を制御する

Livewire 開発者として利用できる最も強力な機能の 1 つは `$wire` です。`$wire` オブジェクトは、Livewire 内で使用するすべての Alpine コンポーネントで使用できるマジックオブジェクトです。

`$wire` は、JavaScript から PHP へのゲートウェイと考えることができます。これにより、AlpineJS 内から Livewire コンポーネントのプロパティへのアクセスと変更、Livewire コンポーネントのメソッドの呼び出し、その他多くのことが可能になります。

### Livewire プロパティへのアクセス

これは、投稿を作成するためのフォームのシンプルな「文字数カウント」ユーティリティの例です。これにより、ユーザーは投稿のコンテンツに含まれる文字数を入力時に即座に確認できます。

```html
<form wire:submit="save">
    <!-- … -->

    <input wire:model="content" type="text">

    <small>
        Character count: <span x-text="$wire.content.length"></span> <!-- [tl! highlight] -->
    </small>

    <button type="submit">Save</button>
</form>
```

上記の例では、`x-text` を使用して Alpine に `<span>` 要素のテキストコンテンツを制御させています。`x-text` は、その内部で任意の JavaScript 式を受け入れ、依存関係が更新されると自動的に反応します。`$wire.content` を使用して `$content` の値にアクセスしているため、Alpine は、Livewire が `$wire.content` を更新するたびに、テキストコンテンツを自動的に更新します。この場合は `wire:model="content"` が更新します。

### Livewire プロパティの変更

これは、`$wire` を Alpine 内で使用して、投稿を作成するためのフォームの「title」フィールドをクリアする例です。

```html
<form wire:submit="save">
    <input wire:model="title" type="text">

    <button type="button" x-on:click="$wire.title = ''">Clear</button> <!-- [tl! highlight] -->

    <!-- … -->

    <button type="submit">Save</button>
</form>
```

ユーザーが上記の Livewire フォームに入力する際に、「Clear」を押すと、Livewire からネットワークリクエストを送信せずにタイトルフィールドをクリアします。インタラクションは「即時」になります。

これを実現するために何が起こっているのかを簡単に説明します。

* `x-on:click` は、ボタン要素のクリックをリッスンするように Alpine に指示します
* クリックすると、Alpine は提供した JS 式 `$wire.title = ''` を実行します
* `$wire` は Livewire コンポーネントを表すマジックオブジェクトであるため、コンポーネントのすべてのプロパティに JavaScript から直接アクセスまたは変更できます
* `$wire.title = ''` は、Livewire コンポーネントの `$title` の値を空の文字列に設定します
* `wire:model` のような Livewire ユーティリティは、サーバラウンドトリップを発生させることなく、この変更に即座に反応します
* 次の Livewire ネットワークリクエストで、`$title` プロパティがバックエンドで空の文字列になります

### Livewire メソッドの呼び出し

Alpine は、`$wire` で直接呼び出すだけで、Livewire のメソッド/アクションを簡単に呼び出すこともできます。

これは、入力で "blur" イベントをリッスンし、フォームの保存をトリガーするために Alpine を使用する例です。"blur" イベントは、ユーザーが "tab" を押して現在の要素からフォーカスを外し、ページ上の次の要素にフォーカスするときにブラウザがディスパッチします。

```html
<form wire:submit="save">
    <input wire:model="title" type="text" x-on:blur="$wire.save()">  <!-- [tl! highlight] -->

    <!-- … -->

    <button type="submit">Save</button>
</form>
```

Livewireディレクティブを使用してblur時に`save()`を呼び出すには、`x-on:blur="$wire.save()"`を`wire:blur="save"`に置き換えます。

```html
<input wire:model="title" type="text" wire:blur="save">
```

代わりに`wire:model.live.blur="title"`を使用すると、フォーカスを失ったときにフィールドの値をサーバと同期しますが、`save()`は呼び出しません。`wire:model`が更新を送信するタイミングの詳細は、[更新タイミングのカスタマイズ](/docs/4.x/wire-model#customizing-update-timing)を参照してください。

#### パラメータの受け渡し

`$wire` のメソッド呼び出しにパラメータを渡すだけで、Livewire のメソッドにパラメータを渡すこともできます。

次のような `deletePost()` メソッドを持つコンポーネントを考えてみましょう。

```php
public function deletePost($postId)
{
    $post = Post::find($postId);

    // ユーザーが削除できるよう認可
    auth()->user()->can('update', $post);

    $post->delete();
}
```

次に、次のように `$postId` パラメータを Alpine から `deletePost()` メソッドに渡すことができます。

```html
<button type="button" x-on:click="$wire.deletePost(1)">
```

一般的に、`$postId` のようなものは Blade で生成します。Blade を使用して、Alpine が `deletePost()` に渡す `$postId` を決定する例を次に示します。

```html
@foreach ($posts as $post)
    <button type="button" wire:key="{{ $post->id }}" x-on:click="$wire.deletePost({{ $post->id }})">
        Delete "{{ $post->title }}"
    </button>
@endforeach
```

ページに 3 つの投稿がある場合、上記の Blade テンプレートはブラウザで次のようにレンダリングします。

```html
<button type="button" x-on:click="$wire.deletePost(1)">
    Delete "The power of walking"
</button>

<button type="button" x-on:click="$wire.deletePost(2)">
    Delete "How to record a song"
</button>

<button type="button" x-on:click="$wire.deletePost(3)">
    Delete "Teach what you learn"
</button>
```

ご覧のとおり、Blade を使用して、Alpine の `x-on:click` 式に異なる投稿 ID を出力しました。

#### Blade パラメータの「落とし穴」

これは非常に強力なテクニックですが、Blade テンプレートを読むときに混乱する可能性があります。どの部分が Blade で、どの部分が Alpine であるかを一目で判断するのは難しい場合があります。したがって、ページにレンダリングした HTML を調べて、期待どおりにレンダリングされているかを確認すると役立ちます。

これは、人々を混乱させる一般的な例です。

ID の代わりに、Post モデルがインデックスに UUID を使用するとします（ID は整数で、UUID は長い文字列です）。

ID で行ったのと同じように次をレンダリングすると、問題が発生します。

```html
<!-- Warning: this is an example of problematic code... -->
<button
    type="button"
    x-on:click="$wire.deletePost({{ $post->uuid }})"
>
```

上記の Blade テンプレートは、HTML で次のようにレンダリングします。

```html
<!-- Warning: this is an example of problematic code... -->
<button
    type="button"
    x-on:click="$wire.deletePost(93c7b04c-c9a4-4524-aa7d-39196011b81a)"
>
```

UUID 文字列の周りに引用符がないことに注意してください。Alpine がこの式を評価すると、JavaScript はエラーをスローします: "Uncaught SyntaxError: Invalid or unexpected token"。

これを修正するには、次のように Blade 式の周りに引用符を追加する必要があります。

```html
<button
    type="button"
    x-on:click="$wire.deletePost('{{ $post->uuid }}')"
>
```

これで、上記のテンプレートは正しくレンダリングし、すべてが期待どおりに機能します。

```html
<button
    type="button"
    x-on:click="$wire.deletePost('93c7b04c-c9a4-4524-aa7d-39196011b81a')"
>
```

### コンポーネントのリフレッシュ

`$wire.$refresh()` を使用して、Livewire コンポーネントを簡単にリフレッシュできます（コンポーネントの Blade ビューを再レンダリングするためにネットワークラウンドトリップをトリガーします）。

```html
<button type="button" x-on:click="$wire.$refresh()">
```

## `$wire.entangle` を使用した状態の共有

> [!warning] おそらくこれは必要ありません
> ほとんどの場合、`$wire.entangle()`を使用するのではなく、AlpineからLivewireのプロパティに直接アクセスするために`$wire`を使用すべきです。entangleは重複した状態を作成し、予測可能性やパフォーマンスの問題を引き起こす可能性があります。LivewireはこのAPIを後方互換性のために維持していますが、新しいコードでは推奨しません。
>
> **`@@entangle`Bladeディレクティブは使用しないでください** - 非推奨であり、DOM要素を削除するときに問題を引き起こします。

AlpineとLivewire間で双方向の状態同期が必要な稀なケースでは、`$wire.entangle()`を使用できます。

```blade
<div x-data="{ open: $wire.entangle('showDropdown') }">
    <button x-on:click="open = true">Show More...</button>

    <ul x-show="open">
        <li><button wire:click="archive">Archive</button></li>
    </ul>
</div>
```

デフォルトでは、Livewireは変更を次のLivewireリクエストまで延期します。即座に同期するには`.live`を使用します。

```blade
<div x-data="{ open: $wire.entangle('showDropdown').live }">
```

## `@js`ディレクティブの使用

Alpineで直接使用するためにPHPデータを出力する必要がある場合は、`@js`ディレクティブを使用できます。

```blade
<div x-data="{ posts: @js($posts) }">
    ...
</div>
```

## JavaScript ビルドで Alpine を手作業でバンドルする

デフォルトでは、Livewire は、Livewire と Alpine の JavaScript を各 Livewire ページに自動的に挿入します。

これはシンプルなセットアップには最適ですが、独自の Alpine コンポーネント、ストア、プラグインをプロジェクトに含めたい場合もあるでしょう。

ページで独自の JavaScript バンドルを使って Livewire と Alpine を読み込むのは簡単です。

まず、次のように、レイアウトファイルに `@livewireScriptConfig` ディレクティブを含める必要があります。

```blade
<html>
<head>
    <!-- … -->
    @livewireStyles
    @vite(['resources/js/app.js'])
</head>
<body>
    {{ $slot }}

    @livewireScriptConfig <!-- [tl! highlight] -->
</body>
</html>
```

これにより、Livewireは、アプリが適切に動作するために必要な特定の設定をバンドルに提供できます。

これで、`resources/js/app.js`ファイルで、次のようにLivewireとAlpineをインポートできます。

```js
import { Livewire, Alpine } from '../../vendor/livewire/livewire/dist/livewire.esm';

// ここにAlpineのディレクティブ、コンポーネント、またはプラグインを登録します...

Livewire.start()
```

以下は、アプリケーションで"x-clipboard"というカスタムAlpineディレクティブを登録する例です。

```js
import { Livewire, Alpine } from '../../vendor/livewire/livewire/dist/livewire.esm';

Alpine.directive('clipboard', (el) => {
    let text = el.textContent

    el.addEventListener('click', () => {
        navigator.clipboard.writeText(text)
    })
})

Livewire.start()
```

これで、`x-clipboard`ディレクティブは、LivewireアプリケーションのすべてのAlpineコンポーネントで使用できるようになります。

## 関連項目

- **[プロパティ](/docs/4.x/properties)** — Alpineから$wireを使用してLivewireプロパティにアクセスする
- **[アクション](/docs/4.x/actions)** — AlpineからLivewireアクションを呼び出す
- **[JavaScript](/docs/4.x/javascript)** — コンポーネントでカスタムJavaScriptを実行する
- **[イベント](/docs/4.x/events)** — Alpineでイベントをディスパッチしてリッスンする
