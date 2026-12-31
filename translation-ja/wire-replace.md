
LivewireのDOM diffing は、ページ上の既存の要素を更新するのに役立ちますが、要素の内部状態をリセットするために、一部の要素を最初からレンダし直す必要がある場合があります。

このような場合、`wire:replace` ディレクティブを使用すると、要素の子要素のDOM diffing をスキップし、代わりにコンテンツをサーバからの新しい要素で完全に置き換えるようLivewireに指示できます。

これは、サードパーティのJavaScriptライブラリやカスタムWebコンポーネントを扱う場合、または要素の再利用が状態を維持する際に問題を引き起こす可能性がある場合に最も役立ちます。

以下は、shadow DOMを持つWebコンポーネントを `wire:replace` でラップし、Livewireが要素を完全に置き換えることで、カスタム要素が自身のライフサイクルを処理できるようにする例です。

```blade
<form>
    <!-- … -->

    <div wire:replace>
        <!-- This custom element would have its own internal state -->
        <json-viewer>@json($someProperty)</json-viewer>
    </div>

    <!-- … -->
</form>
```

`wire:replace.self` を使用すると、ターゲット要素とすべての子要素を置き換えるようにLivewireに指示することもできます。

```blade
<div x-data="{open: false}" wire:replace.self>
  <!-- 各レンダで "open" 状態が false にリセットされることを保証-->
</div>
```

## リファレンス

```blade
wire:replace
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.self` | 子要素だけでなく要素自体とすべての子要素を置き換える |
