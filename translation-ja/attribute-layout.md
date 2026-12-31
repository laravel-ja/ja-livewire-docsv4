`#[Layout]`属性は、フルページコンポーネントが使用すべきBladeレイアウトを指定します。これにより、コンポーネントごとにレイアウトをカスタマイズできます。

## 基本的な使い方

特定のレイアウトを使用するには、フルページコンポーネントに`#[Layout]`属性を適用します。

```php
<?php // resources/views/pages/posts/⚡index.blade.php

use Livewire\Attributes\Layout;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new #[Layout('layouts::dashboard')] class extends Component { // [tl! highlight]
    #[Computed]
    public function posts()
    {
        return Post::all();
    }
};
?>

<div>
    <h1>Posts</h1>
    @foreach ($this->posts as $post)
        <div wire:key="{{ $post->id }}">{{ $post->title }}</div>
    @endforeach
</div>
```

このコンポーネントは、デフォルトの代わりに`resources/views/layouts/dashboard.blade.php`レイアウトを使用してレンダします。

## デフォルトのレイアウト

デフォルトでは、Livewireは`config/livewire.php`ファイルで指定したレイアウトを使用します。

```php
'component_layout' => 'layouts::app',
```

`#[Layout]`属性は、特定のコンポーネントでこのデフォルトを上書きします。

## レイアウトにデータを渡す

配列構文を使用して、レイアウトに追加のデータを渡すことができます。

```php
new #[Layout('layouts::dashboard', ['title' => 'Posts Dashboard'])] class extends Component { // [tl! highlight]
    // …
};
```

レイアウトファイルでは、`$title`変数が利用可能になります。

```blade
<!DOCTYPE html>
<html>
<head>
    <title>{{ $title ?? 'My App' }}</title>
</head>
<body>
    {{ $slot }}
</body>
</html>
```

## 別の方法：layout()メソッドを使う

属性の代わりに、`render()`メソッドで`layout()`メソッドを使用できます。

```php
<?php // resources/views/pages/posts/⚡index.blade.php

use Livewire\Component;

new class extends Component {
    public function render()
    {
        return $this->view()
            ->layout('layouts::dashboard', ['title' => 'Posts']); // [tl! highlight]
    }
};
```

`render()`メソッドを必要としない単一ファイルコンポーネントでは、属性を使う方法の方がすっきりします。

## ページごとに異なるレイアウトを使う

一般的なパターンは、アプリケーションのセクションごとに異なるレイアウトを使用することです。

```php
// Admin pages
new #[Layout('layouts::admin')] class extends Component { }

// Marketing pages
new #[Layout('layouts::marketing')] class extends Component { }

// Dashboard pages
new #[Layout('layouts::dashboard')] class extends Component { }
```

## 使用するタイミング

次のような場合に`#[Layout]`を使用します。

* アプリケーションに複数のレイアウトがある場合（管理画面、マーケティング、ダッシュボードなど）
* 特定のページにデフォルトとは異なるレイアウトが必要な場合
* フルページコンポーネントを構築している場合（通常のコンポーネントではない）
* レイアウト設定をコンポーネントの定義の近くに保ちたい場合

> [!info] フルページコンポーネント専用
> Livewireは`#[Layout]`属性をフルページコンポーネントにのみ適用します。他のビュー内でレンダする通常のコンポーネントはレイアウトを使用しません。

## さらに深く掘り下げる

フルページコンポーネントとレイアウトの詳細については、[Pagesドキュメント](/docs/4.x/pages#layouts)を参照してください。

## リファレンス

```php
#[Layout(
    string $name,
    array $params = [],
)]
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$name` | `string` | *必須* | 使用するBladeレイアウトの名前 |
| `$params` | `array` | `[]` | レイアウトに渡す追加データ |
