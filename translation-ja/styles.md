Livewireでは、コンポーネント固有のスタイルを単一ファイルコンポーネントやマルチファイルコンポーネントに直接含めることができます。これらのスタイルを自動的にコンポーネントにスコープし、アプリケーションの他の部分に漏れるのを防ぎます。

このアプローチは、Livewireコンポーネントでの`<script>`タグの動作と同様であり、コンポーネントのPHP、HTML、JavaScript、CSSを1か所にまとめて管理する一貫した方法を提供します。

## スコープ付きスタイル

デフォルトでは、Livewireはコンポーネント内で定義したスタイルをそのコンポーネントにのみスコープします。つまり、同じセレクタがページの他の場所に存在している場合でも、CSSセレクタはコンポーネント内の要素にのみ影響します。

### 単一ファイルコンポーネント

単一ファイルコンポーネントのルートレベルに`<style>`タグを追加します。

```blade
<?php

use Livewire\Component;

new class extends Component {
    public $count = 0;

    public function increment()
    {
        $this->count++;
    }
};
?>

<div>
    <h1 class="title">Count: {{ $count }}</h1>
    <button class="btn" wire:click="increment">+</button>
</div>

<style>
.title {
    color: blue;
    font-size: 2rem;
}

.btn {
    background: indigo;
    color: white;
    padding: 0.5rem 1rem;
    border-radius: 0.25rem;
}
</style>
```

`.title`と`.btn`のスタイルは、このコンポーネント内の要素にのみ適用され、ページ上の同じクラスを持つ他の要素には適用されません。

### マルチファイルコンポーネント

マルチファイルコンポーネントの場合は、コンポーネントと同じ名前のCSSファイルを作成します。

```
resources/views/components/counter/
├── counter.php
├── counter.blade.php
└── counter.css          # Scoped styles
```

`counter.css`
```css
.title {
    color: blue;
    font-size: 2rem;
}

.btn {
    background: indigo;
    color: white;
    padding: 0.5rem 1rem;
    border-radius: 0.25rem;
}
```

## スコープの仕組み

Livewireは、コンポーネントのルート要素を対象とするセレクタでスタイルを自動的にラップします。内部では、LivewireがCSSネスティングを使用してCSSを変換します。

```css
/* 記述内容*/
.btn { background: blue; }

/* What gets served */
[wire\:name="counter"] {
    .btn { background: blue; }
}
```

これは、Livewireがすべてのコンポーネントのルート要素に追加する`wire:name`属性を利用しており、スタイルをそのコンポーネント内にのみ適用するようにします。

### コンポーネントのルートを対象にする

`&`セレクタを使用して、コンポーネントのルート要素自体を対象にできます。

```blade
<style>
& {
    border: 2px solid gray;
    padding: 1rem;
}

.title {
    margin-top: 0;
}
</style>
```

これにより、コンポーネントの最も外側の要素にボーダとパディングを追加します。

## グローバルスタイル

単一のコンポーネントにスコープするのではなく、グローバルに適用するスタイルが必要な場合があります。styleタグに`global`属性を追加します。

### 単一ファイルコンポーネント

```blade
<style global>
body {
    font-family: system-ui, sans-serif;
}

.prose {
    max-width: 65ch;
    line-height: 1.6;
}
</style>
```

### マルチファイルコンポーネント

`.global.css`拡張子のファイルを作成します。

```
resources/views/components/counter/
├── counter.php
├── counter.blade.php
├── counter.css           # Scoped styles
└── counter.global.css    # Global styles
```

## スコープ付きスタイルとグローバルスタイルの組み合わせ

同じコンポーネントでスコープ付きスタイルとグローバルスタイルの両方を使用できます。

```blade
<?php

use Livewire\Component;

new class extends Component {
    // …
};
?>

<div class="counter">
    <h1 class="title">My Counter</h1>
</div>

<style>
.title {
    color: blue;
}
</style>

<style global>
.counter-page-layout {
    display: grid;
    place-items: center;
}
</style>
```

## スタイルの重複排除

同じコンポーネントの複数のインスタンスが1つのページに表示されると、Livewireはスタイルを自動的に重複排除します。コンポーネントのインスタンス数に関係なく、スタイルを1回だけ読み込みます。

## コンポーネントスタイルを使用するタイミング

**スコープ付きスタイルを使う場合：**
- スタイルが単一のコンポーネントに固有である
- CSSクラス名の競合を避けたい
- 再利用可能で自己完結したコンポーネントを構築している

**グローバルスタイルを使う場合：**
- コンポーネントの外にある要素をスタイリングする必要がある
- 複数のコンポーネントで使用するユーティリティクラスを定義している
- サードパーティライブラリのスタイルを上書きしている

**外部スタイルシートには`@assets`を使う：**
- CDNからCSSを読み込む場合
- サードパーティライブラリのスタイルを含める場合

```blade
@assets
<link rel="stylesheet" href="https://cdn.example.com/library.css">
@endassets
```

## ブラウザのサポート

スコープ付きスタイルは[CSSネスティング](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_nesting)を使用しており、これはすべてのモダンブラウザ（Chrome 120+、Firefox 117+、Safari 17.2+）がサポートしています。古いブラウザをサポートする必要がある場合は、CSSプリプロセッサを使用するか、プリコンパイル済みのスタイルシートと`@assets`ディレクティブの使用を検討してください。

## 関連項目

- **[JavaScript](/docs/4.x/javascript)** - コンポーネントでのJavaScriptの使用
- **[コンポーネント](/docs/4.x/components)** - コンポーネントの形式と構成
- **[Alpine](/docs/4.x/alpine)** - Alpine.jsによるクライアントサイドのインタラクティビティ
