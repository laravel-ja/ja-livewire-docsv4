
`wire:current` ディレクティブを使用すると、ページ上の現在アクティブなリンクを簡単に検出してスタイルを設定できます。

> [!tip] 代わりにdata-currentの使用を検討してください
> Livewireは、現在のページに一致するすべての`wire:navigate`リンクに`data-current`属性を自動的に追加します。`wire:current`ディレクティブを使用しなくても、Tailwindの`data-current:`バリアントまたはCSSでこれらのリンクを直接スタイル設定できます。[自動data-currentの詳細はこちら →](/docs/4.x/navigate#using-the-data-current-attribute)

`wire:current` をナビゲーションバーのリンクに追加して、現在アクティブなリンクのフォントウェイトを強くする簡単な例を次に示します。

```blade
<nav>
    <a href="/dashboard" ... wire:current="font-bold text-zinc-800">Dashboard</a>
    <a href="/posts" ... wire:current="font-bold text-zinc-800">Posts</a>
    <a href="/users" ... wire:current="font-bold text-zinc-800">Users</a>
</nav>
```

これで、ユーザーが `/posts` にアクセスすると、"Posts" リンクは他のリンクよりも強いフォントで表示されます。

`wire:current` は `wire:navigate` リンクとページ変更でそのまま機能し、指定したクラスに加えて、一致するリンクに `data-current` 属性を自動的に追加することに注意してください。

## 完全一致

デフォルトでは、`wire:current` は部分一致戦略を使用します。つまり、リンクと現在のページが URL のパスの先頭部分を共有している場合に適用します。

たとえば、リンクが `/posts` で、現在のページが `/posts/1` の場合、`wire:current` ディレクティブを適用します。

完全一致を使用する場合は、`.exact` 修飾子をディレクティブに追加できます。

ユーザーが `/posts` にアクセスしたときに "Dashboard" リンクを強調表示しないようにするために、完全一致を使用する例を次に示します。

```blade
<nav>
    <a href="/" wire:current.exact="font-bold">Dashboard</a>
</nav>
```

## 厳密な一致

デフォルトでは、`wire:current` は比較から末尾のスラッシュ (`/`) を削除します。

この動作を無効にして、厳密なパス文字列の比較を強制する場合は、`.strict` 修飾子を追加できます。

```blade
<nav>
    <a href="/posts/" wire:current.strict="font-bold">Dashboard</a>
</nav>
```

## トラブルシューティング

`wire:current` が現在のリンクを正しく検出しない場合は、以下を確認してください。

* ページに少なくとも 1 つの Livewire コンポーネントがあるか、レイアウトに `@livewireScripts` をハードコードしていること
* リンクに `href` 属性があること

## リファレンス

```blade
wire:current="classes"
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.exact` | 部分一致ではなく完全一致を使用する |
| `.strict` | 末尾のスラッシュを含めた厳密なパス比較を強制する |
