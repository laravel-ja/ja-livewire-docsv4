Laravelのペジネーション機能を使用すると、データのサブセットをクエリし、ユーザーがそれらの結果の*ページ*間を移動できるようにします。

Laravelのページネーターは静的なアプリケーション向けに設計されているため、非Livewireアプリでは、ページを移動するたびに、目的のページ（`?page=2`）を含む新しいURLへブラウザが完全に遷移します。

ただし、Livewireコンポーネント内でペジネーションを使用すると、ユーザーは同じページにとどまりながらページ間を移動できます。 Livewireは、現在のページをURLクエリ文字列に反映するなど、舞台裏のすべてを処理します。

## 基本的な使い方

`show-posts`コンポーネント内でペジネーションを使用し、一度に10件の投稿のみを表示する最も基本的な例を以下に示します。

> [!warning] `WithPagination`トレイトを使用する必要があります
> Livewireのペジネーション機能を利用するには、ペジネーションを含む各コンポーネントは`Livewire\WithPagination`トレイトを使用する必要があります。

```php
<?php // resources/views/components/⚡show-posts.blade.php

use Livewire\Attributes\Computed;
use Livewire\WithPagination;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    use WithPagination;

    #[Computed]
    public function posts()
    {
        return Post::paginate(10);
    }
};
```

```blade
<div>
    <div>
        @foreach ($this->posts as $post)
            <!-- … -->
        @endforeach
    </div>

    {{ $this->posts->links() }}
</div>
```

ご覧のとおり、`Post::paginate()`メソッドで表示する投稿数を制限するだけでなく、`$this->posts->links()`を使用してページナビゲーションリンクをレンダします。

