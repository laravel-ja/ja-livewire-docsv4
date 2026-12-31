`#[Title]` 属性は、フルページ Livewire コンポーネントのページタイトルを設定します。

## 基本的な使い方

フルページコンポーネントに `#[Title]` 属性を適用してタイトルを設定します。

```php
<?php // resources/views/pages/posts/⚡create.blade.php

use Livewire\Attributes\Title;
use Livewire\Component;

new #[Title('Create Post')] class extends Component { // [tl! highlight]
    public $title = '';
    public $content = '';

    public function save()
    {
        // Save post...
    }
};
?>

<div>
    <h1>Create a New Post</h1>

    <input type="text" wire:model="title" placeholder="Post title">
    <textarea wire:model="content" placeholder="Post content"></textarea>

    <button wire:click="save">Save Post</button>
</div>
```

ブラウザのタブは、ページタイトルとして "Create Post" を表示します。

## レイアウト設定

`#[Title]` 属性が機能するには、レイアウトファイルに `$title` 変数を含める必要があります。

```blade
<!-- resources/views/components/layouts/app.blade.php -->

<!DOCTYPE html>
<html>
<head>
    <title>{{ $title ?? 'My App' }}</title> <!-- [tl! highlight] -->
</head>
<body>
    {{ $slot }}
</body>
</html>
```

`?? 'My App'` は、タイトルを指定していない場合のフォールバックタイトルを提供します。

## 動的なタイトル

コンポーネントプロパティを使用した動的なタイトルには、`render()` メソッドで `title()` メソッドを使用します。

```php
<?php // resources/views/pages/posts/⚡edit.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    public function mount($id)
    {
        $this->post = Post::findOrFail($id);
    }

    public function render()
    {
        return $this->view()
            ->title("Edit: {$this->post->title}"); // [tl! highlight]
    }
};
?>

<div>
    <h1>Edit Post</h1>
    <!-- … -->
</div>
```

タイトルは投稿のタイトルを動的に含みます。

## レイアウトとの組み合わせ

`#[Title]` と `#[Layout]` は併用できます。

```php
<?php // resources/views/pages/posts/⚡create.blade.php

use Livewire\Attributes\Layout;
use Livewire\Attributes\Title;
use Livewire\Component;

new
#[Layout('layouts.admin')]
#[Title('Create Post')]
class extends Component {
    // …
};
```

このコンポーネントは、"Create Post" をタイトルとしてadminレイアウトを使用します。

## 使用する場合

`#[Title]` は次の場合に使用します。

* フルページコンポーネントを構築している場合
* クリーンで宣言的なタイトル定義を希望する場合
* タイトルが静的であるか、めったに変わらない場合
* SEOのベストプラクティスに従っている場合

`title()` メソッドは次の場合に使用します。

* タイトルがコンポーネントプロパティに依存する場合
* タイトルを動的に計算する必要がある場合
* タイトルがコンポーネントの状態に基づいて変わる場合

## 例: CRUDページ

CRUD操作全体のタイトルを示す完全な例は次のとおりです。

```php
<?php // resources/views/pages/posts/⚡index.blade.php

use Livewire\Attributes\Title;
use Livewire\Component;

new #[Title('All Posts')] class extends Component { };
```

```php
<?php // resources/views/pages/posts/⚡create.blade.php

use Livewire\Attributes\Title;
use Livewire\Component;

new #[Title('Create Post')] class extends Component { };
```

```php
<?php // resources/views/pages/posts/⚡edit.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    public function render()
    {
        return $this->view()->title("Edit: {$this->post->title}");
    }
};
```

```php
<?php // resources/views/pages/posts/⚡show.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    public function render()
    {
        return $this->view()->title($this->post->title);
    }
};
```

各ページには、ユーザーエクスペリエンスとSEOを向上させる、文脈に適したタイトルがあります。

## SEOの考慮事項

ページタイトルを適切に設定することは、SEOにとって非常に重要です。

* **説明的にする** - "Edit Post: Getting Started with Laravel" は "Edit" より優れています
* **簡潔にする** - 検索結果での切り捨てを避けるため、50〜60文字を目指します
* **キーワードを含める** - 検索エンジンがページのコンテンツを理解するのに役立てます
* **一意にする** - 各ページには異なるタイトルを付ける必要があります

## フルページコンポーネント専用

> [!info] フルページコンポーネント専用
> `#[Title]` 属性は、ルート経由でアクセスするフルページコンポーネントでのみ機能します。他のビュー内でレンダした通常のコンポーネントはタイトルを使用しません。親ページのタイトルを継承します。

## さらに詳しく

フルページコンポーネント、レイアウト、ルーティングの詳細については、[ページのドキュメント](/docs/4.x/pages#setting-a-page-title)を参照してください。

## リファレンス

```php
#[Title(
    string $content,
)]
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$content` | `string` | *required* | ブラウザのタイトルバーに表示するテキスト |
