Livewireコンポーネントは、本質的にはプロパティとメソッドを持つPHPクラスで、Bladeテンプレートから直接呼び出すことができます。この強力な組み合わせにより、モダンなJavaScriptの代替手段と比べて少ない労力と複雑さで、フルスタックのインタラクティブなインターフェイスを作成できます。

このガイドでは、Livewireコンポーネントの作成、レンダリング、整理について知っておくべきすべてを説明します。利用可能なさまざまなコンポーネント形式（単一ファイル、マルチファイル、クラスベース）、コンポーネント間でデータを渡す方法、コンポーネントをフルページとして使用する方法を学びます。

## コンポーネントの作成

`make:livewire` Artisanコマンドを使用してコンポーネントを作成できます。

```shell
php artisan make:livewire post.create
```

これにより、次の場所に単一ファイルコンポーネントを作成します。

`resources/views/components/post/⚡create.blade.php`
```blade
<?php

use Livewire\Component;

new class extends Component {
    public $title = '';

    public function save()
    {
        // ここに保存ロジック
    }
};
?>

<div>
    <input wire:model="title" type="text">
    <button wire:click="save">Save Post</button>
</div>
```

> [!info] なぜ⚡絵文字なのか？
> ファイル名にある稲妻マークについて疑問に思うかもしれません。この小さな工夫には実用的な目的があります。エディタのファイルツリーや検索結果でLivewireコンポーネントを一目で見分けられるようにするのです。Unicode文字なので、Windows、macOS、Linux、Git、本番サーバなど、すべてのプラットフォームでシームレスに動作します。
>
> この絵文字は完全にオプションです。もし居心地が悪いと感じるなら、`config/livewire.php`ファイルで完全に無効にできます。
>
> ```php
> 'make_command' => [
>     'emoji' => false,
> ],
> ```

> [!tip] v3の慣習を使いたいですか？
> v3のクラスベースコンポーネントを使いたい場合は、`config/livewire.php`の2行の設定で以前のデフォルトに戻せます。
>
> ```php
> 'make_command' => [
>     'type' => 'class',
>     'emoji' => false,
> ],
> ```

### ページコンポーネントの作成

フルページとして使用するコンポーネントを作成する場合は、`pages::`名前空間を使用して専用のディレクトリに整理します。

```shell
php artisan make:livewire pages::post.create
```

これにより、`resources/views/pages/post/⚡create.blade.php`にコンポーネントを作成します。この整理により、どのコンポーネントがページで、どれが再利用可能なUIコンポーネントなのかが明確になります。

