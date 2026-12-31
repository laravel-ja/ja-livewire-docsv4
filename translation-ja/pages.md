
Livewireコンポーネントは、ルートに直接割り当てることでページ全体として使用できます。これにより、カスタムレイアウト、ページタイトル、ルートパラメータなどの追加機能を備えた完全なアプリケーションページをLivewireコンポーネントで構築できます。

## コンポーネントへのルーティング

コンポーネントへルーティングするには、`Route::livewire()` メソッドを `routes/web.php` ファイルで使用します。

```php
Route::livewire('/posts/create', 'pages::post.create');
```

指定したURLにアクセスすると、アプリケーションのレイアウトを使用して、コンポーネントを完全なページとしてレンダします。

## レイアウト

ルート経由でレンダしたコンポーネントは、アプリケーションのレイアウトファイルを使用します。デフォルトでは、Livewireは `layouts::app` という名前のレイアウトを `resources/views/layouts/app.blade.php` で探します。

このファイルがまだ存在しない場合は、次のコマンドを実行して作成します。

```shell
php artisan livewire:layout
```

このコマンドにより、`resources/views/layouts/app.blade.php` というファイルを生成します。

この場所にBladeファイルを作成し、`{{ $slot }}` プレースホルダを必ず含めてください。

```blade
<!-- resources/views/layouts/app.blade.php -->

<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">

        <title>{{ $title ?? config('app.name') }}</title>

        @vite(['resources/css/app.css', 'resources/js/app.js'])

        @livewireStyles
    </head>
    <body>
        {{ $slot }}

        @livewireScripts
    </body>
</html>
```

デフォルトのレイアウトは、`component_layout` 設定オプションを `config/livewire.php` ファイルで更新することでカスタマイズします。

```php
'component_layout' => 'layouts::dashboard',
```

### コンポーネント固有のレイアウト

特定のコンポーネントに別のレイアウトを使用するには、コンポーネントクラスの上に `#[Layout]` 属性を配置します。

```php
<?php

use Livewire\Attributes\Layout;
use Livewire\Component;

new #[Layout('layouts::dashboard')] class extends Component { // [tl! highlight]
	// …
};
```

あるいは、`->layout()` メソッドをコンポーネントの `render()` メソッド内で使用することもできます。

```php
<?php

use Livewire\Component;

new class extends Component {
	// …

    public function render()
    {
        return $this->view()
            ->layout('layouts::dashboard'); // [tl! highlight]
    }
};
```

## ページタイトルの設定

アプリケーションの各ページに固有のページタイトルを割り当てることは、ユーザーと検索エンジンの両方に役立ちます。

ページコンポーネントにカスタムページタイトルを設定するには、まずレイアウトファイルに動的なタイトルが含まれていることを確認します。

```blade
<head>
    <title>{{ $title ?? config('app.name') }}</title>
</head>
```

次に、Livewireコンポーネントクラスの上に `#[Title]` 属性を追加し、ページタイトルを渡します。

```php
<?php

use Livewire\Attributes\Title;
use Livewire\Component;

new #[Title('Create post')] class extends Component { // [tl! highlight]
	// …
};
```

これでコンポーネントのページタイトルを設定します。この例では、コンポーネントをレンダするときにページタイトルが「Create Post」になります。

コンポーネントのプロパティを使用するタイトルなど、動的なタイトルを渡す必要がある場合は、`->title()` フルーエントメソッドをコンポーネントの `render()` メソッドで使用できます。

```php
public function render()
{
    return $this->view()
	     ->title('Create Post'); // [tl! highlight]
}
```

## 追加のレイアウトファイルスロットの設定

レイアウトファイルに `$slot` 以外の名前付きスロットがある場合は、ルート要素の外側で `<x-slot>` を定義することで、Bladeビューからその内容を設定できます。たとえば、コンポーネントごとにページの言語を個別に設定できるようにしたい場合は、レイアウトファイルの開始HTMLタグに動的な `$lang` スロットを追加します。

```blade
<!-- resources/views/layouts/app.blade.php -->

<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', $lang ?? app()->getLocale()) }}"> <!-- [tl! highlight] -->
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">

        <title>{{ $title ?? config('app.name') }}</title>

        @vite(['resources/css/app.css', 'resources/js/app.js'])

        @livewireStyles
    </head>
    <body>
        {{ $slot }}

        @livewireScripts
    </body>
</html>
```

次に、コンポーネントのビューで、ルート要素の外側に `<x-slot>` 要素を定義します。

```blade
<x-slot:lang>fr</x-slot> // This component is in French <!-- [tl! highlight] -->

<div>
    // French content goes here...
</div>
```

## ルートパラメータへのアクセス

ページコンポーネントを扱う場合、Livewireコンポーネント内でルートパラメータにアクセスする必要があるかもしれません。

デモンストレーションとして、まず `routes/web.php` ファイルにパラメータ付きのルートを定義します。

```php
Route::livewire('/posts/{id}', 'pages::show-post');
```

ここでは、投稿のIDを表す `id` パラメータを持つルートを定義しました。

次に、Livewireコンポーネントを更新し、`mount()` メソッドでルートパラメータを受け取るようにします。

```php
<?php

use App\Models\Post;
use Livewire\Component;

new class extends Component {
    public Post $post;

    public function mount($id) // [tl! highlight]
    {
        $this->post = Post::findOrFail($id);
    }
};
```

この例では、パラメータ名 `$id` がルートパラメータ `{id}` と一致するため、`/posts/1` のURLにアクセスすると、Livewireは「1」の値を `$id` として渡します。

## ルートモデルバインディングの使用

Laravelのルートモデルバインディングを使用すると、ルートパラメータからEloquentモデルを自動的に解決できます。

`routes/web.php` ファイルにモデルパラメータ付きのルートを定義したら。

```php
Route::livewire('/posts/{post}', 'pages::show-post');
```

この後、コンポーネントの `mount()` メソッドを通じてルートモデルパラメータを受け取れます。

```php
<?php

use App\Models\Post;
use Livewire\Component;

new class extends Component {
    public Post $post;

    public function mount(Post $post) // [tl! highlight]
    {
        $this->post = $post;
    }
};
```

Livewireが「ルートモデルバインディング」を使用すると認識するのは、`Post` 型ヒントが `$post` パラメータの前に `mount()` で付いているからです。

先ほどと同様に、`mount()` メソッドを省略してボイラープレートを減らすことができます。

```php
<?php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post; // [tl! highlight]
};
```

`$post` プロパティには、ルートの `{post}` パラメータを介してバインドしたモデルを自動的に割り当てます。

## 関連項目

- **[コンポーネント](/docs/4.x/components)** — コンポーネントの作成と整理について学びます
- **[ナビゲート](/docs/4.x/navigate)** — ページ間のSPAのようなナビゲーションを構築します
- **[リダイレクト](/docs/4.x/redirecting)** — フォーム送信やアクションの後にユーザーをリダイレクトします
- **[Layout属性](/docs/4.x/attribute-layout)** — フルページコンポーネントのレイアウトを指定します
- **[Title属性](/docs/4.x/attribute-title)** — ページタイトルを動的に設定します
