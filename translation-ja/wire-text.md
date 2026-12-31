
`wire:text` は、コンポーネントのプロパティまたは式に基づいて、要素のテキストコンテンツを動的に更新するディレクティブです。Bladeの `{{ }}` 構文を使用するのとは異なり、`wire:text` はコンポーネントを再レンダリングするためのネットワークラウンドトリップを必要とせずにコンテンツを更新します。

Alpineの `x-text` ディレクティブに精通している場合、この2つは基本的に同じです。

## 基本的な使い方

`wire:text` を使用して、ネットワークラウンドトリップを待たずに Livewire プロパティの更新を楽観的に表示する例を次に示します。

```php
use Livewire\Component;
use App\Models\Post;

class ShowPost extends Component
{
    public Post $post;

    public $likes;

    public function mount()
    {
        $this->likes = $this->post->like_count;
    }

    public function like()
    {
        $this->post->like();

        $this->likes = $this->post->fresh()->like_count;
    }
}
```

```blade
<div>
    <button x-on:click="$wire.likes++" wire:click="like">❤️ Like</button>

    Likes: <span wire:text="likes"></span>
</div>
```

ボタンをクリックすると、`$wire.likes++` は `wire:text` を介して表示しているカウントを即座に更新し、`wire:click="like"` はバックグラウンドで変更をデータベースに保存します。

このパターンにより、`wire:text` は Livewire で楽観的な UI を構築するのに最適です。

## リファレンス

```blade
wire:text="expression"
```

このディレクティブには修飾子がありません。
