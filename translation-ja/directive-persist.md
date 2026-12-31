`@persist` ディレクティブは、`wire:navigate` を使用したページナビゲーション間で要素を保持し、その状態を維持して再初期化を回避します。

## 基本的な使い方

要素を `@persist` でラップし、一意の名前を指定すると、ページ訪問間でその要素を保持できます。

```blade
@persist('player')
    <audio src="{{ $episode->file }}" controls></audio>
@endpersist
```

同じ名前の永続化した要素を含む新しいページにナビゲートすると、Livewire は新しい要素を作成する代わりに既存の DOM 要素を再利用します。オーディオプレーヤの場合、再生が中断されずに継続することを意味します。

> [!tip] wire:navigateが必要
> `@@persist` ディレクティブは、Livewire の `wire:navigate` 機能がナビゲーションを処理する場合にのみ機能します。通常のページロードでは要素は保持されません。

## 一般的なユースケース

**オーディオ/ビデオプレーヤ**
```blade
@persist('podcast-player')
    <audio src="{{ $episode->audio_url }}" controls></audio>
@endpersist
```

**チャットウィジェット**
```blade
@persist('support-chat')
    <div id="chat-widget">
        <!-- Chat interface... -->
    </div>
@endpersist
```

**サードパーティウィジェット**
```blade
@persist('analytics-widget')
    <div id="analytics-dashboard">
        <!-- 初期化にコストがかかる複雑なウィジェット-->
    </div>
@endpersist
```

## レイアウトへの配置

永続化した要素は通常、Livewire コンポーネントの外側、一般的にはメインレイアウトに配置します。

```blade
<!-- resources/views/layouts/app.blade.php -->

<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">

        <title>{{ $title ?? config('app.name') }}</title>

        @vite(['resources/css/app.css', 'resources/js/app.js'])

        @livewireStyles
    </head>
    <body>
        <main>
            {{ $slot }}
        </main>

        @persist('player')
            <audio src="{{ $episode->file }}" controls></audio>
        @endpersist

        @livewireScripts
    </body>
</html>
```

## スクロール位置の保持

スクロール可能な永続化要素では、`wire:navigate:scroll` を追加してスクロール位置を維持します。

```blade
@persist('scrollable-list')
    <div class="overflow-y-scroll" wire:navigate:scroll>
        <!-- Scrollable content... -->
    </div>
@endpersist
```

## アクティブなリンクの強調表示

永続化した要素の内部では、アクティブなリンクを強調表示するために、サーバ側の条件分岐ではなく `wire:current` を使用します。

```blade
@persist('navigation')
    <nav>
        <a href="/dashboard" wire:navigate wire:current="font-bold">Dashboard</a>
        <a href="/posts" wire:navigate wire:current="font-bold">Posts</a>
        <a href="/users" wire:navigate wire:current="font-bold">Users</a>
    </nav>
@endpersist
```

[wire:current の詳細はこちら →](/docs/4.x/wire-current)

## 仕組み

`wire:navigate` でナビゲートする場合。
1. Livewire は、両方のページで一致する `@persist` 名を持つ要素を探します
2. 見つかった場合、既存の要素は新しいページの DOM に移動します
3. 要素の状態、イベントリスナ、Alpine データは保持されます

[ナビゲーションの詳細はこちら →](/docs/4.x/navigate)

## リファレンス

```blade
@persist(string $key)
    <!-- Content -->
@endpersist
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$key` | `string` | *required* | ページナビゲーション間で永続化する要素を識別する一意の名前 |
