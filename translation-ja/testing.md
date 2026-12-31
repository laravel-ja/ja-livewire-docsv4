
Livewireコンポーネントはテストが簡単です。内部では単なるLaravelのクラスであるため、Laravelの既存のテストツールを使用してテストできます。さらにLivewireは、コンポーネントのテストを容易にする多くの追加ユーティリティを提供しています。

**Pest**はLivewireコンポーネントをテストするための推奨フレームワークです。ドキュメント全体のアプリケーションテストの例ではPestを使用していますが、お好みであれば[PHPUnit](#using-phpunit)を使用することもできます。

## Pestのインストール

[Pest](https://pestphp.com/)は、シンプルさを重視した心地よいPHPテストフレームワークです。Livewire 4でLivewireコンポーネントをテストするための推奨方法です。

LaravelアプリケーションにPestをインストールするには、まずPHPUnit（インストールされている場合）を削除し、Pestをrequireします。

```shell
composer remove phpunit/phpunit
composer require pestphp/pest --dev --with-all-dependencies
```

次に、プロジェクトでPestを初期化します。

```shell
./vendor/bin/pest --init
```

これにより、プロジェクトに`tests/Pest.php`設定ファイルを作成します。

より詳しいインストール手順については、[Pestのインストールドキュメント](https://pestphp.com/docs/installation)を参照してください。

## ビューベースコンポーネント用のPest設定

ビューベースコンポーネント（単一ファイルまたはマルチファイル）と並べてテストを作成する場合は、Pestがこれらのテストファイルを認識できるように設定する必要があります。

まず、`tests/Pest.php`ファイルを更新して`resources/views`ディレクトリを含めます。

```php
pest()->extend(Tests\TestCase::class)
    // …
    ->in('Feature', '../resources/views');
```

これにより、Pestは`tests/Feature`ディレクトリと`resources/views`内のどこかにあるテストの両方に対して`TestCase`ベースクラスを使用します。

次に、`phpunit.xml`ファイルを更新して、コンポーネントテスト用のテストスイートを含めます。

```xml
<testsuite name="Components">
    <directory suffix=".test.php">resources/views</directory>
</testsuite>
```

これで、`./vendor/bin/pest`を実行すると、Pestはコンポーネントの隣にあるテストを認識して実行します。

## 最初のテストを作成する

`make:livewire`コマンドに`--test`フラグを追加すると、コンポーネントと一緒にPestテストファイルを生成できます。

```shell
php artisan make:livewire post.create --test
```

単一ファイルコンポーネントの場合、これにより`resources/views/components/post/⚡create.test.php`を作成します。`--mfc`を指定すると、`resources/views/components/post/⚡create/create.test.php`にテストを作成します。どちらにも同じPestテストが含まれます。

```php
<?php

use Livewire\Livewire;

it('renders successfully', function () {
    Livewire::test('post.create')
        ->assertStatus(200);
});
```

クラスベースのコンポーネントの場合は、`php artisan make:livewire post.create --class --test`により`tests/Feature/Livewire/Post/CreateTest.php`にPestテストファイルを作成します。

### ページにコンポーネントが含まれていることをテストする

最もシンプルなLivewireテストは、指定したエンドポイントがLivewireコンポーネントを含んでおり、正常にレンダすることをアサートするものです。

```php
it('component exists on the page', function () {
    $this->get('/posts/create')
        ->assertSeeLivewire('post.create');
});
```

> [!tip] スモークテストは大きな価値をもたらす
> このようなテストは「スモークテスト」と呼ばれ、アプリケーションに致命的な問題がないことを確認します。シンプルですが、メンテナンスがほとんど必要なく、ページが正常にレンダされるという基本的な信頼感を与えてくれるため、これらのテストは非常に大きな価値があります。

## ブラウザテスト

Pest v4には、Playwrightを基盤とするファーストパーティのブラウザテストサポートが含まれています。これにより、実際のブラウザでLivewireコンポーネントをテストし、ユーザーと同じように操作できます。

### ブラウザテストのインストール

まず、Pestブラウザプラグインをインストールします。

```shell
composer require pestphp/pest-plugin-browser --dev
```

次に、npm経由でPlaywrightをインストールします。

```shell
npm install playwright@latest
npx playwright install
```

ブラウザテストの完全なドキュメントについては、[Pestブラウザテストガイド](https://pestphp.com/docs/browser-testing)を参照してください。

### ブラウザテストの作成

`Livewire::test()`の代わりに、`Livewire::visit()`を使用して実際のブラウザでコンポーネントをテストできます。

```php
it('can create a new post', function () {
    Livewire::visit('post.create')
        ->type('[wire\:model="title"]', 'My first post')
        ->type('[wire\:model="content"]', 'This is the content')
        ->press('Save')
        ->assertSee('Post created successfully');
});
```

ブラウザテストはユニットテストより遅いですが、実際のブラウザ環境でコンポーネントが期待どおりに動作するというエンドツーエンドの信頼感を提供します。

使用可能なブラウザテストのアサーションの完全なリストについては、[Pestブラウザテストのアサーション](https://pestphp.com/docs/browser-testing#content-available-assertions)を参照してください。

> [!info] ブラウザテストを使用するタイミング
> クリティカルなユーザーフローや複雑なインタラクションにはブラウザテストを使用してください。ほとんどのコンポーネントテストでは、標準の`Livewire::test()`アプローチの方が速く、十分です。

## ビューのテスト

Livewireは、コンポーネントのレンダ済み出力にテキストが表示されることを確認するための`assertSee()`を提供しています。

```php
use App\Models\Post;

it('displays posts', function () {
    Post::factory()->create(['title' => 'My first post']);
    Post::factory()->create(['title' => 'My second post']);

    Livewire::test('show-posts')
        ->assertSee('My first post')
        ->assertSee('My second post');
});
```

### ビューデータのアサーション

レンダ済みの出力ではなく、ビューに渡すデータをテストすると役立つ場合があります。

```php
use App\Models\Post;

it('passes all posts to the view', function () {
    Post::factory()->count(3)->create();

    Livewire::test('show-posts')
        ->assertViewHas('posts', function ($posts) {
            return count($posts) === 3;
        });
});
```

シンプルなアサーションの場合は、期待値を直接渡すことができます。

```php
Livewire::test('show-posts')
    ->assertViewHas('postCount', 3);
```

## 認証を使用したテスト

ほとんどのアプリケーションではユーザーのログインが必要です。各テストの開始時に手作業で認証するのではなく、`actingAs()`メソッドを使用します。

```php
use App\Models\User;
use App\Models\Post;

it('user only sees their own posts', function () {
    $user = User::factory()
        ->has(Post::factory()->count(3))
        ->create();

    $stranger = User::factory()
        ->has(Post::factory()->count(2))
        ->create();

    Livewire::actingAs($user)
        ->test('show-posts')
        ->assertViewHas('posts', function ($posts) {
            return count($posts) === 3;
        });
});
```

## プロパティのテスト

Livewireは、コンポーネントのプロパティを設定およびアサートするためのユーティリティを提供しています。

プロパティを更新するには`set()`を、値を検証するには`assertSet()`を使用します。

```php
it('can set the title property', function () {
    Livewire::test('post.create')
        ->set('title', 'My amazing post')
        ->assertSet('title', 'My amazing post');
});
```

### プロパティの初期化

コンポーネントはしばしば親コンポーネントやルートパラメータからデータを受け取ります。このデータは`Livewire::test()`の第2引数として渡します。

```php
use App\Models\Post;

it('title field is populated when editing', function () {
    $post = Post::factory()->create([
        'title' => 'Existing post title',
    ]);

    Livewire::test('post.edit', ['post' => $post])
        ->assertSet('title', 'Existing post title');
});
```

### URLパラメータの設定

コンポーネントがクエリ文字列で状態を追跡するために[LivewireのURL機能](/docs/4.x/url)を使用している場合は、`withQueryParams()`を使用してURLパラメータをシミュレートします。

```php
use App\Models\Post;

it('can search posts via url query string', function () {
    Post::factory()->create(['title' => 'Laravel testing']);
    Post::factory()->create(['title' => 'Vue components']);

    Livewire::withQueryParams(['search' => 'Laravel'])
        ->test('search-posts')
        ->assertSee('Laravel testing')
        ->assertDontSee('Vue components');
});
```

### クッキーの設定

テスト用にクッキーを設定するには、`withCookie()`または`withCookies()`を使用します。

```php
it('loads discount token from cookie', function () {
    Livewire::withCookies(['discountToken' => 'SUMMER2024'])
        ->test('cart')
        ->assertSet('discountToken', 'SUMMER2024');
});
```

## アクションの呼び出し

テストでコンポーネントのアクションをトリガーするには、`call()`メソッドを使用します。

```php
use App\Models\Post;

it('can create a post', function () {
    expect(Post::count())->toBe(0);

    Livewire::test('post.create')
        ->set('title', 'My new post')
        ->set('content', 'Post content here')
        ->call('save');

    expect(Post::count())->toBe(1);
});
```

> [!tip] Pestのexpectation
> 上記の例は、アサーションにPestの`expect()`構文を使用しています。使用可能なexpectationの完全なリストについては、[Pest expectationsドキュメント](https://pestphp.com/docs/expectations)を参照してください。

アクションにパラメータを渡すこともできます。

```php
Livewire::test('post.show')
    ->call('deletePost', $postId);
```

### バリデーションのテスト

`assertHasErrors()`を使用して、バリデーションエラーが発生したことをアサートします。

```php
it('title field is required', function () {
    Livewire::test('post.create')
        ->set('title', '')
        ->call('save')
        ->assertHasErrors('title');
});
```

特定のバリデーションルールをテストします。

```php
it('title must be at least 3 characters', function () {
    Livewire::test('post.create')
        ->set('title', 'ab')
        ->call('save')
        ->assertHasErrors(['title' => ['min:3']]);
});
```

### 認可のテスト

`assertUnauthorized()`と`assertForbidden()`を使用して、認可チェックが正しく機能することを確認します。

```php
use App\Models\User;
use App\Models\Post;

it('cannot update another users post', function () {
    $user = User::factory()->create();
    $stranger = User::factory()->create();
    $post = Post::factory()->for($stranger)->create();

    Livewire::actingAs($user)
        ->test('post.edit', ['post' => $post])
        ->set('title', 'Hacked!')
        ->call('save')
        ->assertForbidden();
});
```

### リダイレクトのテスト

アクションがリダイレクトを実行したことをアサートします。

```php
it('redirects to posts index after creating', function () {
    Livewire::test('post.create')
        ->set('title', 'New post')
        ->set('content', 'Content here')
        ->call('save')
        ->assertRedirect('/posts');
});
```

名前付きルートやページコンポーネントへのリダイレクトもアサートできます。

```php
->assertRedirect(route('posts.index'));
->assertRedirectToRoute('posts.index');
```

### イベントのテスト

コンポーネントがイベントをディスパッチしたことをアサートします。

```php
it('dispatches event when post is created', function () {
    Livewire::test('post.create')
        ->set('title', 'New post')
        ->call('save')
        ->assertDispatched('post-created');
});
```

コンポーネント間のイベント通信をテストします。

```php
it('updates post count when event is dispatched', function () {
    $badge = Livewire::test('post-count-badge')
        ->assertSee('0');

    Livewire::test('post.create')
        ->set('title', 'New post')
        ->call('save')
        ->assertDispatched('post-created');

    $badge->dispatch('post-created')
        ->assertSee('1');
});
```

コンポーネントがイベントを特定のパラメータでディスパッチしたことをアサートします。

```php
it('dispatches notification when deleting post', function () {
    Livewire::test('post.show')
        ->call('delete', postId: 3)
        ->assertDispatched('notify', message: 'Post deleted');
});
```

複雑なアサーションにはクロージャを使用します。

```php
it('dispatches event with correct data', function () {
    Livewire::test('post.show')
        ->call('delete', postId: 3)
        ->assertDispatched('notify', function ($event, $params) {
            return ($params['message'] ?? '') === 'Post deleted';
        });
});
```

### レンダリングをスキップした場合のテスト

`assertRenderSkipped()`を使用して、アクションまたはイベントリスナが`$this->skipRender()`または`#[Renderless]`でレンダリングをスキップしたことを検証します。たとえば、通知バッジは別の通知のイベントを受け取ったときにレンダリングをスキップする場合があります。

```php
it('skips rendering for unrelated notifications', function () {
    Livewire::test('notification-badge', ['notificationId' => 1])
        ->dispatch('notification-read', notificationId: 999)
        ->assertRenderSkipped();
});
```

`assertRenderNotSkipped()`を使用して、結果のHTMLが変更されていなくてもレンダリングを実行したことを検証します。どちらのアサーションも最新のリクエストをチェックします。`skipRender()`に置換用のHTMLを渡しても、コンポーネントのレンダリングをスキップしたものとして扱われます。

### JS評価のテスト

コンポーネントが`$this->js()`を介してJavaScriptを評価したことをアサートします。

```php
it('shows an alert after saving', function () {
    Livewire::test('post.create')
        ->set('title', 'New post')
        ->call('save')
        ->assertJs("alert('Post saved!')");
});
```

JSを評価しなかったこともアサートできます。

```php
->assertNoJs();
```

## PHPUnitの使用

Pestが推奨されていますが、LivewireコンポーネントのテストにPHPUnitをまったく問題なく使用できます。同じテストユーティリティがすべてPHPUnitの構文で動作します。

比較のためにPHPUnitの例を示します。

```php
<?php

namespace Tests\Feature\Livewire;

use Livewire\Livewire;
use App\Models\Post;
use Tests\TestCase;

class CreatePostTest extends TestCase
{
    public function test_can_create_post()
    {
        $this->assertEquals(0, Post::count());

        Livewire::test('post.create')
            ->set('title', 'My new post')
            ->set('content', 'Post content')
            ->call('save');

        $this->assertEquals(1, Post::count());
    }

    public function test_title_is_required()
    {
        Livewire::test('post.create')
            ->set('title', '')
            ->call('save')
            ->assertHasErrors('title');
    }
}
```

このページで説明したすべての機能は、PHPUnitでも同様に動作します。Pestのアサーション構文の代わりにPHPUnitのアサーション構文を使用するだけです。

> [!tip] Pestを試してみることを検討してください
> Pestのよりエレガントな構文や機能を試してみたい場合は、[pestphp.com](https://pestphp.com/)で詳しく学んでください。

## 利用可能なすべてのテストメソッド

以下は、利用可能なすべてのLivewireテストメソッドの包括的なリファレンスです。

### セットアップメソッド

| メソッド                                                  | 説明                                                                                                      |
|---------------------------------------------------------|------------------------------------------------------------------------------------------------------------------|
| `Livewire::test('post.create')`                      | `post.create`コンポーネントをテストします |
| `Livewire::test(UpdatePost::class, ['post' => $post])`                      | `mount()`に渡すパラメータと共に`UpdatePost`コンポーネントをテストします |
| `Livewire::actingAs($user)`                      | テストの認証済みユーザーを設定します |
| `Livewire::withQueryParams(['search' => '...'])`                      | URLクエリパラメータを設定します（例：`?search=...`） |
| `Livewire::withCookie('name', 'value')`                      | テスト用にクッキーを設定します |
| `Livewire::withCookies(['color' => 'blue', 'name' => 'Taylor'])`                      | 複数のクッキーを設定します |
| `Livewire::withHeaders(['X-Header' => 'value'])`                      | カスタムヘッダを設定します |
| `Livewire::withoutLazyLoading()`                      | このテスト内のすべてのコンポーネントで遅延読み込みを無効にします |

### コンポーネントとのインタラクション

| メソッド                                                  | 説明                                                                                                      |
|---------------------------------------------------------|------------------------------------------------------------------------------------------------------------------|
| `set('title', '...')`                      | `title`プロパティを指定した値に設定します |
| `set(['title' => '...', 'content' => '...'])`                      | 配列を使用して複数のプロパティを設定します |
| `toggle('sortAsc')`                      | `true`と`false`の間でブールプロパティを切り替えます |
| `call('save')`                      | `save`アクション/メソッドを呼び出します |
| `call('remove', $postId)`                      | パラメータを指定してメソッドを呼び出します |
| `refresh()`                      | コンポーネントの再レンダリングをトリガーします |
| `dispatch('post-created')`                      | コンポーネントからイベントをディスパッチします |
| `dispatch('post-created', postId: $post->id)`                      | パラメータを指定してイベントをディスパッチします |

### アサーション

| メソッド                                                | 説明                                                                                                                                                                          |
|-------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `assertSet('title', '...')`                           | プロパティが指定した値に等しいことをアサートします |
| `assertNotSet('title', '...')`                        | プロパティが指定した値に等しくないことをアサートします |
| `assertCount('posts', 3)`                             | プロパティが3個のアイテムを含むことをアサートします |
| `assertRenderSkipped()`                              | 最新のリクエスト中にコンポーネントがレンダリングをスキップしたことをアサートします |
| `assertRenderNotSkipped()`                           | 最新のリクエスト中にコンポーネントがレンダリングをスキップしなかったことをアサートします |
| `assertSee('...')`                             | レンダ済みのHTMLに指定したテキストが含まれていることをアサートします |
| `assertDontSee('...')`                         | レンダ済みのHTMLに指定したテキストが含まれていないことをアサートします |
| `assertSeeHtml('<div>...</div>')`                     | レンダ出力に生のHTMLが含まれていることをアサートします |
| `assertDontSeeHtml('<div>...</div>')`                 | レンダ出力に生のHTMLが含まれていないことをアサートします |
| `assertSeeInOrder(['first', 'second'])`                    | レンダ出力に文字列が順番に表示されることをアサートします |
| `assertDispatched('post-created')`                    | コンポーネントがイベントをディスパッチしたことをアサートします |
| `assertNotDispatched('post-created')`                 | コンポーネントがイベントをディスパッチしなかったことをアサートします |
| `assertHasErrors('title')`                            | プロパティのバリデーションが失敗したことをアサートします |
| `assertHasErrors(['title' => ['required', 'min:6']])`   | 特定のバリデーションルールが失敗したことをアサートします |
| `assertHasNoErrors('title')`                          | プロパティにバリデーションエラーがないことをアサートします |
| `assertRedirect()`                                    | コンポーネントがリダイレクトをトリガーしたことをアサートします |
| `assertRedirect('/posts')`                            | 特定のURLへのリダイレクトをアサートします |
| `assertRedirectToRoute('posts.index')`       | 名前付きルートへのリダイレクトをアサートします |
| `assertNoRedirect()`                                  | コンポーネントがリダイレクトをトリガーしなかったことをアサートします |
| `assertViewHas('posts')`                              | コンポーネントがビューにデータを渡したことをアサートします |
| `assertViewHas('postCount', 3)`                       | ビューデータが特定の値を持つことをアサートします |
| `assertViewHas('posts', function ($posts) { ... })`   | ビューデータがカスタムバリデーションを通過することをアサートします |
| `assertViewIs('livewire.show-posts')`                 | コンポーネントが特定のビューをレンダしたことをアサートします |
| `assertJs("alert('...')")`                            | コンポーネントがJS式を評価したことをアサートします |
| `assertNoJs()`                                        | コンポーネントがJSを評価しなかったことをアサートします |
| `assertFileDownloaded()`                              | コンポーネントがファイルダウンロードをトリガーしたことをアサートします |
| `assertFileDownloaded($filename)`                     | 特定のファイルがダウンロードされたことをアサートします |
| `assertUnauthorized()`                                | コンポーネントが認可例外を投げたことをアサートします（401） |
| `assertForbidden()`                                   | アクセスが拒否されたことをアサートします（403） |
| `assertStatus(500)`                                   | コンポーネントが特定のステータスコードを返したことをアサートします |

## 関連項目

- **[アクション](/docs/4.x/actions)** — コンポーネントのアクションとインタラクションをテストする
- **[フォーム](/docs/4.x/forms)** — フォーム送信とバリデーションをテストする
- **[イベント](/docs/4.x/events)** — イベントのディスパッチとリッスンをテストする
- **[コンポーネント](/docs/4.x/components)** — テスト可能なコンポーネント構造を作成する
