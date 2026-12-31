
ユーザーが Livewire コンポーネントとやり取りするとき、ネットワークリクエスト中の視覚的なフィードバックを提供することは、優れたユーザーエクスペリエンスのために不可欠です。Livewire は、ネットワークリクエストをトリガーするあらゆる要素に `data-loading` 属性を自動的に追加するため、ローディング状態のスタイル設定が簡単になります。

> [!tip] wire:loading より data-loading を推奨
> Livewire は、リクエスト中に要素を切り替えるための [`wire:loading`](/docs/4.x/wire-loading) ディレクティブも提供しています。`wire:loading` は基本的な表示/非表示のシナリオではより単純ですが、より多くの制限があります（特定性のために `wire:target` が必要、コンポーネント間のイベントではうまく機能しない、など）。ほとんどのユースケースでは、このガイドで示すように `data-loading` セレクタを使用することをお勧めします。

## 基本的な使い方

Livewire は、ネットワークリクエストをトリガーするあらゆる要素に `data-loading` 属性を自動的に追加します。これにより、`wire:loading` ディレクティブを使用せずに、CSS または Tailwind でローディング状態を直接スタイル設定できます。

`wire:click` を使用するボタンの簡単な例を次に示します。

```blade
<button wire:click="save" class="data-loading:opacity-50">
    Save Changes
</button>
```

ボタンをクリックしてリクエストが処理中の間は、要素に `data-loading` 属性が存在するおかげで、自動的に半透明になります。

## 仕組み

Livewireは、次を含むネットワークリクエストをトリガーする要素に `data-loading` 属性を自動的に追加します。

- アクション: `wire:click="save"`
- フォーム送信: `wire:submit="create"`
- プロパティの更新: `wire:model.live="search"`
- イベント: `wire:click="$dispatch('refresh')"`

重要なのは、他のコンポーネントが処理するイベントをディスパッチする場合でも、Livewireがこの属性を追加することです。

```blade
<button wire:click="$dispatch('refresh-stats')">
    Refresh
</button>
```

別のコンポーネントがイベントをピックアップしても、イベントをディスパッチしたボタンは、ネットワークリクエスト中に `data-loading` 属性を受け取ります。

## Tailwind によるスタイル設定

Tailwind v4 以上では、`data-loading` 属性を扱うための強力なセレクタを提供しています。

### 基本的なスタイル設定

要素のロード中にスタイルを適用するには、Tailwind の `data-loading:` バリアントを使用します。

```blade
<button wire:click="save" class="data-loading:opacity-50">
    Save
</button>
```

### ロード中に要素を表示する

ローディングがアクティブな間だけ要素を表示するには、`not-data-loading:hidden` バリアントを使用します。

```blade
<button wire:click="save">
    Save
</button>

<span class="not-data-loading:hidden">
    Saving...
</span>
```

このアプローチは、要素の表示タイプ（flex、inline、grid など）に関係なく機能するため、`hidden data-loading:block` よりも優先されます。

### 子要素のスタイル設定

親要素に `data-loading` 属性がある場合、`in-data-loading:` バリアントを使用して子要素をスタイル設定できます。

```blade
<button wire:click="save">
    <span class="in-data-loading:hidden">Save</span>
    <span class="not-in-data-loading:hidden">Saving...</span>
</button>
```

> [!warning] in-data-loading バリアントはすべての祖先要素に適用されます
> `in-data-loading:` バリアントは、**任意の**祖先要素（ツリーのどれだけ上であっても）が `data-loading` 属性を持つ場合にトリガーされます。ネストしたローディング状態がある場合、予期しない動作を引き起こす可能性があります。

### 親要素のスタイル設定

`data-loading` を持つ子要素を含む親要素をスタイル設定するには、`has-data-loading:` バリアントを使用します。

```blade
<div class="has-data-loading:opacity-50">
    <button wire:click="save">Save</button>
</div>
```

ボタンをクリックすると、親の div 全体が半透明になります。

### 兄弟要素のスタイル設定

Tailwind の `peer` ユーティリティを `peer-data-loading:` バリアントと組み合わせて、兄弟要素をスタイル設定できます。

```blade
<div>
    <button wire:click="save" class="peer">
        Save
    </button>

    <span class="peer-data-loading:opacity-50">
        Saving...
    </span>
</div>
```

### 複雑なセレクタ

より高度なスタイル設定のニーズには、任意のバリアントを使用して特定の要素をターゲットにできます。

```blade
<!-- 読み込み時にすべての直接の子要素にスタイルを適用-->
<div class="[&[data-loading]>*]:opacity-50" wire:click="save">
    <span>Child 1</span>
    <span>Child 2</span>
</div>

<!-- 特定の子孫要素にスタイルを適用-->
<button class="[&[data-loading]_.icon]:animate-spin" wire:click="save">
    <svg class="icon"><!-- spinner --></svg>
    Save
</button>
```

Tailwind の状態バリアントと任意のセレクタの詳細については、[Tailwind CSS ドキュメント](https://tailwindcss.com/docs/hover-focus-and-other-states)を参照してください。

## wire:loading に対する利点

`data-loading` 属性のアプローチは、従来の `wire:loading` ディレクティブに比べていくつかの利点を提供します。

1. **ターゲット指定が不要**: `wire:target` で対象のアクションを指定する必要がよくある `wire:loading` とは異なり、`data-loading` 属性はリクエストをトリガーした要素に自動的にスコープされます。

2. **より洗練されたスタイル設定**: Tailwind のバリアントシステムは、マークアップ内でローディング状態をスタイル設定するよりクリーンで宣言的な方法を提供します。

3. **イベントに対応**: 他のコンポーネントが処理するイベントをディスパッチする場合でもLivewireが属性を追加します。これは以前 `wire:loading` で実現するのが難しかったことです。

4. **優れた合成**: Tailwind バリアントによるスタイル設定は、他のユーティリティクラスや状態とよりよく合成されます。

## Tailwind 4 の要件

> [!info] 高度なバリアントには Tailwind v4+ が必要
> `in-data-loading:`、`has-data-loading:`、`peer-data-loading:`、および `not-data-loading:` バリアントには、Tailwind CSS v4 以上が必要です。Tailwind の以前のバージョンを使用している場合でも、`data-loading:` 構文または標準 CSS を使用して `data-loading` 属性をターゲットにできます。

## プレーン CSS での使用

Tailwind を使用していない場合は、標準 CSS で `data-loading` 属性をターゲットにできます。

```css
[data-loading] {
    opacity: 0.5;
}

button[data-loading] {
    background-color: #ccc;
}
```

CSS を使用して子要素をスタイル設定することもできます。

```css
[data-loading] .loading-text {
    display: inline;
}

[data-loading] .default-text {
    display: none;
}
```

## 関連項目

- **[wire:loading](/docs/4.x/wire-loading)** — リクエスト中に要素を表示/非表示にする
- **[アクション](/docs/4.x/actions)** — アクション処理中のフィードバックを表示する
- **[フォーム](/docs/4.x/forms)** — フォーム送信の進捗を示す
- **[遅延ロード](/docs/4.x/lazy)** — 遅延コンポーネントのローディング状態を表示する
