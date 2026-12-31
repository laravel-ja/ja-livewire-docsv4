ユーザーがあるアクション（例えば、フォームの送信）を実行した後、アプリケーション内の別のページにリダイレクトしたい場合があります。

Livewireのリクエストは、標準的なフルページのブラウザリクエストではないため、標準的なHTTPリダイレクトは機能しません。代わりに、JavaScriptを介してリダイレクトをトリガーする必要があります。幸いなことに、Livewireはコンポーネント内で使用できるシンプルな`$this->redirect()`ヘルパメソッドを提供しています。内部的には、Livewireがフロントエンドでのリダイレクト処理を行います。

必要であれば、コンポーネント内で[Laravelの組み込みリダイレクトユーティリティ](https://laravel.com/docs/responses#redirects)を使用することもできます。

## 基本的な使い方

以下は、フォームを送信して投稿を作成した後、ユーザーを別のページにリダイレクトする`post.create` Livewireコンポーネントの例です。

```php
<?php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
	public $title = '';

    public $content = '';

    public function save()
    {
		Post::create([
			'title' => $this->title,
			'content' => $this->content,
		]);

		$this->redirect('/posts'); // [tl! highlight]
    }
};
?>

<form wire:submit="save">
    <!-- Form fields... -->
</form>
```

ご覧のとおり、`save`アクションをトリガーすると、`/posts`へのリダイレクトも発生します。Livewireがこのレスポンスを受信すると、フロントエンドでユーザーを新しいURLにリダイレクトします。

## ルートへのリダイレクト

ルート名を使用してページにリダイレクトしたい場合は、`redirectRoute`を使用できます。

例えば、以下のように`'profile'`という名前のルートを持つページがある場合。

```php
    Route::get('/user/profile', function () {
        // …
    })->name('profile');
```

以下のように、ルート名を指定して`redirectRoute`を使えば、そのページにリダイレクトできます。

```php
    $this->redirectRoute('profile');
```

ルートにパラメータを渡す必要がある場合は、`redirectRoute`メソッドの2番目の引数を使用します。

```php
    $this->redirectRoute('profile', ['id' => 1]);
```

## 意図したページへのリダイレクト

ユーザーを前のページにリダイレクトしたい場合は、`redirectIntended`を使用できます。前のページを特定できない場合のフォールバックとして使用する、オプションのデフォルトURLを最初の引数として受け取ります。

```php
    $this->redirectIntended('/default/url');
```

## フルページコンポーネントへのリダイレクト

LivewireはLaravelの組み込みリダイレクト機能を使用しているため、通常のLaravelアプリケーションで利用できるすべてのリダイレクトメソッドを使用できます。

例えば、以下のように、Livewireコンポーネントをルートのフルページコンポーネントとして使用している場合。

```php
Route::livewire('/posts', 'pages::show-posts');
```

ルートパスを使用するだけで、そのページにリダイレクトできます。

```php
public function save()
{
    // …

    $this->redirect('/posts');
}
```

## コントローラアクションへのリダイレクト

コントローラアクションが処理するルートにリダイレクトしたい場合は、`redirectAction()`を使用できます。

```php
$this->redirectAction([UserController::class, 'index']);
```

2番目の引数として、コントローラアクションにパラメータを渡すことができます。

```php
$this->redirectAction([UserController::class, 'show'], ['id' => 1]);
```

## フラッシュメッセージ

Livewireでは、Laravelの組み込みリダイレクトメソッドの使用に加えて、Laravelの[セッションフラッシュデータユーティリティ](https://laravel.com/docs/session#flash-data)もサポートしています。

リダイレクトと一緒にフラッシュデータを渡すには、Laravelの`session()->flash()`メソッドを以下のように使用します。

```php
<?php

use Livewire\Component;

new class extends Component {
    // …

    public function update()
    {
        // …

        session()->flash('status', 'Post successfully updated.');

        $this->redirect('/posts');
    }
};
?>
```

リダイレクト先のページに次のBladeスニペットが含まれている場合、投稿を更新した後、ユーザーは「Post successfully updated.」というメッセージを見ます。

```blade
@if (session('status'))
    <div class="alert alert-success">
        {{ session('status') }}
    </div>
@endif
```

## 関連情報

- **[ナビゲーション](/docs/4.x/navigate)** — SPAナビゲーションでリダイレクトする
- **[アクション](/docs/4.x/actions)** — アクション完了後にリダイレクトする
- **[フォーム](/docs/4.x/forms)** — フォーム送信成功後にリダイレクトする
- **[ページ](/docs/4.x/pages)** — ページコンポーネント間を移動する
