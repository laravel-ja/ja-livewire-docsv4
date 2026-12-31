`#[Session]`属性は、プロパティの値をユーザーのセッションに永続化し、ページの更新やナビゲーションをまたいで維持します。

## 基本的な使い方

セッションに永続化する必要がある任意のプロパティに`#[Session]`属性を適用します。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Livewire\Attributes\Session;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Session] // [tl! highlight]
    public $search = '';

    #[Computed]
    public function posts()
    {
        return $this->search === ''
            ? Post::all()
            : Post::where('title', 'like', "%{$this->search}%")->get();
    }
};
?>

<div>
    <input type="text" wire:model.live="search" placeholder="Search posts...">

    @foreach($this->posts as $post)
        <div wire:key="{{ $post->id }}">{{ $post->title }}</div>
    @endforeach
</div>
```

ユーザーが検索値を入力すると、ページを更新したり、別の場所に移動して戻ったりしても、検索値を保持します。

## 仕組み

プロパティが変わるたびに、Livewireは新しい値をユーザーのセッションに保存します。コンポーネントがロードされると、Livewireはセッションから値を取得し、その値でプロパティを初期化します。

これにより、URLを変更せずに永続的なユーザー体験を実現します。

## セッションとURLの比較

`#[Session]`と`#[Url]`はどちらもプロパティの値を永続化しますが、トレードオフが異なります。

| 機能 | `#[Session]` | `#[Url]` |
|---------|-------------|----------|
| リフレッシュをまたいで保持 | ✅ | ✅ |
| URLを共有しても保持 | ❌ | ✅ |
| URLをクリーンに保つ | ✅ | ❌ |
| ユーザーに表示 | ❌ | ✅ |
| 状態を共有可能 | ❌ | ✅ |

URLを煩雑にせずに永続化したい場合や、状態を共有可能にしたくない場合は`#[Session]`を使用します。

## カスタムセッションキー

デフォルトでは、Livewireはコンポーネント名とプロパティ名を使用してセッションキーを生成します。これをカスタマイズできます。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Livewire\Attributes\Session;
use Livewire\Component;

new class extends Component {
    #[Session(key: 'post_search')] // [tl! highlight]
    public $search = '';
};
```

Livewireは、キー`post_search`を使用してプロパティをセッションに保存します。

## 動的セッションキー

他のプロパティを使用してキーを動的に生成できます。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Livewire\Attributes\Session;
use Livewire\Component;
use App\Models\Author;

new class extends Component {
    public Author $author;

    #[Session(key: 'search-{author.id}')] // [tl! highlight]
    public $search = '';
};
```

`$author->id`が`4`の場合、セッションキーは`search-4`になります。これにより、作成者ごとに異なるセッション値を保持できます。

## 使用するタイミング

`#[Session]`は次のような場合に使用します。

* ユーザー設定（テーマ、言語、サイドバーの状態）を永続化する
* ページ間の移動をまたいでフィルタ/検索状態を維持する
* 更新時のデータ損失を防ぐためにフォームデータを保存する
* UI状態をユーザーごとに非公開に保つ
* クエリパラメータによるURLの煩雑化を避ける

## 例：ダッシュボードのフィルタ

ダッシュボードのフィルタを永続化する実践的な例を次に示します。

```php
<?php // resources/views/pages/⚡dashboard.blade.php

use Livewire\Attributes\Session;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Transaction;

new class extends Component {
    #[Session]
    public $dateRange = '30days';

    #[Session]
    public $category = 'all';

    #[Session]
    public $sortBy = 'date';

    #[Computed]
    public function transactions()
    {
        return Transaction::query()
            ->when($this->dateRange === '30days', fn($q) => $q->where('created_at', '>=', now()->subDays(30)))
            ->when($this->category !== 'all', fn($q) => $q->where('category', $this->category))
            ->orderBy($this->sortBy)
            ->get();
    }
};
?>

<div>
    <select wire:model.live="dateRange">
        <option value="7days">Last 7 days</option>
        <option value="30days">Last 30 days</option>
        <option value="year">This year</option>
    </select>

    <select wire:model.live="category">
        <option value="all">All categories</option>
        <option value="income">Income</option>
        <option value="expense">Expense</option>
    </select>

    <select wire:model.live="sortBy">
        <option value="date">Date</option>
        <option value="amount">Amount</option>
    </select>

    @foreach($this->transactions as $transaction)
        <div wire:key="{{ $transaction->id }}">{{ $transaction->description }}</div>
    @endforeach
</div>
```

ユーザーは好みのフィルタを設定でき、それらはセッションをまたいで、またページのリフレッシュやナビゲーションを通じてそのまま残ります。

## パフォーマンスに関する考慮事項

> [!warning] 大量のデータを保存しない
> Laravelはリクエストごとにセッションをメモリにロードします。ユーザーのセッションに大量のデータを保存すると、そのユーザーのアプリケーション全体の動作が遅くなります。大きなコレクションやオブジェクトの保存は避けてください。

**適切な使い方：**
* 単純な値（文字列、数値、真偽値）
* 小さな配列（フィルタオプション、設定）
* モデルID（モデル全体ではなく）

**不適切な使い方：**
* 大きなコレクション
* Eloquentモデルの全体
* バイナリデータやファイルの内容

> [!tip] 代替案：URLによる永続化
> 状態をURLで共有したりブックマーク可能にしたい場合は、`#[Session]`の代わりに[`#[Url]`属性](/docs/4.x/url)の使用を検討してください。セッションプロパティがURLをクリーンに保つ一方、URLパラメータはアドレスバーに状態を永続化します。

## リファレンス

```php
#[Session(
    ?string $key = null,
)]
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$key` | `?string` | `null` | カスタムセッションキー（指定しない場合は自動生成） |