Laravelを使用したペジネーションの詳細については、[Laravelの包括的なペジネーションドキュメント](https://laravel.com/docs/pagination)を確認してください。

## URLクエリ文字列のトラッキングを無効にする

デフォルトでは、Livewireのページネーターは、ブラウザのURLのクエリ文字列で現在のページを追跡します（例：`?page=2`）。

Livewireのペジネーションユーティリティを引き続き使用したいが、クエリ文字列のトラッキングを無効にしたい場合は、`WithoutUrlPagination`トレイトを使用できます。

```php
use Livewire\WithoutUrlPagination;
use Livewire\WithPagination;
use Livewire\Component;

class ShowPosts extends Component
{
    use WithPagination, WithoutUrlPagination; // [tl! highlight]

    // …
}
```

これで、ペジネーションは期待どおりに機能しますが、現在のページはクエリ文字列に表示されません。また、ページを移動しても現在のページが保持されないことも意味します。

## スクロール動作のカスタマイズ

デフォルトでは、Livewireのページネーターは、ページ変更ごとにページの一番上にスクロールします。

`links()`メソッドの`scrollTo`パラメーターに`false`を渡すことで、この動作を無効にできます。

```blade
{{ $posts->links(data: ['scrollTo' => false]) }}
```

または、CSSセレクタを`scrollTo`パラメーターに指定することもできます。Livewireは、そのセレクタに一致する最も近い要素を見つけ、ナビゲーションのたびにその要素にスクロールします。

```blade
{{ $posts->links(data: ['scrollTo' => '#paginated-posts']) }}
```

## ページのリセット

結果をソートまたはフィルタリングするとき、ページ番号を`1`にリセットしたいことがよくあります。

このため、Livewireは`$this->resetPage()`メソッドを提供し、コンポーネント内のどこからでもページ番号をリセットできます。

次のコンポーネントは、検索フォームを送信した後にこのメソッドを使用してページをリセットする方法を示しています。

```php
<?php // resources/views/components/⚡search-posts.blade.php

use Livewire\Attributes\Computed;
use Livewire\WithPagination;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    use WithPagination;

    public $query = '';

    public function search()
    {
        $this->resetPage();
    }

    #[Computed]
    public function posts()
    {
        return Post::where('title', 'like', '%'.$this->query.'%')->paginate(10);
    }
};
```

```blade
<div>
    <form wire:submit="search">
        <input type="text" wire:model="query">

        <button type="submit">Search posts</button>
    </form>

    <div>
        @foreach ($this->posts as $post)
            <!-- … -->
        @endforeach
    </div>

    {{ $this->posts->links() }}
</div>
```

これで、ユーザーが結果の`5`ページにいて、「Search posts」を押して結果をさらにフィルタリングした場合、ページは`1`にリセットされます。

### 利用可能なページナビゲーションメソッド

`$this->resetPage()`に加えて、Livewireはコンポーネントからプログラムでページ間を移動するためのその他の便利なメソッドを提供します。

| メソッド        | 説明                               |
|-----------------|-------------------------------------------|
| `$this->setPage($page)`    | ページネーターを特定のページ番号に設定します |
| `$this->resetPage()`    | ページを1に戻します |
| `$this->nextPage()`    | 次のページに進みます |
| `$this->previousPage()`    | 前のページへ移動します |

## 複数のページネーター

LaravelとLivewireの両方がURLクエリ文字列パラメーターを使用して現在のページ番号を保存および追跡するため、単一のページが複数のページネーターを含む場合は、それらに異なる名前を割り当てることが重要です。

問題をより明確に示すために、次の`show-clients`コンポーネントを考えてみましょう。

```php
<?php // resources/views/components/⚡show-clients.blade.php

use Livewire\Attributes\Computed;
use Livewire\WithPagination;
use Livewire\Component;
use App\Models\Client;

new class extends Component {
    use WithPagination;

    #[Computed]
    public function clients()
    {
        return Client::paginate(10);
    }
};
```

ご覧のとおり、上記のコンポーネントは、ペジネーション済みの*クライアント*のセットを含んでいます。 ユーザーがこの結果セットの`2`ページに移動すると、URLは次のようになります。

```
http://application.test/?page=2
```

ページが、同じくペジネーションを使用する`show-invoices`コンポーネントも含んでいるとします。各ページネーターの現在のページを個別に追跡するには、次のように2番目のページネーターに名前を指定する必要があります。

```php
<?php // resources/views/components/⚡show-invoices.blade.php

use Livewire\Attributes\Computed;
use Livewire\WithPagination;
use Livewire\Component;
use App\Models\Invoice;

new class extends Component {
    use WithPagination;

    #[Computed]
    public function invoices()
    {
        return Invoice::paginate(10, pageName: 'invoices-page');
    }
};
```

これで、`paginate`メソッドに追加した`pageName`パラメーターにより、ユーザーが*請求書*の`2`ページにアクセスすると、URLは次のものを含みます。

```
https://application.test/customers?page=2&invoices-page=2
```

名前付きページネーターでLivewireのページナビゲーションメソッドを使用する場合は、ページ名を追加のパラメーターとして指定する必要があります。

```php
$this->setPage(2, pageName: 'invoices-page');

$this->resetPage(pageName: 'invoices-page');

$this->nextPage(pageName: 'invoices-page');

$this->previousPage(pageName: 'invoices-page');
```

## ページ更新へのフック

Livewireを使用すると、コンポーネント内で次のいずれかのメソッドを定義することにより、ページが更新される前後にコードを実行できます。

```php
<?php // resources/views/components/⚡show-posts.blade.php

use Livewire\Attributes\Computed;
use Livewire\WithPagination;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    use WithPagination;

    public function updatingPage($page)
    {
        // このコンポーネントのページが更新される前に実行されます...
    }

    public function updatedPage($page)
    {
        // このコンポーネントのページが更新された後に実行されます...
    }

    #[Computed]
    public function posts()
    {
        return Post::paginate(10);
    }
};
```

### 名前付きページネーターフック

前のフックは、デフォルトのページネーターにのみ適用されます。 名前付きページネーターを使用している場合は、ページネーターの名前を使用してメソッドを定義する必要があります。

たとえば、`invoices-page`という名前のページネーターのフックは次のようになります。

```php
public function updatingInvoicesPage($page)
{
    //
}
```

### 一般的なページネーターフック

フックメソッド名でページネーター名を参照したくない場合は、より汎用的な代替メソッドを使用し、フックメソッドの2番目の引数として`$pageName`を受け取ることができます。

```php
public function updatingPaginators($page, $pageName)
{
    // このコンポーネントのページが更新される前に実行されます...
}

public function updatedPaginators($page, $pageName)
{
    // このコンポーネントのページが更新された後に実行されます...
}
```

## シンプルテーマの使用

Laravelの`simplePaginate()`メソッドを`paginate()`の代わりに使用して、速度とシンプルさを向上させることができます。

このメソッドを使用して結果をペジネーションする場合、各ページ番号の個々のリンクの代わりに、*次へ*および*前へ*のナビゲーションリンクのみを表示します。

```php
public function render()
{
    return view('show-posts', [
        'posts' => Post::simplePaginate(10),
    ]);
}
```

シンプルなペジネーションの詳細については、[Laravelの「simplePaginator」ドキュメント](https://laravel.com/docs/pagination#simple-pagination)を確認してください。

## カーソルペジネーションの使用

Livewireは、Laravelのカーソルペジネーションもサポートしています。これは、大規模なデータセットで役立つ高速なペジネーション方法です。

```php
public function render()
{
    return view('show-posts', [
        'posts' => Post::cursorPaginate(10),
    ]);
}
```

`paginate()`または`simplePaginate()`の代わりに`cursorPaginate()`を使用すると、アプリケーションのURLのクエリ文字列には、標準のページ番号の代わりに、エンコード済みの*カーソル*を格納します。 例。

```
https://example.com/posts?cursor=eyJpZCI6MTUsIl9wb2ludHNUb05leHRJdGVtcyI6dHJ1ZX0
```

カーソルペジネーションの詳細については、[Laravelのカーソルペジネーションのドキュメント](https://laravel.com/docs/pagination#cursor-pagination)をご覧ください。

## Tailwindの代わりにBootstrapを使用する

アプリケーションのCSSフレームワークとして[Tailwind](https://tailwindcss.com/)の代わりに[Bootstrap](https://getbootstrap.com/)を使用している場合は、デフォルトのTailwindビューの代わりにBootstrapスタイルのペジネーションビューを使用するようにLivewireを設定できます。

これを実現するには、アプリケーションの`config/livewire.php`ファイルの`pagination_theme`構成値を設定します。

```php
'pagination_theme' => 'bootstrap',
```

> [!info] Livewireの構成ファイルの発行
> ペジネーションテーマをカスタマイズする前に、次のコマンドを実行してLivewireの構成ファイルをアプリケーションの`/config`ディレクトリに発行しておく必要があります。
> ```shell
> php artisan livewire:config
> ```

## デフォルトのペジネーションビューの変更

アプリケーションのスタイルに合わせてLivewireのペジネーションビューを変更する場合は、次のコマンドを使用して*発行*することで変更できます。

```shell
php artisan livewire:publish --pagination
```

このコマンドを実行すると、次の4つのファイルを`resources/views/vendor/livewire`ディレクトリに配置します。

| ビューファイル名        | 説明                               |
|-----------------|-------------------------------------------|
| `tailwind.blade.php`    | 標準のTailwindペジネーションテーマ |
| `tailwind-simple.blade.php`    | *シンプル*なTailwindペジネーションテーマ |
| `bootstrap.blade.php`    | 標準のBootstrapペジネーションテーマ |
| `bootstrap-simple.blade.php`    | *シンプル*なBootstrapペジネーションテーマ |

ファイルを発行すると、それらを完全に制御できます。 ペジネーション済みの結果の`->links()`メソッドをテンプレート内で使用してペジネーションリンクをレンダリングすると、Livewireは独自のファイルの代わりにこれらのファイルを使用します。

## カスタムペジネーションビューの使用

Livewireのペジネーションビューを完全にバイパスしたい場合は、次の2つの方法のいずれかで独自のビューをレンダリングできます。

1. Bladeビューの`->links()`メソッド
2. コンポーネントの`paginationView()`または`paginationSimpleView()`メソッド

### `->links()`経由

最初のアプローチは、カスタムペジネーションBladeビュー名を`->links()`メソッドに直接渡すことです。

```blade
{{ $posts->links('custom-pagination-links') }}
```

ペジネーションリンクをレンダリングすると、Livewireは`resources/views/custom-pagination-links.blade.php`にあるビューを探します。

### `paginationView()`または`paginationSimpleView()`経由

2番目のアプローチは、使用するビューの名前を返す`paginationView`または`paginationSimpleView`メソッドをコンポーネント内で宣言することです。

```php
public function paginationView()
{
    return 'custom-pagination-links-view';
}

public function paginationSimpleView()
{
    return 'custom-simple-pagination-links-view';
}
```

### ペジネーションビューのサンプル

以下は、参考のために、シンプルなLivewireペジネーションビューのスタイルなしのサンプルです。

ご覧のとおり、ボタンに`wire:click="nextPage"`を追加することで、`$this->nextPage()`のようなLivewireのページナビゲーションヘルパをテンプレート内で直接使用できます。

```blade
<div>
    @if ($paginator->hasPages())
        <nav role="navigation" aria-label="Pagination Navigation">
            <span>
                @if ($paginator->onFirstPage())
                    <span>Previous</span>
                @else
                    <button wire:click="previousPage" wire:loading.attr="disabled" rel="prev">Previous</button>
                @endif
            </span>

            <span>
                @if ($paginator->onLastPage())
                    <span>Next</span>
                @else
                    <button wire:click="nextPage" wire:loading.attr="disabled" rel="next">Next</button>
                @endif
            </span>
        </nav>
    @endif
</div>
```

視覚的なローディング状態（不透明度の変更など）のみが必要な場合は、代わりにLivewireの自動`data-loading`属性とTailwindクラスを使用できます。

```blade
<button wire:click="nextPage" class="data-loading:opacity-50" rel="next">
    Next
</button>
```

[ローディング状態の詳細はこちら →](/docs/4.x/loading-states)

## 関連項目

- **[URLクエリパラメータ](/docs/4.x/url)** — ペジネーションの状態をURLと同期する
- **[ローディング状態](/docs/4.x/loading-states)** — ページ変更中のフィードバックを表示する
- **[算出プロパティ](/docs/4.x/computed-properties)** — ペジネーション済みのデータを効率的にクエリする

