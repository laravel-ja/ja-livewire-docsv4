Livewireアプリケーションを安全にし、アプリケーションの脆弱性を露出させないようにすることが重要です。 Livewireには多くのケースを処理するための内部セキュリティ機能がありますが、コンポーネントを安全に保つためには、アプリケーションコードに依存する場合があります。

## アクションパラメータの認可

Livewireアクションは非常に強力ですが、Livewireアクションに渡すパラメータはクライアント上で変更可能であり、信頼できないユーザー入力として扱う必要があります。

おそらく、Livewireで最も一般的なセキュリティ上の落とし穴は、データベースに変更を永続化する前に、Livewireアクション呼び出しを検証および認可しないことです。

以下は、認可の欠如によるセキュリティ上の脆弱性の例です。

```php
<?php

use App\Models\Post;
use Livewire\Component;

class ShowPost extends Component
{
    // …

    public function delete($id)
    {
        // INSECURE! （安全ではありません！）

        $post = Post::find($id);

        $post->delete();
    }
}
```

```html
<button wire:click="delete({{ $post->id }})">Delete Post</button>
```


上記の例が安全でない理由は、悪意のあるユーザーが`wire:click="delete(...)"`をブラウザで変更して、任意のPost IDを渡すことができるためです。

アクションパラメータ（この例の `$id` など）は、ブラウザからの信頼できない入力と同じように扱う必要があります。

したがって、このアプリケーションを安全に保ち、ユーザーが別のユーザーの投稿を削除できないようにするには、`delete()`アクションに認可を追加する必要があります。

