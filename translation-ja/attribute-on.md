`#[On]`属性を使用すると、コンポーネントはイベントをリッスンし、そのイベントがディスパッチされたときにメソッドを実行できます。

## 基本的な使い方

イベントがディスパッチされたときに呼び出すメソッドに、`#[On]`属性を適用します。

```php
<?php // resources/views/components/⚡dashboard.blade.php

use Livewire\Attributes\On;
use Livewire\Component;

new class extends Component {
    #[On('post-created')] // [tl! highlight]
    public function updatePostList($title)
    {
        session()->flash('status', "New post created: {$title}");
    }
};
```

別のコンポーネントが`post-created`イベントをディスパッチすると、Livewireが`updatePostList()`メソッドを自動的に呼び出します。

## イベントのディスパッチ

リスナをトリガーするイベントをディスパッチするには、`dispatch()`メソッドを使用します。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public $title = '';

    public function save()
    {
        $post = Post::create(['title' => $this->title]);

        $this->dispatch('post-created', title: $post->title); // [tl! highlight]

        return redirect('/posts');
    }
};
```

`post-created`イベントは、`#[On('post-created')]`で修飾したすべてのメソッドをトリガーします。

## リスナへのデータの受け渡し

イベントは名前付きパラメータとしてデータを渡せます。

```php
// 複数パラメータでディスパッチ
$this->dispatch('post-updated', id: $post->id, title: $post->title);
```

```php
// リッスンしてパラメータを受け取る
#[On('post-updated')]
public function handlePostUpdate($id, $title)
{
    // Use $id and $title...
}
```

## 動的なイベント名

スコープ付きのリッスンのために、イベント名にコンポーネントプロパティを使用できます。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Attributes\On;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    #[On('post-updated.{post.id}')] // [tl! highlight]
    public function refreshPost()
    {
        $this->post->refresh();
    }
};
```

`$post->id`が`3`の場合、`post-updated.3`イベントのみをリッスンし、他の投稿の更新は無視します。

## 複数のイベントリスナ

1つのメソッドで複数のイベントをリッスンできます。

```php
#[On('post-created')]
#[On('post-updated')]
#[On('post-deleted')]
public function refreshStats()
{
    // Refresh statistics when any post changes
}
```

## ブラウザイベントのリッスン

JavaScriptがディスパッチしたブラウザイベントもリッスンできます。

```php
#[On('user-logged-in')]
public function handleUserLogin()
{
    // Handle login...
}
```

```javascript
// From JavaScript
window.dispatchEvent(new CustomEvent('user-logged-in'));
```

## 代替方法：テンプレートでのリッスン

属性を使用する代わりに、Bladeテンプレート内の子コンポーネントで直接イベントをリッスンできます。

```blade
<livewire:post.edit @saved="$refresh" />
```

これは`post.edit`子コンポーネントからの`saved`イベントをリッスンし、ディスパッチされたときに親をリフレッシュします。

特定のメソッドを呼び出すこともできます。

```blade
<livewire:post.edit @saved="handleSave($event.id)" />
```

## 使用するタイミング

以下の場合に`#[On]`を使用します。

* あるコンポーネントが別のコンポーネントのアクションに反応する必要がある
* リアルタイムの通知や更新を実装する
* イベントを介して通信する疎結合なコンポーネントを構築する
* ブラウザイベントやLaravel Echoイベントをリッスンする
* 外部の変更が発生したときにデータをリフレッシュする

## 例：リアルタイム通知

新しい通知をリッスンする通知ベルの実用的な例を以下に示します。

```php
<?php // resources/views/components/⚡notification-bell.blade.php

use Livewire\Attributes\On;
use Livewire\Component;

new class extends Component {
    public $unreadCount = 0;

    public function mount()
    {
        $this->unreadCount = auth()->user()->unreadNotifications()->count();
    }

    #[On('notification-sent')] // [tl! highlight]
    public function incrementCount()
    {
        $this->unreadCount++;
    }

    #[On('notifications-read')] // [tl! highlight]
    public function resetCount()
    {
        $this->unreadCount = 0;
    }
};
?>

<button class="relative">
    <svg><!-- Bell icon --></svg>
    @if($unreadCount > 0)
        <span class="absolute -top-1 -right-1 bg-red-500 text-white rounded-full px-2 py-1 text-xs">
            {{ $unreadCount }}
        </span>
    @endif
</button>
```

他のコンポーネントがイベントをディスパッチして通知数を更新できます。

```php
// アプリ内のどこからでも
$this->dispatch('notification-sent');
```

## 詳細情報

イベント、特定のコンポーネントへのディスパッチ、Laravel Echoとの統合の詳細については、[イベントのドキュメント](/docs/4.x/events)を参照してください。

## リファレンス

```php
#[On(
    string $event,
)]
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$event` | `string` | *required* | リッスンするイベントの名前 |