コンポーネントをページとして使用する方法の詳細は、下の[ページコンポーネントのセクション](#page-components)を参照してください。カスタムの名前空間を登録することもできます。詳細は[コンポーネント名前空間のドキュメント](/docs/4.x/components#component-namespaces)を参照してください。

### マルチファイルコンポーネント

コンポーネントやプロジェクトが大きくなるにつれ、単一ファイルのアプローチに限界を感じるかもしれません。Livewireは、コンポーネントを複数のファイルに分割して整理性とIDEサポートを向上させるマルチファイルの代替手段を提供します。

マルチファイルコンポーネントを作成するには、`--mfc`フラグを渡します。

```shell
php artisan make:livewire post.create --mfc
```

これにより、すべての関連ファイルがまとまったディレクトリを作成します。

```
resources/views/components/post/⚡create/
├── create.php          # PHP class
├── create.blade.php    # Blade template
├── create.js           # JavaScript (optional)
├── create.css          # Scoped styles (optional)
├── create.global.css   # Global styles (optional)
└── create.test.php     # Pest test (optional, with --test flag)
```

### コマンドオプション

`make:livewire`コマンドは次のオプションを受け付けます。

| オプション | 説明 |
|--------|-------------|
| `--sfc` | 単一ファイルコンポーネントを作成する（デフォルト） |
| `--mfc` | マルチファイルコンポーネントを作成する |
| `--class` | クラスベースコンポーネントを作成する |
| `--type=sfc\|mfc\|class` | コンポーネントのタイプを明示的に指定する |
| `--emoji=true\|false` | このコマンドの設定の絵文字設定を上書きする |
| `--test` | Pestテストファイルを含める |
| `--js` | JavaScriptファイルを含める（マルチファイルコンポーネントのみ） |
| `--css` | CSSファイルを含める（マルチファイルコンポーネントのみ） |

### 形式間の変換

Livewireは、単一ファイル形式とマルチファイル形式の間でコンポーネントをシームレスに変換する`livewire:convert`コマンドを提供します。

**自動検出して変換：**

```shell
php artisan livewire:convert post.create
# Single-file → Multi-file (or vice versa)
```

**明示的にマルチファイルへ変換：**

```shell
php artisan livewire:convert post.create --mfc
```

これにより、単一ファイルコンポーネントを解析し、ディレクトリ構造を作成し、ファイルを分割し、元のファイルを削除します。

**明示的に単一ファイルへ変換：**

```shell
php artisan livewire:convert post.create --sfc
```

これにより、すべてのファイルを1つのファイルに結合し、ディレクトリを削除します。

> [!warning] 単一ファイルへ変換するとテストファイルを削除します
> マルチファイルコンポーネントにテストファイルがある場合、単一ファイル形式ではテストファイルを保持できないため、変換前に確認を求められます。

### 各形式を使うべき状況

**単一ファイルコンポーネント（デフォルト）：**
- ほとんどのコンポーネントに最適
- 関連するコードを1か所にまとめられる
- 一目で理解しやすい
- 小規模から中規模のコンポーネントにぴったり

**マルチファイルコンポーネント：**
- 大規模で複雑なコンポーネントに適している
- IDEのサポートとナビゲーションが向上する
- JavaScriptを多く含むコンポーネントでは分離がより明確になる

**クラスベースコンポーネント：**
- Livewire v2/v3の開発者になじみがある
- Laravelの伝統的な関心の分離に沿っている
- 確立した規約を持つチームに適している
- 下の[クラスベースコンポーネント](#class-based-components)を参照

## コンポーネントのレンダリング

任意のBladeテンプレート内で、`<livewire:component-name />`構文を使用してLivewireコンポーネントを含めることができます。

```blade
<livewire:component-name />
```

コンポーネントがサブディレクトリにある場合は、ドット（`.`）文字を使用して示すことができます。

`resources/views/components/post/⚡create.blade.php`
```blade
<livewire:post.create />
```

`pages::`のような名前空間付きコンポーネントには、名前空間プレフィックスを使用します。

```blade
<livewire:pages::post.create />
```

### ファイルパスからコンポーネント名への対応

使用する形式（単一ファイル、マルチファイル、クラスベース）に関係なく、Bladeタグやルートで使用するコンポーネント名は常に同じです。Livewireは⚡絵文字のプレフィックスとファイル構造を自動的に取り除きます。

| 形式 | ファイルパス | コンポーネント名 |
|--------|-----------|---------------|
| 単一ファイル | `resources/views/components/post/⚡create.blade.php` | `post.create` |
| マルチファイル | `resources/views/components/post/⚡create/create.php` | `post.create` |
| クラスベース | `app/Livewire/Post/Create.php` | `post.create` |
| 単一ファイル（名前空間付き） | `resources/views/pages/post/⚡create.blade.php` | `pages::post.create` |
| マルチファイル（名前空間付き） | `resources/views/pages/post/⚡create/create.php` | `pages::post.create` |

つまり、Bladeテンプレートやルートを変更することなく、形式を切り替えられます。

### propsの受け渡し

Livewireコンポーネントにデータを渡すには、コンポーネントタグでprop属性を使用できます。

```blade
<livewire:post.create title="Initial Title" />
```

動的な値や変数には、属性の前にコロンを付けます。

```blade
<livewire:post.create :title="$initialTitle" />
```

コンポーネントに渡すデータは、`mount()`メソッドを通じて受け取ります。

```php
<?php

use Livewire\Component;

new class extends Component {
    public $title;

    public function mount($title = null)
    {
        $this->title = $title;
    }

    // …
};
```

`mount()`メソッドはクラスのコンストラクタと考えることができます。これは、コンポーネントの初期化時に実行されますが、ページのセッション内の後続のリクエストでは実行されません。`mount()`およびその他の役立つライフサイクルフックの詳細については、[ライフサイクルのドキュメント](/docs/4.x/lifecycle-hooks)を参照してください。

ボイラープレートコードを減らすには、`mount()`メソッドを省略できます。その場合、Livewireはコンポーネントに渡した値と一致する名前のプロパティを自動的に設定します。

```php
<?php

use Livewire\Component;

new class extends Component {
    public $title; // Automatically set from prop

    // …
};
```

> [!warning] これらのプロパティはデフォルトではリアクティブではありません
> `$title`プロパティは、最初のページロード後に外側の`:title="$initialValue"`を変更した場合でも自動的に更新されません。これはLivewireを使用する際のよくある混乱のポイントで、特にVueやReactなどのJavaScriptフレームワークを使用し、これらのパラメータがそれらのフレームワークの「リアクティブprops」のように動作すると想定している開発者にとって当てはまります。ただし、ご心配なく。Livewireでは、[propsをリアクティブにする](/docs/4.x/nesting#reactive-props)ことを選択できます。

### ルートパラメータをpropsとして渡す

コンポーネントをページとして使用する場合、ルートパラメータをコンポーネントに直接渡すことができます。ルートパラメータを自動的に`mount()`メソッドに渡します。

```php
Route::livewire('/posts/{id}', 'pages::post.show');
```

```php
<?php // resources/views/pages/post/⚡show.blade.php

use Livewire\Component;

new class extends Component {
    public $postId;

    public function mount($id)
    {
        $this->postId = $id;
    }
};
```

LivewireはLaravelのルートモデル結合もサポートしています。

```php
Route::livewire('/posts/{post}', 'pages::post.show');
```

```php
<?php // resources/views/pages/post/⚡show.blade.php

use App\Models\Post;
use Livewire\Component;

new class extends Component {
    public Post $post; // ルートから自動的にバインド

    // mount()は不要 - Livewireが自動的に処理する
};
```

## ページコンポーネント

コンポーネントは`Route::livewire()`を使用してフルページとして直接ルートに割り当てることができます。これはLivewireの最も強力な機能の1つで、従来のコントローラなしでページ全体を構築できます。

```php
Route::livewire('/posts/create', 'pages::post.create');
```

ユーザーが`/posts/create`にアクセスすると、Livewireはアプリケーションのレイアウトファイル内に`pages::post.create`コンポーネントをレンダリングします。

ページコンポーネントは通常のコンポーネントと同じように機能しますが、Livewireは次のものを利用できるフルページとしてレンダリングします。
- カスタムレイアウト
- ページタイトル
- ルートパラメータとモデル結合
- レイアウト用の名前付きスロット

レイアウト、タイトル、高度なルーティングを含むページコンポーネントの完全な情報については、[ページのドキュメント](/docs/4.x/pages)を参照してください。

## ビューでのデータへのアクセス

Livewireは、コンポーネントのBladeビューにデータを渡すいくつかの方法を提供します。それぞれのアプローチは、パフォーマンスとセキュリティの特性が異なります。

### コンポーネントのプロパティ

最も簡単なアプローチはパブリックプロパティを使用する方法で、これはBladeテンプレートで自動的に利用可能になります。

```php
<?php

use Livewire\Component;

new class extends Component {
    public $title = 'My Post';
};
```

```blade
<div>
    <h1>{{ $title }}</h1>
</div>
```

protectedなプロパティは`$this->`でアクセスする必要があります。

```php
public $title = 'My Post';           // Available as {{ $title }}
protected $apiKey = 'secret-key';    // Available as {{ $this->apiKey }}
```

> [!info] Livewireはprotectedなプロパティをクライアントに送信しません
> パブリックプロパティとは異なり、Livewireはprotectedなプロパティをフロントエンドに送信せず、ユーザーが操作することもできません。そのため、機密データに対して安全です。ただし、リクエスト間で保持しないため、ほとんどのLivewireのシナリオでは有用性が限られます。プロパティ宣言で定義した、クライアント側に公開したくない静的値に使うのが最適です。

永続化の動作や高度な機能を含むプロパティの完全な情報については、[プロパティのドキュメント](/docs/4.x/properties)を参照してください。

### 算出プロパティ

算出プロパティは、メモ化済みのプロパティのように振る舞うメソッドです。データベースクエリのような高コストな操作に最適です。

```php
use Livewire\Attributes\Computed;

#[Computed]
public function posts()
{
    return Post::with('author')->latest()->get();
}
```

```blade
<div>
    @foreach ($this->posts as $post)
        <article wire:key="{{ $post->id }}">{{ $post->title }}</article>
    @endforeach
</div>
```

`$this->`プレフィックスに注目してください。これは、Livewireにメソッドを呼び出して結果を現在のリクエストのみ（リクエスト間ではない）キャッシュするよう指示します。詳細は、プロパティドキュメントの[算出プロパティのセクション](/docs/4.x/properties#computed-properties)を参照してください。

### render()からのデータ渡し

コントローラと同様に、`render()`メソッドを使用してビューにデータを直接渡すことができます。

```php
public function render()
{
    return $this->view([
        'author' => Auth::user(),
        'currentTime' => now(),
    ]);
}
```

`render()`はコンポーネントの更新ごとに実行されることに注意してください。更新のたびに新しいデータが必要な場合を除き、ここでは高コストな操作を避けてください。

## コンポーネントの整理

Livewireはデフォルトの`resources/views/components/`ディレクトリ内のコンポーネントを自動的に検出しますが、Livewireがコンポーネントを探す場所をカスタマイズし、名前空間を使用して整理できます。

### コンポーネント名前空間

コンポーネント名前空間を使用すると、クリーンな参照構文でコンポーネントを専用のディレクトリに整理できます。

デフォルトでは、Livewireは2つの名前空間を提供します。
- `pages::` — `resources/views/pages/`を指す
- `layouts::` — `resources/views/layouts/`を指す

追加の名前空間は`config/livewire.php`ファイルで定義できます。

```php
'component_namespaces' => [
    'layouts' => resource_path('views/layouts'),
    'pages' => resource_path('views/pages'),
    'admin' => resource_path('views/admin'),    // Custom namespace
    'widgets' => resource_path('views/widgets'), // Another custom namespace
],
```

作成、レンダリング、ルーティングの際にそれらを使用します。

```shell
php artisan make:livewire admin::users-table
```

```blade
<livewire:admin::users-table />
```

```php
Route::livewire('/admin/users', 'admin::users-table');
```

### 追加のコンポーネントロケーション

デフォルト以外の追加ディレクトリでLivewireにコンポーネントを検出させたい場合は、`config/livewire.php`ファイルで設定できます。

```php
'component_locations' => [
    resource_path('views/components'),
    resource_path('views/admin/components'),
    resource_path('views/widgets'),
],
```

これで、Livewireはこれらすべてのディレクトリ内のコンポーネントを自動的に検出します。

### プログラムによる登録

より動的なシナリオ（パッケージ開発や実行時の設定など）では、サービスプロバイダでコンポーネント、ロケーション、名前空間をプログラムで登録できます。

**個々のコンポーネントを登録：**

```php
use Livewire\Livewire;

// サービスプロバイダのboot()メソッド内（例：App\Providers\AppServiceProvider）
Livewire::addComponent(
    name: 'custom-button',
    viewPath: resource_path('views/ui/button.blade.php')
);
```

**コンポーネントディレクトリを登録：**

```php
Livewire::addLocation(
    viewPath: resource_path('views/admin/components')
);
```

**名前空間を登録：**

```php
Livewire::addNamespace(
    namespace: 'ui',
    viewPath: resource_path('views/ui')
);
```

このアプローチは、条件付きでコンポーネントを登録する必要がある場合や、Livewireコンポーネントを提供するLaravelパッケージを構築する場合に役立ちます。

#### クラスベースコンポーネントの登録

クラスベースコンポーネントの場合は、同じメソッドを使用しますが、`path`の代わりに`class`パラメータを使用します。

```php
use Livewire\Livewire;

// In a service provider's boot() method (e.g., App\Providers\AppServiceProvider)

// Register an individual class-based component
Livewire::addComponent(
    name: 'todos',
    class: \App\Livewire\Todos::class
);

// Register a location for class-based components
Livewire::addLocation(
    classNamespace: 'App\\Admin\\Livewire'
);

// Create a namespace for class-based components
Livewire::addNamespace(
    namespace: 'admin',
    classNamespace: 'App\\Admin\\Livewire',
    classPath: app_path('Admin/Livewire'),
    classViewPath: resource_path('views/admin/livewire')
);
```

## クラスベースコンポーネント

Livewire v3から移行するチームや、より伝統的なLaravelの構造を好むチーム向けに、Livewireはクラスベースコンポーネントを完全にサポートしています。このアプローチでは、PHPクラスとBladeビューをそれぞれの慣例的な場所の別ファイルに分けます。

### クラスベースコンポーネントの作成

```shell
php artisan make:livewire CreatePost --class
```

これにより、2つの別ファイルを作成します。

`app/Livewire/CreatePost.php`
```php
<?php

namespace App\Livewire;

use Livewire\Component;

class CreatePost extends Component
{
	public function render()
	{
		return view('livewire.create-post');
	}
}
```

`resources/views/livewire/create-post.blade.php`
```blade
<div>
	{{-- … --}}
</div>
```

### クラスベースコンポーネントを使うべき状況

**以下の場合はクラスベースコンポーネントを使用します：**
- Livewire v2/v3から移行する場合
- チームがより伝統的なファイル構造を好む場合
- クラスベースアーキテクチャの確立した規約がある場合

**以下の場合は単一ファイルまたはマルチファイルコンポーネントを使用します：**
- 新しいLivewire v4プロジェクトを始める場合
- コンポーネントのコロケーションを改善したい場合
- 最新のLivewireの慣習を使用したい場合

### デフォルトのコンポーネントタイプの設定

デフォルトでクラスベースコンポーネントを使用したい場合は、`config/livewire.php`で設定します。

```php
'make_command' => [
    'type' => 'class',
],
```

## コンポーネントスタブのカスタマイズ

次のコマンドを実行すると、新しいコンポーネントの生成にLivewireが使用するファイル（*スタブ*）をカスタマイズできます。

```shell
php artisan livewire:stubs
```

これにより、アプリケーション内に編集可能なスタブファイルを作成します。

**単一ファイルコンポーネントのスタブ：**
* `stubs/livewire-sfc.stub` — 単一ファイルコンポーネント

**マルチファイルコンポーネントのスタブ：**
* `stubs/livewire-mfc-class.stub` — マルチファイルコンポーネント用のPHPクラス
* `stubs/livewire-mfc-view.stub` — マルチファイルコンポーネント用のBladeビュー
* `stubs/livewire-mfc-js.stub` — マルチファイルコンポーネント用のJavaScript
* `stubs/livewire-mfc-test.stub` — マルチファイルコンポーネント用のPestテスト

**クラスベースコンポーネントのスタブ：**
* `stubs/livewire.stub` — クラスベースコンポーネント用のPHPクラス
* `stubs/livewire.view.stub` — クラスベースコンポーネント用のBladeビュー

**追加のスタブ：**
* `stubs/livewire.attribute.stub` — Attributeクラス
* `stubs/livewire.form.stub` — Formクラス

公開すると、Livewireは新しいコンポーネントを生成するときに自動的にカスタムスタブを使用します。

## トラブルシューティング

### コンポーネントが見つからない

**症状：** "Component [post.create] not found"や"Unable to find component"のようなエラーメッセージ

**解決策：**
- コンポーネントファイルが期待するパスに存在することを確認する
- ビュー内のコンポーネント名がファイル構造（サブディレクトリにはドット）と一致していることを確認する
- 名前空間付きコンポーネントの場合は、名前空間を`config/livewire.php`で定義しているか、サービスプロバイダで手作業で登録していることを確認する
- ビューキャッシュをクリアしてみる：`php artisan view:clear`

### コンポーネントが空白またはレンダされない

**よくある原因：**
- Bladeテンプレートにルート要素がない（Livewireはちょうど1つのルート要素を必要とします）
- コンポーネントのPHP部分の構文エラー
- 詳細なエラーメッセージについてはLaravelのログを確認する

### クラス名の競合

**症状：** 単一ファイルコンポーネントを使用しているときにクラス名の重複に関するエラーが発生する

**解決策：** 同じ名前の単一ファイルコンポーネントが異なるディレクトリに複数ある場合に発生することがあります。次のいずれかを行ってください。
- 一方のコンポーネントを一意になるようにリネームする
- 分離をより明確にするために一方のディレクトリに名前空間を付ける

## 関連情報

- **[プロパティ](/docs/4.x/properties)** — コンポーネントの状態とデータを管理する
- **[アクション](/docs/4.x/actions)** — メソッドでユーザー操作を処理する
- **[ページ](/docs/4.x/pages)** — ルーティングでコンポーネントをフルページとして使用する
- **[ネスト](/docs/4.x/nesting)** — コンポーネントを組み合わせて相互にデータを渡す
- **[ライフサイクルフック](/docs/4.x/lifecycle-hooks)** — コンポーネントのライフサイクルの特定のポイントでコードを実行する
