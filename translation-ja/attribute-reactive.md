`#[Reactive]` 属性を使用すると、親コンポーネントが渡す値を変更したときに、子コンポーネントのプロパティが自動的に更新されます。

## 基本的な使い方

親の変更に反応させたいプロパティには、`#[Reactive]` 属性を適用します。

```php
<?php // resources/views/components/⚡todo-count.blade.php

use Livewire\Attributes\Reactive;
use Livewire\Attributes\Computed;
use Livewire\Component;

new class extends Component {
    #[Reactive] // [tl! highlight]
    public $todos;

    #[Computed]
    public function count()
    {
        return $this->todos->count();
    }
};
?>

<div>
    Count: {{ $this->count }}
</div>
```

これで、親コンポーネントがtodoを追加または削除すると、子コンポーネントは自動的に更新し、新しいカウントを反映します。

## デフォルトでプロップがリアクティブでない理由

デフォルトでは、Livewireのプロップは**リアクティブではありません**。親コンポーネントが更新されると、Livewireはサーバへ親の状態のみを送信し、子の状態は送信しません。これによりデータ転送量が最小限になり、パフォーマンスが向上します。

`#[Reactive]` がない場合の動作は次のとおりです。

```php
<?php // resources/views/components/⚡todos.blade.php

use Livewire\Component;

new class extends Component {
    public $todos = [];

    public function addTodo($text)
    {
        $this->todos[] = ['text' => $text];
        // $todosプロパティを持つ子コンポーネントは自動的に更新されない
    }
};
?>

<div>
    <livewire:todo-count :$todos />

    <button wire:click="addTodo('New task')">Add Todo</button>
</div>
```

子の `$todos` プロパティに `#[Reactive]` がない場合、親でtodoを追加しても子のカウントは更新されません。

## 仕組み

`#[Reactive]` を追加すると、次のようになります。

1. 親が自身の `$todos` プロパティを更新する
2. 親がレスポンス時に新しい `$todos` 値を子に送信する
3. 子コンポーネントが新しい値で自動的に再レンダする

これにより、VueやReactのようなフロントエンドフレームワークと同様の「リアクティブ」な関係が生まれます。

## パフォーマンスの考慮事項

> [!warning] リアクティブプロパティは控えめに使用する
> リアクティブプロパティは、親が更新されるたびにサーバとクライアント間で追加データを送信する必要があります。ユースケースに必要な場合にのみ `#[Reactive]` を使用してください。

**使用すべき場合:**
* 子コンポーネントが親で変化するデータを表示する場合
* 子が親の状態と同期している必要がある場合
* 密結合な親子関係を構築している場合

**使用すべきでない場合:**
* 親が初期データを一度だけ渡し、その後変更しない場合
* 子が独自の独立した状態を管理している場合
* パフォーマンスが重要で、更新が不要な場合

## 例: ライブ検索結果

リアクティブな結果を持つ検索コンポーネントの実用的な例を次に示します。

```php
<?php // resources/views/components/⚡search.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public $query = '';

    public function posts()
    {
        return Post::where('title', 'like', "%{$this->query}%")->get();
    }
};
?>

<div>
    <input type="text" wire:model.live="query" placeholder="Search posts...">

    <livewire:search-results :posts="$this->posts()" /> <!-- [tl! highlight] -->
</div>
```

```php
<?php // resources/views/components/⚡search-results.blade.php

use Livewire\Attributes\Reactive;
use Livewire\Component;

new class extends Component {
    #[Reactive] // [tl! highlight]
    public $posts;
};
?>

<div>
    @foreach($posts as $post)
        <div wire:key="{{ $post->id }}">{{ $post->title }}</div>
    @endforeach
</div>
```

ユーザーが入力すると親の `$posts` が変化し、子の結果が自動的に更新されます。

## 代替手段: イベント

疎結合なコンポーネントには、リアクティブなプロップの代わりにイベントの使用を検討してください。

```php
// Parent dispatches event
$this->dispatch('todos-updated', todos: $this->todos);

// Child listens for event
#[On('todos-updated')]
public function handleTodosUpdate($todos)
{
    $this->todos = $todos;
}
```

イベントはより柔軟ですが、コンポーネント間の明示的な通信が必要です。

## さらに詳しく

親子間の通信とコンポーネントアーキテクチャの詳細については、[コンポーネントのネストのドキュメント](/docs/4.x/nesting#reactive-props)を参照してください。
