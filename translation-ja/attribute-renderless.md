`#[Renderless]`属性は、アクションを呼び出したときにLivewireライフサイクルのレンダフェーズをスキップし、コンポーネントのビューを変更しないアクションのパフォーマンスを改善します。

## 基本的な使い方

コンポーネントを再レンダする必要がないアクションメソッドに`#[Renderless]`属性を適用します。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Attributes\Renderless;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    public function mount(Post $post)
    {
        $this->post = $post;
    }

    #[Renderless] // [tl! highlight]
    public function incrementViewCount()
    {
        $this->post->incrementViewCount();
    }
};
```

```blade
<div>
    <h1>{{ $post->title }}</h1>
    <p>{{ $post->content }}</p>

    <div wire:intersect="incrementViewCount"></div>
</div>
```

上記の例では、ユーザーが最下部までスクロールしたときに`wire:intersect`を使用して`incrementViewCount()`を呼び出しています。`#[Renderless]`を適用しているため、ビューカウントを記録しますが、テンプレートは再レンダせず、ページのどの部分も影響を受けません。

## 使用するタイミング

次のようなアクションには`#[Renderless]`を使用します。

* バックエンドの操作（ログ、分析、トラッキング）のみを実行する
* レンダしたビューに影響するプロパティを変更しない
* 不要な再レンダを発生させずに頻繁に実行する必要がある

一般的なユースケースには次のものがあります。
* ユーザーの操作（クリック、スクロール、ページ滞在時間）のトラッキング
* 分析イベントの送信
* カウンタやメトリクスの更新
* バックグラウンド操作の実行

## 代替の方法

### skipRender()を使用する

条件付きでレンダをスキップする必要がある場合や、属性を使用したくない場合は、アクション内で`skipRender()`を直接呼び出すことができます。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    public function incrementViewCount()
    {
        $this->post->incrementViewCount();

        $this->skipRender(); // [tl! highlight]
    }
};
```

### .renderless修飾子を使用する

要素から直接レンダをスキップするには、`.renderless`修飾子を使用することもできます。

```blade
<button type="button" wire:click.renderless="incrementViewCount">
    Track View
</button>
```

この方法は、メソッドに属性を追加したくない一時的なケースに便利です。

## 詳細情報

アクションとパフォーマンス最適化の詳細については、[アクションのドキュメント](/docs/4.x/actions#skipping-re-renders)を参照してください。
