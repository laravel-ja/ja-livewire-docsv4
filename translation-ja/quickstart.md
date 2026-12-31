
Livewireを使えば、JavaScriptを必要とせず、PHPだけで動的でリアクティブなインターフェイスを構築できます。JavaScriptフレームワークでフロントエンドコードを書く代わりに、シンプルなPHPクラスとBladeテンプレートを書くだけで、複雑なJavaScriptの処理はすべてLivewireが舞台裏で行います。

デモンストレーションとして、送信時に入力を検証するシンプルな投稿作成フォームを構築します。JavaScriptを1行も書かず、AJAXリクエストを手作業で処理することなく、Livewireが入力を検証してページを動的に更新できる様子を確認できます。

## 前提条件

始める前に、以下がインストール済みであることを確認してください。

- Laravel バージョン10以降
- PHP バージョン8.1以降

## Livewireのインストール

Laravelアプリのルートディレクトリから、次の [Composer](https://getcomposer.org/)コマンドを実行します。

```shell
composer require livewire/livewire
```

## レイアウトの作成

コンポーネントを作成する前に、Livewireコンポーネントがその中にレンダするレイアウトファイルを用意しましょう。デフォルトでは、Livewireは次の場所にレイアウトを探します: `resources/views/layouts/app.blade.php`

このファイルは、次のコマンドを実行して作成できます。

```shell
php artisan livewire:layout
```

このコマンドにより、以下の内容を含む `resources/views/layouts/app.blade.php` を生成します。

```blade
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

`@livewireStyles` と `@livewireScripts` ディレクティブは、Livewireが動作するために必要なJavaScriptとCSSアセットを読み込みます。コンポーネントは `{{ $slot }}` 変数の位置にレンダします。

## Livewireコンポーネントの作成

Livewireは、新しいコンポーネントを生成する便利なArtisanコマンドを用意しています。次のコマンドを実行して、新しいページコンポーネントを作成してください。

```shell
php artisan make:livewire pages::post.create
```

このコンポーネントはフルページとして使用するため、pagesディレクトリに整理して配置するために `pages::` プレフィックスを使用します。

このコマンドにより、`resources/views/pages/post/⚡create.blade.php` に新しい単一ファイルコンポーネントを生成します。

> [!info] ⚡絵文字って何？
> 稲妻マークは、エディタ内でLivewireコンポーネントをひと目で識別できるようにします。完全に任意のもので、お好みに応じて設定で無効にできます。詳細は[コンポーネントのドキュメント](/docs/4.x/components#creating-components)を参照してください。

## コンポーネントの記述

`resources/views/pages/post/⚡create.blade.php` を開き、その内容を以下に置き換えます。

```blade
<?php

use Livewire\Component;

new class extends Component {
    public string $title = '';

    public string $content = '';

    public function save()
    {
        $this->validate([
            'title' => 'required|max:255',
            'content' => 'required',
        ]);

        dd($this->title, $this->content);
    }
};
?>

<form wire:submit="save">
    <label>
        Title
        <input type="text" wire:model="title">
        @error('title') <span style="color: red;">{{ $message }}</span> @enderror
    </label>

    <label>
        Content
        <textarea wire:model="content" rows="5"></textarea>
        @error('content') <span style="color: red;">{{ $message }}</span> @enderror
    </label>

    <button type="submit">Save Post</button>
</form>
```

> [!info] スタイルについては気にしないでください
> このフォームは、Livewireの機能に集中できるよう、意図的にスタイルを付けていません。実際のアプリケーションでは、CSSを追加したり、Tailwindのようなフレームワークを使用したりします。

上記のコードが何をしているかを説明します。

**コンポーネントのプロパティ:**
- `public string $title = '';` — 投稿タイトル用のpublicプロパティを宣言します
- `public string $content = '';` — 投稿内容用のpublicプロパティを宣言します

**コンポーネントのメソッド:**
- `public function save()` — フォームを送信したときに呼び出されます。データを検証し、テスト用に出力をダンプします。

**Livewireディレクティブ:**
- `wire:submit="save"` — フォームを送信したときに `save()` メソッドを呼び出し、デフォルトのページリロードを防ぎます
- `wire:model="title"` は入力を `$title` プロパティにバインドします。フォームを送信したときに入力した値をサーバへ送信します
- `wire:model="content"` は同様にtextareaを `$content` プロパティにバインドします
- `@error('title')` と `@error('content')` — 検証が失敗したときに検証エラーメッセージを表示します

これらのフィールドに入力しても、ネットワークリクエストを送信せず、検証も実行しません。「Save Post」をクリックすると、両方の値をサーバへ送信して `save()` を呼び出し、そこで `$this->validate()` が値をチェックします。ユーザーの入力に合わせてフィールドを検証したい場合は、[リアルタイムバリデーション](/docs/4.x/validation#real-time-validation)を参照してください。

> [!warning] Livewireコンポーネントには、単一のルート要素が必須です。
> コンポーネントはルートとなるHTML要素をちょうど1つ持つ必要があります。この例では、`<form>` 要素が唯一のルートです。ルート要素が複数ある場合や、ルート要素の外側にHTMLコメントがある場合はエラーになります。[フルページコンポーネント](/docs/4.x/pages)をレンダする場合、レイアウト用の名前付きスロットはルート要素の外側に配置できます。

> [!tip] 実際のアプリケーションでは
> `save()` メソッドは、テスト目的で `dd()` を使って値をダンプしています。本番のアプリケーションでは、通常はデータをデータベースに保存してリダイレクトします。
> ```php
> public function save()
> {
>     $validated = $this->validate([
>         'title' => 'required|max:255',
>         'content' => 'required',
>     ]);
>
>     Post::create($validated); // Assumes you have a Post model and database table
>
>     return $this->redirect('/posts');
> }
> ```

## ルートの登録

Laravelアプリケーションの `routes/web.php` ファイルを開き、以下を追加します。

```php
Route::livewire('/post/create', 'pages::post.create');
```

これで、ユーザーが `/post/create` にアクセスすると、Livewireがレイアウトファイル内に `pages::post.create` コンポーネントをレンダします。

## 試してみる

すべて準備ができたので、コンポーネントをテストしてみましょう！

Laravelの開発サーバをまだ起動していない場合は起動してください。

```shell
php artisan serve
```

ブラウザで `http://localhost:8000/post/create` にアクセスします（Valet、Herd、または同様のツールを使用している場合は `http://yourapp.test/post/create` にアクセスしてください）。

2つのフィールドと送信ボタンを持つシンプルなフォームが見えるはずです。

**次のことを試してみてください:**

1. **検証をテストする:** 何も入力せずに「Save Post」をクリックします。サーバがフォームを検証すると、ページをリロードせずに、各フィールドの下に赤いエラーメッセージが表示されます。

2. **送信をテストする:** 両方のフィールドに入力して「Save Post」をクリックします。入力した値を表示するデバッグ画面が見えるはずです。

これは、JavaScriptに触れることなくすべてPHPで書いた、データバインディング、送信時の検証、ページリロードなしのフォーム処理を実演しています。

## トラブルシューティング

**コンポーネントが見つからないエラー:**
- コンポーネントファイルが `resources/views/pages/post/⚡create.blade.php` に存在することを確認してください
- ルート内のコンポーネント名が一致していることを確認してください: `'pages::post.create'`

**フォームを送信できない、または検証が表示されない場合:**
- レイアウト内で `@livewireStyles` が `<head>` にあり、`@livewireScripts` が `</body>` の前に配置されていることを確認してください
- ブラウザのコンソールでJavaScriptエラーを確認してください

**ルートにアクセスしたときに404エラーになる場合:**
- ルートを `routes/web.php` に追加したことを確認してください

## 次のステップ

これで最初のLivewireコンポーネントが完成しました。次に探求すべき主な概念を以下に示します。

- **[コンポーネント](/docs/4.x/components)** — 単一ファイルコンポーネントとマルチファイルコンポーネント、データの受け渡しなどを学びます
- **[プロパティ](/docs/4.x/properties)** — コンポーネントプロパティの仕組みとそのライフサイクルを理解します
- **[アクション](/docs/4.x/actions)** — メソッド、パラメータ、イベント処理についてさらに深く学びます
- **[フォーム](/docs/4.x/forms)** — リアルタイムバリデーションを含む、Livewireの強力なフォーム機能を探求します
- **[検証](/docs/4.x/validation)** — Livewireの検証機能をすべて習得します

ここまで、Livewireの機能の表面をなぞったにすぎません。ドキュメントを読み続けて、Livewireが提供するすべての機能を確認してください。
