`@teleport`ディレクティブは、テンプレートの一部をコンポーネントの通常の配置場所とは異なるDOM上の位置にレンダします。

## 基本的な使い方

`@teleport`でコンテンツを囲み、CSSセレクタを使用してレンダ先を指定します。

```blade
<div>
    <div x-data="{ open: false }">
        <button @click="open = ! open">Toggle Modal</button>

        @teleport('body')
            <div x-show="open">
                Modal contents...
            </div>
        @endteleport
    </div>
</div>
```

モーダルのコンテンツは`<body>`要素の末尾にレンダします。

```html
<body>
    <!-- Page content... -->

    <div x-show="open">
        Modal contents...
    </div>
</body>
```

> [!info] 任意の有効なCSSセレクタ
> `@@teleport`のセレクタには、`document.querySelector()`に渡せる任意の文字列を指定できます。たとえば`'body'`、`'#modal-root'`、`'.modal-container'`などです。

## テレポートを使用する理由

テレポートは、親のスタイルやz-index値が適切なレンダリングを妨げる可能性がある、ネストしたモーダル、ドロップダウン、ポップオーバーに便利です。

**テレポートなし：**
```blade
<div style="z-index: 10;">
    <!-- Parent modal with z-index: 10 -->

    <div style="z-index: 20;">
        <!-- 子モーダルは親のスタッキングコンテキストを継承する-->
        <!-- バックドロップが親モーダルを適切に覆えない可能性がある-->
    </div>
</div>
```

**テレポートあり：**
```blade
<div style="z-index: 10;">
    <!-- 親モーダル-->

    @teleport('body')
        <div style="z-index: 20;">
            <!-- 子モーダルはbodyレベルの兄弟としてレンダされる-->
            <!-- バックドロップがすべてを適切に覆える-->
        </div>
    @endteleport
</div>
```

## 一般的なユースケース

**モーダルダイアログ：**
```blade
@teleport('body')
    <div class="fixed inset-0 bg-black/50" x-show="showModal">
        <div class="modal">
            <!-- Modal content... -->
        </div>
    </div>
@endteleport
```

**ドロップダウンメニュー：**
```blade
@teleport('body')
    <div class="absolute" x-show="open" style="top: {{ $top }}px; left: {{ $left }}px;">
        <!-- Dropdown items... -->
    </div>
@endteleport
```

**トースト通知：**
```blade
@teleport('#notifications-container')
    <div class="toast">
        {{ $message }}
    </div>
@endteleport
```

## 重要な制約

> [!warning] コンポーネントの外側にテレポートする必要があります
> Livewireはコンポーネントの外側へのHTMLのテレポートのみをサポートしています。同じコンポーネント内の別の要素にテレポートすることはできません。

> [!warning] 単一のルート要素が必要です
> `@@teleport`文の中には、単一のルート要素だけを含めてください。複数のルート要素はサポートされていません。

**有効：**
```blade
@teleport('body')
    <div>
        <h2>Title</h2>
        <p>Content</p>
    </div>
@endteleport
```

**無効：**
```blade
@teleport('body')
    <h2>Title</h2>
    <p>Content</p>
@endteleport
```

## Alpineによる実現

この機能は、内部で[Alpineの`x-teleport`ディレクティブ](https://alpinejs.dev/directives/teleport)を使用しています。

[テレポートするコンテンツの詳細はこちら →](/docs/4.x/teleport)

## リファレンス

```blade
@teleport(string $selector)
    <!-- Content -->
@endteleport
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$selector` | `string` | *required* | コンテンツをレンダする場所を指定するCSSセレクタ（例：`'body'`、`'#modal-root'`、`'.container'`） |
