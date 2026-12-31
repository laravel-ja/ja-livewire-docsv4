
Livewireの`wire:navigate`機能は、ページナビゲーションを大幅に高速化し、ユーザーにSPAのような体験を提供します。

このページは、`wire:navigate`ディレクティブの簡単なリファレンスです。より完全なドキュメントについては、[LivewireのNavigate機能に関するページ](/docs/4.x/navigate)を必ずお読みください。

以下は、`wire:navigate`をナビゲーションバーのリンクに追加する簡単な例です。

```blade
<nav>
    <a href="/" wire:navigate>Dashboard</a>
    <a href="/posts" wire:navigate>Posts</a>
    <a href="/users" wire:navigate>Users</a>
</nav>
```

ユーザーがこれらのリンクのいずれかをクリックすると、Livewireはクリックをインターセプトし、ブラウザによるページ全体の読み込みの代わりに、バックグラウンドでページを取得して現在のページと入れ替えます（これにより、ページナビゲーションがはるかに高速かつスムーズになります）。

`wire:navigate`は同一オリジンのページ訪問のみをインターセプトします。外部リンク、`_self`以外のターゲットを持つリンク、ダウンロードリンク、`mailto:`や`tel:`などのURLは、自動的にブラウザのデフォルト動作にフォールバックします。

## data-currentでアクティブなリンクをスタイル設定する

Livewireは、現在のページURLに一致するすべての`wire:navigate`リンクに`data-current`属性を自動的に追加します。これにより、追加のディレクティブなしでCSSやTailwindを使用して、アクティブなナビゲーションリンクをスタイル設定できます。

```blade
<nav>
    <a href="/" wire:navigate class="data-current:font-bold">Dashboard</a>
    <a href="/posts" wire:navigate class="data-current:font-bold">Posts</a>
    <a href="/users" wire:navigate class="data-current:font-bold">Users</a>
</nav>
```

Livewireは、ユーザーがページ間を移動する際に`data-current`属性を自動的に追加および削除します。[Navigateドキュメントでのアクティブリンクのハイライト](/docs/4.x/navigate#using-the-data-current-attribute)の詳細をお読みください。

## ホバー時にページをプリフェッチする

`.hover`修飾子を追加すると、Livewireはユーザーがリンクに60ミリ秒間ホバーするかフォーカスした後にページをプリフェッチします。これにより、マウスユーザーとキーボードユーザーの両方が、リンクをたどる前に余裕を持って準備できます。

```blade
<a href="/" wire:navigate.hover>Dashboard</a>
```

## さらに深く掘り下げる

この機能に関するより完全なドキュメントについては、[Livewireのnavigateドキュメントページ](/docs/4.x/navigate)をご覧ください。

## 関連情報

- **[ナビゲーション](/docs/4.x/navigate)** — SPAナビゲーションの完全ガイド
- **[ページ](/docs/4.x/pages)** — ルーティング可能なページコンポーネントを作成する
- **[@persist](/docs/4.x/directive-persist)** — ナビゲーション中に要素を永続化する

## リファレンス

```blade
wire:navigate
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.hover` | ユーザーがリンクにホバーまたはフォーカスするとページをプリフェッチする |
