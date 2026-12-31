`#[Computed]` 属性を使用すると、リクエスト中に結果をキャッシュする派生プロパティを作成でき、コストのかかる操作に複数回アクセスする場合にパフォーマンス上の利点が得られます。

## 基本的な使い方

`#[Computed]` 属性を任意のメソッドに適用すると、そのメソッドが結果をキャッシュするプロパティになります。

```php
<?php // resources/views/components/user/⚡show.blade.php

use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\User;

new class extends Component {
    public $userId;

    #[Computed] // [tl! highlight]
    public function user()
    {
        return User::find($this->userId);
    }

    public function follow()
    {
        Auth::user()->follow($this->user);
    }
};
```

```blade
<div>
    <h1>{{ $this->user->name }}</h1>
    <span>{{ $this->user->email }}</span>

    <button wire:click="follow">Follow</button>
</div>
```

`user()` メソッドは、`$this->user` を使ってプロパティのようにアクセスします。最初に呼び出したときに結果をキャッシュし、リクエストの残りの間は再利用します。

> [!info] テンプレートでは `$this` を使用する必要があります
> 通常のプロパティとは異なり、算出プロパティはテンプレート内で `$this` を介してアクセスする必要があります。たとえば、`$this->posts` を `$posts` の代わりに使用します。

## パフォーマンス上の利点

算出プロパティはリクエストの間、結果をキャッシュします。`$this->posts` に複数回アクセスしても、基になるメソッドは1回しか実行されません。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;

new class extends Component {
    #[Computed] // [tl! highlight]
    public function posts()
    {
        return Auth::user()->posts; // データベースへのクエリは1回だけ
    }
};
```

これにより、パフォーマンスへの影響を心配することなく、派生した値に自由にアクセスできます。

## キャッシュの破棄

リクエスト中に基になるデータが変更された場合は、`unset()` を使ってキャッシュをクリアできます。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Auth::user()->posts;
    }

    public function createPost()
    {
        if ($this->posts->count() > 10) {
            throw new \Exception('Maximum post count exceeded');
        }

        Auth::user()->posts()->create(...);

        unset($this->posts); // キャッシュをクリア [tl! highlight]
    }
};
```

新しい投稿を作成した後、`unset($this->posts)` がキャッシュをクリアするため、次回のアクセスで更新後のデータを取得します。

## リクエスト間のキャッシュ

デフォルトでは、算出プロパティは単一のリクエスト内でのみキャッシュします。複数のリクエストにまたがってキャッシュするには、`persist` パラメータを使用します。

```php
#[Computed(persist: true)] // [tl! highlight]
public function user()
{
    return User::find($this->userId);
}
```

これは値を3600秒（1時間）キャッシュします。期間はカスタマイズできます。

```php
#[Computed(persist: true, seconds: 7200)] // 2 hours [tl! highlight]
```

## すべてのコンポーネント間でキャッシュ

アプリケーション内のすべてのコンポーネントインスタンス間でキャッシュした値を共有するには、`cache` パラメータを使用します。

```php
use Livewire\Attributes\Computed;
use App\Models\Post;

#[Computed(cache: true)] // [tl! highlight]
public function posts()
{
    return Post::all();
}
```

オプションでカスタムキャッシュキーを設定できます。

```php
#[Computed(cache: true, key: 'homepage-posts')] // [tl! highlight]
```

## 算出プロパティを使用するタイミング

算出プロパティは、特に次のような場合に便利です。

* **条件付きでコストのかかるデータにアクセスする** - テンプレートで実際に値を使用する場合にのみデータベースをクエリします
* **インラインテンプレートを使用する** - `render()` を介してデータを渡す機会がありません
* **renderメソッドを省略する** - v4の単一ファイルコンポーネントの規約に従います
* **同じ値に複数回アクセスする** - 自動キャッシュにより冗長なクエリを防ぎます

## 制限事項

> [!warning] Formオブジェクトではサポートされていません
> 算出プロパティは `Livewire\Form` オブジェクトでは使用できません。`$form->property` を介してアクセスしようとすると、エラーが発生します。

## 詳細情報

算出プロパティ、キャッシュ戦略、高度な使用例の詳細については、[算出プロパティのドキュメント](/docs/4.x/computed-properties)を参照してください。

## リファレンス

```php
#[Computed(
    bool $persist = false,
    int $seconds = 3600,
    bool $cache = false,
    ?string $key = null,
    mixed $tags = null,
)]
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$persist` | `bool` | `false` | 同じコンポーネントインスタンスについて、リクエストをまたいで値をキャッシュします |
| `$seconds` | `int` | `3600` | 値をキャッシュする期間（秒） |
| `$cache` | `bool` | `false` | すべてのコンポーネントインスタンス間で値をキャッシュします |
| `$key` | `?string` | `null` | カスタムキャッシュキー（指定しない場合は自動生成されます） |
| `$tags` | `mixed` | `null` | キャッシュタグ（タグをサポートするキャッシュドライバが必要です） |
