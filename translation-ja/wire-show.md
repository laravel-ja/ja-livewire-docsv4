
Livewire の `wire:show` ディレクティブを使用すると、式の評価結果に基づいて要素を簡単に表示/非表示にできます。

`wire:show` ディレクティブは、Blade での `@if` の使用とは異なり、要素を DOM から完全に削除するのではなく、CSS (`display: none`) を使用して要素の表示/非表示を切り替えます。つまり、要素はページに残ったまま非表示になるため、サーバへのラウンドトリップを必要とせずに、よりスムーズなトランジションを実現できます。

## 基本的な使用法

`wire:show` を使用して「Create Post」モーダルを切り替える実用的な例を次に示します。

```php
use Livewire\Component;
use App\Models\Post;

class CreatePost extends Component
{
    public $showModal = false;

    public $content = '';

    public function save()
    {
        Post::create(['content' => $this->content]);

        $this->reset('content');

        $this->showModal = false;
    }
}
```

```blade
<div>
    <button x-on:click="$wire.showModal = true">New Post</button>

    <div wire:show="showModal">
        <form wire:submit="save">
            <textarea wire:model="content"></textarea>

            <button type="submit">Save Post</button>
        </form>
    </div>
</div>
```

「Create New Post」ボタンをクリックすると、サーバへのラウンドトリップなしでモーダルが表示されます。投稿を正常に保存すると、モーダルが非表示になり、フォームをリセットします。

## トランジションの使用

`wire:show` を Alpine.js のトランジションと組み合わせることで、スムーズな表示/非表示アニメーションを作成できます。 `wire:show` は CSS の `display` プロパティのみを切り替えるため、Alpine の `x-transition` ディレクティブは完全に機能します。

```blade
<div>
    <button x-on:click="$wire.showModal = true">New Post</button>

    <div wire:show="showModal" x-transition.duration.500ms>
        <form wire:submit="save">
            <textarea wire:model="content"></textarea>
            <button type="submit">Save Post</button>
        </form>
    </div>
</div>
```

上記の Alpine.js のトランジションクラスは、モーダルの表示/非表示時にフェードとスケールのエフェクトを作成します。

[x-transitionの完全なドキュメントを見る →](https://alpinejs.dev/directives/transition)

## リファレンス

```blade
wire:show="expression"
```

このディレクティブには修飾子がありません。
