
`wire:cloak` は、Livewire の初期化が完全に終わるまで、ページ読み込み時に要素を非表示にするディレクティブです。これは、Livewire の初期化が終わる前にページが読み込まれる際に発生する可能性のある「スタイルのないコンテンツのちらつき（flash of unstyled content）」を防ぐのに役立ちます。

## 基本的な使い方

`wire:cloak` を使用するには、ページ読み込み時に非表示にする要素にディレクティブを追加します。

```blade
<div wire:cloak>
    <!-- このコンテンツは、Livewire が完全にロードされるまで非表示になります -->
</div>
```

### 動的なコンテンツ

`wire:cloak` は、`wire:show` を使用して表示または非表示にする要素など、初期化されていない動的なコンテンツをユーザーに表示させたくない場合に特に役立ちます。

```blade
<div>
    <div wire:show="starred" wire:cloak>
        <!-- 黄色の星のアイコン... -->
    </div>

    <div wire:show="!starred" wire:cloak>
        <!-- 灰色の星のアイコン... -->
    </div>
</div>
```

上記の例では、`wire:cloak` がない場合、Livewire の初期化が終わる前に両方のアイコンが表示されます。ただし、`wire:cloak` を使用すると、初期化が終わるまで両方の要素が非表示になります。

## リファレンス

```blade
wire:cloak
```

このディレクティブには修飾子はありません。
