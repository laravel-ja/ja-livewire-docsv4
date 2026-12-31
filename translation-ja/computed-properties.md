Computed properties は、Livewire で「派生した」プロパティを作成する方法です。Eloquent モデルのアクセサのように、computed properties を使用すると、値にアクセスし、リクエスト中の後続のアクセスのためにメモ化できます。

Computed properties は、コンポーネントの public プロパティと組み合わせて使用すると特に便利です。

## 基本的な使い方

Computed property を作成するには、Livewire コンポーネント内の任意のメソッドの上に `#[Computed]` 属性を追加します。属性をメソッドに追加すると、他のプロパティと同様にアクセスできます。

> [!warning] 属性クラスをインポートしてください
> 必ず属性クラスをインポートしてください。たとえば、以下の `#[Computed]` 属性には、次のインポートが必要です: `use Livewire\Attributes\Computed;`。

たとえば、以下は `$userId` というプロパティに基づいて `User` Eloquent モデルにアクセスするために、`user()` という名前の computed property を使用する `show-user` コンポーネントです。

```php
<?php // resources/views/components/⚡show-user.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\User;

new class extends Component {
    public $userId;

    #[Computed]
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

`#[Computed]` 属性を `user()` メソッドに追加しているため、その値にはコンポーネント内の他のメソッドや Blade テンプレート内からアクセスできます。

> [!info] テンプレート内で `$this` を使用する必要があります
> 通常のプロパティとは異なり、computed properties はコンポーネントのテンプレート内で直接利用できません。代わりに、`$this` オブジェクトでアクセスする必要があります。たとえば、`posts()` という名前の computed property は、テンプレート内で `$this->posts` を介してアクセスする必要があります。

> [!warning] Computed properties は `Livewire\Form` オブジェクトではサポートされていません。
> [Form](https://livewire.laravel.com/docs/forms) 内で Computed property を使用しようとすると、$form->property 構文を使用して blade でプロパティにアクセスしようとしたときにエラーが発生します。

## パフォーマンス上の利点

そもそもなぜ Computed properties を使うのでしょうか？メソッドを直接呼び出せばよいのではないでしょうか？

メソッドを computed property としてアクセスすると、メソッドを呼び出すよりもパフォーマンス上の利点があります。内部的には、computed property を初めて実行すると、Livewire は返した値をメモ化します。これにより、リクエスト内の後続のアクセスは、複数回実行する代わりに、メモ化した値を返します。

これにより、派生した値に自由にアクセスでき、パフォーマンスへの影響を心配する必要がありません。

> [!warning] Livewire は computed properties を、単一のリクエストに対してのみメモ化します
> Livewire が computed properties をページ上の Livewire コンポーネントの有効期間全体にわたってメモ化するというのはよくある誤解です。ただし、実際はそうではありません。代わりに、Livewire は単一のコンポーネントリクエストの間だけ結果をメモ化します（リクエスト間で永続化することはありません）。これは、computed property メソッドに高コストなデータベースクエリが含まれている場合、Livewire コンポーネントが更新を行うたびにそのクエリを実行することを意味します。

### メモの破棄

次の問題のあるシナリオを検討してください。
1) 特定のプロパティまたはデータベースの状態に依存する computed property にアクセスする
2) 基になるプロパティまたはデータベースの状態が変化する
3) プロパティのメモ化した値が古くなり、再計算する必要がある

格納したメモをクリア、または「破棄」するには、PHP の `unset()` 関数を使用できます。

以下は、`createPost()` というアクションの例です。このアクションは、アプリケーションで新しい投稿を作成することで `posts()` computed の値を古くします。つまり、新しく追加した投稿を含めるために、computed property `posts()` を再計算する必要があります。

```php
<?php // resources/views/components/⚡show-posts.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;

new class extends Component {
    public function createPost()
    {
        if ($this->posts->count() > 10) {
            throw new \Exception('Maximum post count exceeded');
        }

        Auth::user()->posts()->create(...);

        unset($this->posts); // [tl! highlight]
    }

    #[Computed]
    public function posts()
    {
        return Auth::user()->posts;
    }

    // …
};
```

上記のコンポーネントでは、`createPost()` メソッドが新しい投稿を作成する前に `$this->posts` にアクセスするため、新しい投稿を作成する前に Livewire は computed property をメモ化します。ビュー内でアクセスしたときに `$this->posts` が最新の内容を含むようにするため、`unset($this->posts)` を使用してメモをクリアします。

### リクエスト間のキャッシュ

> [!tip] メモ化とキャッシュの違い
> これまでに説明したメモ化は、単一のリクエストの間だけ有効です。複数のリクエストにまたがって値を保持する必要がある場合は、実際の Laravel のキャッシュを使用する必要があります。

