ここ Livewire HQ では、皆様が問題に遭遇する前に、その問題を取り除くように努めています。しかし、新しい問題を引き起こさずに解決できない問題や、予測できない問題も時には存在します。

ここでは、Livewire アプリで遭遇する可能性のある一般的なエラーとシナリオをいくつか紹介します。

## コンポーネントのミスマッチ

ページ上の Livewire コンポーネントを操作する際、以下のような奇妙な動作やエラーメッセージが発生する可能性があります。

```
Error: Component already initialized
```

```
Error: Snapshot missing on Livewire component with id: ...
```

これらのメッセージを目にする理由はたくさんありますが、最も一般的なのは、`@foreach` ループ内の要素やコンポーネントに `wire:key` を追加し忘れることです。

### `wire:key` の追加

Bladeテンプレートで `@foreach` や `@switch`/`@case` のようなループやswitchケースを使用する場合は常に、最初の要素の開始タグに `wire:key` を追加する必要があります。

```blade
@foreach($posts as $post)
    <div wire:key="{{ $post->id }}"> <!-- [tl! highlight] -->
        ...
    </div>
@endforeach
```

これにより、Livewireはループや条件付きブロックが変わったときに、異なる要素を追跡できます。

これは、ループ内の Livewire コンポーネントにも当てはまります。

```blade
@foreach($posts as $post)
    <livewire:show-post :$post :wire:key="$post->id" /> <!-- [tl! highlight] -->
@endforeach
```

ただし、想定していないかもしれないトリッキーなシナリオを次に示します。

`@foreach` ループ内に深くネストした Livewire コンポーネントがある場合でも、キーを追加する必要があります。 例。

```blade
@foreach($posts as $post)
    <div wire:key="{{ $post->id }}">
        ...
        <livewire:show-post :$post :wire:key="$post->id" /> <!-- [tl! highlight] -->
        ...
    </div>
@endforeach
```

ネストした Livewire コンポーネントにキーがない場合、Livewire はネットワークリクエストをまたいでループ内のコンポーネントを対応付けることができません。

#### キーのプレフィックス

発生する可能性のあるもう 1 つのトリッキーなシナリオは、同じコンポーネント内に重複するキーがあることです。 これは、モデル ID をキーとして使用することが原因であることが多く、競合が発生する可能性があります。

各キーのセットを一意にするために `post-` および `author-` プレフィックスを追加する必要がある例を次に示します。 そうしないと、同じ ID を持つ `$post` と `$author` モデルがある場合に、ID の衝突が発生します。

```blade
<div>
    @foreach($posts as $post)
        <div wire:key="post-{{ $post->id }}">...</div> <!-- [tl! highlight] -->
    @endforeach

    @foreach($authors as $author)
        <div wire:key="author-{{ $author->id }}">...</div> <!-- [tl! highlight] -->
    @endforeach
</div>
```

## Alpine の複数のインスタンス

Livewire をインストールすると、次のようなエラーメッセージに遭遇する場合があります。

```
Error: Detected multiple instances of Alpine running
```

```
Alpine Expression Error: $wire is not defined
```

この場合、同じページで 2 つのバージョンの Alpine が動いている可能性があります。Livewire は Alpine の独自バンドルを内部に含んでいるため、アプリケーションの Livewire ページから他の Alpine バージョンをすべて削除する必要があります。

これが起こる一般的なシナリオの 1 つは、Alpine をすでに含んでいる既存のアプリケーションに Livewire を追加することです。 たとえば、Laravel Breeze スターターキットをインストールしてから Livewire を後で追加すると、これが発生します。

これに対する修正は簡単です。余分な Alpine インスタンスを削除します。

### Laravel Breeze の Alpine の削除

既存の Laravel Breeze (Blade + Alpine バージョン) 内に Livewire をインストールする場合は、`resources/js/app.js` から次の行を削除する必要があります。

```js
import './bootstrap';

import Alpine from 'alpinejs'; // [tl! remove:4]

window.Alpine = Alpine;

Alpine.start();
```

### CDN バージョンの Alpine の削除

Livewire バージョン 2 以前は Alpine をデフォルトで含んでいなかったため、レイアウトのヘッダにスクリプトタグとして Alpine CDN を含めている可能性があります。Livewire v3 では、この CDN を完全に削除でき、Livewire が自動的に Alpine を提供します。

```html
    ...
    <script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3.x.x/dist/cdn.min.js"></script> <!-- [tl! remove] -->
</head>
```

注：Livewire は `@alpinejs/ui` を除くすべての Alpine プラグインを含んでいるため、他の Alpine プラグインも削除できます。

## `@alpinejs/ui` がありません

Livewire がバンドルした Alpine バージョンは、`@alpinejs/ui` を除くすべての Alpine プラグインを含んでいます。 [Alpine Components](https://alpinejs.dev/components) のヘッドレスコンポーネントは、このプラグインに依存しているため、使用していると次のようなエラーが発生する可能性があります。

```
Uncaught Alpine: no element provided to x-anchor
```

これを修正するには、次のように、レイアウトファイルに `@alpinejs/ui` プラグインを CDN として含めるだけです。

```html
    ...
    <script defer src="https://unpkg.com/@alpinejs/ui@3.13.7-beta.0/dist/cdn.min.js"></script> <!-- [tl! add] -->
</head>
```

注：このプラグインの最新バージョンを必ず含めてください。最新バージョンは[任意のコンポーネントのドキュメントページ](https://alpinejs.dev/component/headless-dialog/docs) で確認できます。