まず、次のコマンドを実行して、Postモデルの[Laravel Policy](https://laravel.com/docs/authorization#creating-policies)を作成しましょう。

```bash
php artisan make:policy PostPolicy --model=Post
```

上記のコマンドを実行すると、新しいPolicyを `app/Policies/PostPolicy.php` 内に作成します。次に、以下のように `delete` メソッドでその内容を更新できます。

```php
<?php

namespace App\Policies;

use App\Models\Post;
use App\Models\User;

class PostPolicy
{
    /**
     * 指定された投稿をユーザーが削除できるか判定
     */
    public function delete(?User $user, Post $post): bool
    {
        return $user?->id === $post->user_id;
    }
}
```

これで、Livewireコンポーネントの `$this->authorize()` メソッドを使用して、削除する前にユーザーが投稿を所有していることを確認できます。

```php
public function delete($id)
{
    $post = Post::find($id);

    // If the user doesn't own the post, （ユーザーが投稿を所有していない場合、）
    // an AuthorizationException will be thrown... （AuthorizationExceptionがスローされます...）
    $this->authorize('delete', $post); // [tl! highlight]

    $post->delete();
}
```

参考資料。
* [Laravel Gates](https://laravel.com/docs/authorization#gates)
* [Laravel Policies](https://laravel.com/docs/authorization#creating-policies)

## パブリックプロパティの認可

アクションパラメータと同様に、Livewireのパブリックプロパティは、ユーザーからの信頼できない入力として扱う必要があります。

以下は、上の投稿削除の例と同じ内容を、別の安全でない書き方で記述したものです。

```php
<?php

use App\Models\Post;
use Livewire\Component;

class ShowPost extends Component
{
    public $postId;

    public function mount($postId)
    {
        $this->postId = $postId;
    }

    public function delete()
    {
        // INSECURE! （安全ではありません！）

        $post = Post::find($this->postId);

        $post->delete();
    }
}
```

```html
<button wire:click="delete">Delete Post</button>
```

ご覧のとおり、`wire:click` から `delete` メソッドに `$postId` をパラメータとして渡す代わりに、Livewireコンポーネントのパブリックプロパティとして保存しています。

このアプローチの問題は、悪意のあるユーザーがページに次のようなカスタム要素を挿入できることです。

```html
<input type="text" wire:model="postId">
```

これにより、ユーザーは「Delete Post」を押す前に `$postId` を自由に変更できてしまいます。`delete` アクションは `$postId` の値を認可しないため、自分が所有していない投稿も含め、データベース内の任意の投稿を削除できるようになります。

このリスクから保護するためには、2つの可能な解決策があります。

### モデルプロパティの使用

パブリックプロパティを設定する場合、Livewireは文字列や整数などのプレーンな値とは異なり、モデルを特別に扱います。 このため、コンポーネントのプロパティとして投稿モデル全体を保存すると、LivewireはIDが改ざんされないようにします。

以下は、単純な `$postId` プロパティの代わりに `$post` プロパティを保存する例です。

```php
<?php

use App\Models\Post;
use Livewire\Component;

class ShowPost extends Component
{
    public Post $post;

    public function mount($postId)
    {
        $this->post = Post::find($postId);
    }

    public function delete()
    {
        $this->post->delete();
    }
}
```

```html
<button wire:click="delete">Delete Post</button>
```

このコンポーネントは、悪意のあるユーザーが `$post` プロパティを別のEloquentモデルに変更する方法がないため、安全になりました。

### プロパティのロック
ユーザーがプロパティを望ましくない値に設定するのを防ぐもう1つの方法は、[`#[Locked]`属性](/docs/4.x/attribute-locked)を使用することです。プロパティのロックは、`#[Locked]`属性を適用して行います。これで、ユーザーがこの値を改ざんしようとすると、Livewireがエラーをスローします。

Locked属性を持つプロパティはバックエンドで変更できるため、自分のLivewire関数内で信頼できないユーザー入力をそのプロパティに渡さないよう注意する必要があります。

```php
<?php

use App\Models\Post;
use Livewire\Component;
use Livewire\Attributes\Locked;

class ShowPost extends Component
{
    #[Locked] // [tl! highlight]
    public $postId;

    public function mount($postId)
    {
        $this->postId = $postId;
    }

    public function delete()
    {
        $post = Post::find($this->postId);

        $post->delete();
    }
}
```

### プロパティの認可

モデルプロパティの使用が望ましくない場合は、`delete` アクション内で投稿の削除を手作業で認可することもできます。

```php
<?php

use App\Models\Post;
use Livewire\Component;

class ShowPost extends Component
{
    public $postId;

    public function mount($postId)
    {
        $this->postId = $postId;
    }

    public function delete()
    {
        $post = Post::find($this->postId);

        $this->authorize('delete', $post); // [tl! highlight]

        $post->delete();
    }
}
```

```html
<button wire:click="delete">Delete Post</button>
```

これで、悪意のあるユーザーは `$postId` の値を自由に修正できますが、`delete` アクションを呼び出すと、ユーザーが投稿を所有していない場合、`$this->authorize()` は `AuthorizationException` をスローします。

参考資料。
* [Laravel Gates](https://laravel.com/docs/authorization#gates)
* [Laravel Policies](https://laravel.com/docs/authorization#creating-policies)

## ミドルウェア

Livewireコンポーネントが、次のようなルートレベルの[Authorization Middleware](https://laravel.com/docs/authorization#via-middleware)を含むページにロードされると。

```php
Route::livewire('/post/{post}', App\Livewire\UpdatePost::class)
    ->middleware('can:update,post'); // [tl! highlight]
```

Livewireは、これらのミドルウェアを後続のLivewireネットワークリクエストに再度適用するようにします。 これは、Livewireのコアで「永続ミドルウェア」と呼ばれます。

永続ミドルウェアは、初期ページロード後に認可ルールやユーザー権限が変更されたシナリオから守ってくれます。

そのようなシナリオのより詳細な例を次に示します。

```php
Route::livewire('/post/{post}', App\Livewire\UpdatePost::class)
    ->middleware('can:update,post'); // [tl! highlight]
```

```php
<?php

use App\Models\Post;
use Livewire\Component;
use Livewire\Attributes\Validate;

class UpdatePost extends Component
{
    public Post $post;

    #[Validate('required|min:5')]
    public $title = '';

    public $content = '';

    public function mount()
    {
        $this->title = $this->post->title;
        $this->content = $this->post->content;
    }

    public function update()
    {
        $this->post->update([
            'title' => $this->title,
            'content' => $this->content,
        ]);
    }
}
```

ご覧のとおり、`can:update,post` ミドルウェアをルートレベルで適用しています。 これは、投稿を更新する権限を持たないユーザーはページを表示できないことを意味します。

ただし、ユーザーが次のことを行うシナリオを考えてください。
* ページをロードする
* ページロード後に更新権限を失う
* 権限を失った後に投稿を更新しようとする

Livewireが既にページを正常にロードしているため、こう自問するかもしれません。「Livewireが投稿を更新するために後続のリクエストを行うとき、Livewireは`can:update,post`ミドルウェアを再度適用するのか？あるいは、権限のないユーザーが投稿を正常に更新できるようになるのか？」

Livewireには、元のエンドポイントからミドルウェアを再度適用するための内部メカニズムがあるため、このシナリオでも安全です。

### 永続ミドルウェアの設定

デフォルトでは、Livewireは以下のミドルウェアをネットワークリクエスト全体で永続化します。

```php
\Laravel\Sanctum\Http\Middleware\EnsureFrontendRequestsAreStateful::class,
\Laravel\Jetstream\Http\Middleware\AuthenticateSession::class,
\Illuminate\Auth\Middleware\AuthenticateWithBasicAuth::class,
\Illuminate\Routing\Middleware\SubstituteBindings::class,
\App\Http\Middleware\RedirectIfAuthenticated::class,
\Illuminate\Auth\Middleware\Authenticate::class,
\Illuminate\Auth\Middleware\Authorize::class,
```

上記のいずれかのミドルウェアを最初のページロード時に適用した場合、Livewireはそれを将来のすべてのネットワークリクエストに永続化（再適用）します。

ただし、アプリケーション独自のカスタムミドルウェアを最初のページロードに適用し、それをLivewireリクエスト間で永続化したい場合は、次のようにアプリ内の[サービスプロバイダ](https://laravel.com/docs/providers#main-content)でこのリストに追加する必要があります。

```php
<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use Livewire;

class AppServiceProvider extends ServiceProvider
{
    /**
     * アプリケーションサービスをブートストラップ
     */
    public function boot(): void
    {
        Livewire::addPersistentMiddleware([ // [tl! highlight:2]
            App\Http\Middleware\EnsureUserHasRole::class,
        ]);
    }
}
```

Livewireコンポーネントが、アプリケーションの`EnsureUserHasRole`ミドルウェアを使用するページにロードされる場合、Livewireはそれを永続化し、そのLivewireコンポーネントへの将来のネットワークリクエストに再度適用します。

> [!warning] ミドルウェアの引数はサポートされていません
> 現在、Livewireは永続ミドルウェアの定義におけるミドルウェア引数をサポートしていません。
>
> ```php
> // Bad...
> Livewire::addPersistentMiddleware(AuthorizeResource::class.':admin');
>
> // Good...
> Livewire::addPersistentMiddleware(AuthorizeResource::class);
> ```


### グローバルなLivewireミドルウェアの適用

あるいは、すべてのLivewire更新ネットワークリクエストに特定のミドルウェアを適用したい場合は、任意のミドルウェアを使用して独自のLivewire更新ルートを登録することでそれを行うことができます。

```php
Livewire::setUpdateRoute(function ($handle, $path) {
	return Route::post($path, $handle)
        ->middleware(App\Http\Middleware\LocalizeViewPaths::class);
});
```

サーバへのLivewire AJAX/fetchリクエストはすべて上記のエンドポイントを使用し、コンポーネントの更新を処理する前に`LocalizeViewPaths`ミドルウェアを適用します。

更新ルートのカスタマイズについて詳しくは、[Installation page](https://livewire.laravel.com/docs/installation#configuring-livewires-update-endpoint)を参照してください。

## スナップショットのチェックサム

Livewireリクエストのたびに、Livewireはコンポーネントのスナップショットを取得し、ブラウザに送信します。このスナップショットは、次のサーバラウンドトリップでコンポーネントを再構築するために使用します。

[Livewireスナップショットの詳細については、ハイドレーションのドキュメントを参照してください。](https://livewire.laravel.com/docs/hydration#the-snapshot)

fetchリクエストはブラウザで傍受および改ざんされる可能性があるため、Livewireは各スナップショットの「チェックサム」を生成し、それと一緒に送信します。

このチェックサムは、次のネットワークリクエストで、スナップショットがまったく変更されていないことを確認するために使用します。

Livewireがチェックサムの不一致を検出すると、`CorruptComponentPayloadException`がスローされ、リクエストは失敗します。

これにより、悪意のある改ざんのあらゆる形態から保護します。そうした改ざんが放置されれば、ユーザーが無関係なコードを実行・変更できてしまうためです。