computed property の値を、リクエストごとにクリアするのではなく、Livewire コンポーネントの有効期間にわたってキャッシュしたい場合があります。このような場合は、[Laravel のキャッシュユーティリティ](https://laravel.com/docs/cache#retrieve-store) を使用できます。

以下は、`userName()` という名前の computed property の例です。ここでは、Eloquent クエリを直接実行する代わりに、クエリを `Cache::remember()` でラップして、今後のリクエストがクエリを再実行するのではなく Laravel のキャッシュから名前を取得するようにします。

```php
<?php // resources/views/components/⚡show-user.blade.php

use Illuminate\Support\Facades\Cache;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\User;

new class extends Component {
    public $userId;

    #[Computed]
    public function userName()
    {
        $key = 'user-name'.$this->getId();
        $seconds = 3600; // 1時間

        return Cache::remember($key, $seconds, function () {
            return User::find($this->userId)->name;
        });
    }

    // …
};
```

Livewire コンポーネントの各ユニークなインスタンスにはユニークな ID があるため、`$this->getId()` を使用して、この同じコンポーネントインスタンスの将来のリクエストにのみ適用するユニークなキャッシュキーを生成できます。

ただし、お気づきかもしれませんが、このコードのほとんどは予測可能であり、簡単に抽象化できます。このため、Livewire の `#[Computed]` 属性は、便利な `persist` パラメータを用意しています。メソッドに `#[Computed(persist: true)]` を適用すると、追加のコードなしで同じ結果を得ることができます。

```php
use Livewire\Attributes\Computed;
use App\Models\User;

#[Computed(persist: true)]
public function userName()
{
    return User::find($this->userId)->name;
}
```

上記の例では、コンポーネントから `$this->userName` にアクセスすると、ページ上の Livewire コンポーネントの期間中、キャッシュ済みのままになります。これは、実際の Eloquent クエリを 1 回だけ実行することを意味します。

Livewire は、永続化した値を 3600 秒（1 時間）キャッシュします。 `#[Computed]` 属性に追加の `seconds` パラメータを渡すことで、このデフォルトをオーバーライドできます。

```php
#[Computed(persist: true, seconds: 7200)]
```

> [!warning] Laravel 13 でのオブジェクトのキャッシュ
> 新しい Laravel 13 アプリケーションでは、キャッシュから明示的に許可した PHP クラスのみをアンシリアライズします。永続化またはキャッシュした computed property が返したオブジェクトを Laravel が復元できない場合、Livewire は値が正しいままになるようにそのプロパティを再評価します。デバッグモードでは、キャッシュから値が返らなかったため、Livewire はアプリケーションログに警告も書き込みます。
>
> スカラ値や配列をキャッシュすることをお勧めします。意図的にオブジェクトをキャッシュするには、そのオブジェクトグラフ内のすべてのクラスを `config/cache.php` の `cache.serializable_classes` に追加します。
>
> ```php
> 'serializable_classes' => [
>     App\Models\User::class,
> ],
> ```

> [!tip] `unset()` を呼び出すと、メモとキャッシュの両方をクリアします
> 前述したように、PHP の `unset()` メソッドを使用して、computed property のメモをクリアできます。これは、`persist: true` パラメータを使用する computed properties にも当てはまります。永続化した computed property で `unset()` を呼び出すと、Livewire はリクエスト内のメモだけでなく、Laravel のキャッシュ内の基になるキャッシュ済みの値もクリアします。

## すべてのコンポーネント間でキャッシュ

単一コンポーネントのライフサイクルにわたって computed property の値をキャッシュする代わりに、`#[Computed]` 属性が提供する `cache: true` パラメータを使用して、アプリケーション内のすべてのコンポーネント間で computed property の値をキャッシュできます。

```php
use Livewire\Attributes\Computed;
use App\Models\Post;

#[Computed(cache: true)]
public function postTitles()
{
    return Post::query()->pluck('title', 'id')->all();
}
```

上記の例では、キャッシュを破棄するか期限が切れるまで、アプリケーション内のこのコンポーネントのすべてのインスタンスが `$this->postTitles` に対して同じキャッシュ済みの値を共有します。

computed property のキャッシュを手作業でクリアする必要がある場合は、`key` パラメータを使用してカスタムキャッシュキーを設定します。

```php
use Livewire\Attributes\Computed;
use App\Models\Post;

#[Computed(cache: true, key: 'homepage-posts')]
public function postTitles()
{
    return Post::query()->pluck('title', 'id')->all();
}
```

## 算出プロパティを使用するタイミング

パフォーマンス上の利点を提供するだけでなく、computed properties が役立つシナリオが他にもいくつかあります。

具体的には、コンポーネントの Blade テンプレートにデータを渡す場合、computed property がより良い選択肢となる場合があります。以下は、シンプルなコンポーネントの `render()` メソッドが `posts` のコレクションを Blade テンプレートに渡す例です。

```php
public function render()
{
    return view('livewire.show-posts', [
        'posts' => Post::all(),
    ]);
}
```

```blade
<div>
    @foreach ($posts as $post)
        <div wire:key="{{ $post->id }}">
            <!-- … -->
        </div>
    @endforeach
</div>
```

これは多くのユースケースに十分ですが、computed property がより良い選択肢となる 3 つのシナリオを次に示します。

### 条件付きで値にアクセスする

Blade テンプレートで取得するのに計算コストの高い値に条件付きでアクセスする場合、computed property を使用してパフォーマンスのオーバーヘッドを削減できます。

computed property がない次のテンプレートを検討してください。

```blade
<div>
    @if (Auth::user()->can_see_posts)
        @foreach ($posts as $post)
            <div wire:key="{{ $post->id }}">
                <!-- … -->
            </div>
        @endforeach
    @endif
</div>
```

ユーザーが投稿を表示できない場合、投稿を取得するためのデータベースクエリを既に実行していますが、テンプレートではその投稿を使用しません。

代わりに computed property を使用した上記のシナリオのバージョンを次に示します。

```php
use Livewire\Attributes\Computed;
use App\Models\Post;

#[Computed]
public function posts()
{
    return Post::all();
}

public function render()
{
    return view('livewire.show-posts');
}
```

```blade
<div>
    @if (Auth::user()->can_see_posts)
        @foreach ($this->posts as $post)
            <div wire:key="{{ $post->id }}">
                <!-- … -->
            </div>
        @endforeach
    @endif
</div>
```

computed property を使用してテンプレートに投稿を提供しているため、データが必要な場合にのみデータベースクエリを実行します。

### インラインテンプレートを使用する

computed properties が役立つもう 1 つのシナリオは、コンポーネントで[インラインテンプレート](/docs/4.x/components#inline-components)を使用することです。

以下はインラインコンポーネントの例です。ここでは、`render()` 内でテンプレート文字列を直接返しているため、ビューにデータを渡す機会がありません。

```php
<?php // resources/views/components/⚡show-posts.blade.php

use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Post::all();
    }

    public function render()
    {
        return <<<HTML
        <div>
            @foreach ($this->posts as $post)
                <div wire:key="{{ $post->id }}">
                    <!-- … -->
                </div>
            @endforeach
        </div>
        HTML;
    }
};
```

上記の例では、computed property がない場合、Blade テンプレートに明示的にデータを渡す方法はありません。

### render メソッドの省略

Livewireでは、コンポーネントのボイラープレートを削減する別の方法として、`render()` メソッドを完全に省略することが挙げられます。省略した場合、Livewireは独自の`render()`メソッドを使用して、対応するBladeビューを慣例により返します。

この場合、Bladeビューにデータを渡せる `render()` メソッドは明らかに存在しません。

コンポーネントに `render()` メソッドを再導入する代わりに、computed property を使用してビューにそのデータを提供できます。

```php
<?php // resources/views/components/⚡show-posts.blade.php

use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Post::all();
    }
};
```

```blade
<div>
    @foreach ($this->posts as $post)
        <div wire:key="{{ $post->id }}">
            <!-- … -->
        </div>
    @endforeach
</div>
```

## 代替方法：セッションプロパティ

リクエスト間のキャッシュなしに、ページのリフレッシュをまたいで単純な値を永続化する必要がある場合は、computed properties の代わりに[`#[Session]`属性](/docs/4.x/attribute-session)の使用を検討してください。

セッションプロパティは以下のような場合に便利です。
* 検索フィルタや UI の設定など、ユーザー固有の値をページの再読み込みをまたいで永続化したい
* 値を URL で共有する必要がない
* 値が単純で、保存するのに計算コストがかからない

たとえば、検索クエリをセッションに保存する場合。

```php
use Livewire\Attributes\Session;

#[Session]
public $search = '';
```

これにより、URL パラメータや computed property のキャッシュを使用せずに、ページのリフレッシュをまたいで検索値を保持できます。

[セッションプロパティの詳細を見る →](/docs/4.x/attribute-session)

## 関連項目

- **[プロパティ](/docs/4.x/properties)** — 基本的なプロパティ管理を理解する
- **[アイランド](/docs/4.x/islands)** — 遅延評価の算出値でパフォーマンスを最適化する
- **[Computed属性](/docs/4.x/attribute-computed)** — メモ化には #[Computed] を使用する
- **[コンポーネント](/docs/4.x/components)** — ビュー内で computed properties にアクセスする
