Livewireを使用すると、テンプレートの一部をページ上のDOMの別の場所に*teleport*（テレポート）できます。

これは、ネストしたダイアログなどに役立ちます。あるダイアログを別のダイアログの中にネストする場合、親モーダルのz-indexがネストしたモーダルに適用されます。これにより、背景やオーバーレイのスタイリングに問題が発生する可能性があります。この問題を回避するために、Livewireの`@teleport`ディレクティブを使用して、ネストした各モーダルをレンダリング済みのDOM内で兄弟としてレンダリングできます。

この機能は、[Alpineの `x-teleport` ディレクティブ](https://alpinejs.dev/directives/teleport) が実現しています。

## 基本的な使い方

テンプレートの一部をDOMの別の場所に*teleport*するには、Livewireの`@teleport`ディレクティブで囲みます。

以下は、`@teleport`を使用して、モーダルダイアログの内容をページの`<body>`要素の最後にレンダリングする例です。

```blade
<div>
    <!-- Modal -->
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

> [!info]
> `@@teleport`セレクタには、通常`document.querySelector()`などに渡す任意の文字列を指定できます。
>
> `document.querySelector()`の詳細については、[MDNドキュメント](https://developer.mozilla.org/en-US/docs/Web/API/Document/querySelector)を参照してください。

これで、上記のLivewireテンプレートをページにレンダリングすると、モーダルの*内容*部分を`<body>`の最後にレンダリングします。

```html
<body>
    <!-- … -->

    <div x-show="open">
        Modal contents...
    </div>
</body>
```

> [!warning] コンポーネントの外側にteleportする必要があります
> Livewireは、HTMLをコンポーネントの外部にteleportすることのみをサポートしています。たとえば、モーダルを`<body>`タグにteleportするのは問題ありませんが、コンポーネント内の別の要素にteleportすることはできません。

> [!warning] teleportは単一のルート要素でのみ機能します
> `@@teleport`ステートメント内には、単一のルート要素のみを含めるようにしてください。
