Livewireを使用すると、コンポーネントのプロパティをURLのクエリ文字列に保存できます。たとえば、コンポーネント内の `$search` プロパティをURLに含めたい場合があります: `https://example.com/users?search=bob`。これは、フィルタリング、ソート、ペジネーションなどの場合に特に役立ちます。ユーザーがページの特定の状態を共有したり、ブックマークしたりできるようになります。

## 基本的な使い方

以下は、シンプルなテキスト入力を使って名前でユーザーを検索できる `show-users` コンポーネントです。

```php
<?php // resources/views/components/⚡show-users.blade.php

use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\User;

new class extends Component {
    public $search = '';

    #[Computed]
    public function users()
    {
        return User::search($this->search)->get();
    }
};
```

```blade
<div>
    <input type="text" wire:model.live="search">

    <ul>
        @foreach ($this->users as $user)
            <li wire:key="{{ $user->id }}">{{ $user->name }}</li>
        @endforeach
    </ul>
</div>
```

ご覧のとおり、テキスト入力で `wire:model.live="search"` を使用しているため、ユーザーがフィールドに入力すると、ネットワークリクエストを送信して `$search` プロパティを更新し、フィルタリングしたユーザーのセットをページに表示します。

ただし、訪問者がページをリフレッシュすると、検索値と結果は失われます。

訪問者がページをリフレッシュしたり、URLを共有したりできるように、検索値をページの読み込みをまたいで保持するには、次のように `$search` プロパティの上に `#[Url]` アトリビュートを追加して、検索値をURLのクエリ文字列に保存できます。

```php
<?php // resources/views/components/⚡show-users.blade.php

use Livewire\Attributes\Computed;
use Livewire\Attributes\Url;
use Livewire\Component;
use App\Models\User;

new class extends Component {
    #[Url] // [tl! highlight]
    public $search = '';

    #[Computed]
    public function users()
    {
        return User::search($this->search)->get();
    }
};
```

これで、ユーザーが検索フィールドに「bob」と入力すると、ブラウザのURLバーは次のように表示します。

```
https://example.com/users?search=bob
```

このURLを新しいブラウザウィンドウでロードすると、検索フィールドに「bob」を入力し、ユーザーの結果をそれに応じてフィルタリングします。

## URLからのプロパティの初期化

前の例で見たように、プロパティが `#[Url]` を使用している場合、URLのクエリ文字列に更新した値を保存するだけでなく、ページロード時に既存のクエリ文字列値も参照します。

たとえば、ユーザーがURL `https://example.com/users?search=bob` にアクセスすると、Livewireは `$search` の初期値を「bob」に設定します。

```php
use Livewire\Attributes\Url;
use Livewire\Component;

class ShowUsers extends Component
{
    #[Url]
    public $search = ''; // "bob"に設定されます...

    // …
}
```

### Nullableなプロパティ

デフォルトでは、`?search=` のように空のクエリ文字列エントリを含むページをロードした場合、Livewireはその値を空の文字列として扱います。多くの場合、これは予想される動作ですが、`?search=` を `null` として扱いたい場合があります。

このような場合は、次のようにnullableな型ヒントを使用できます。

```php
use Livewire\Attributes\Url;
use Livewire\Component;

class ShowUsers extends Component
{
    #[Url]
    public ?string $search; // [tl! highlight]

    // …
}
```

上記の型ヒントに `?` が存在するため、Livewireは `?search=` を認識し、 `$search` を空の文字列ではなく `null` に設定します。

これは逆の場合も同様で、アプリケーションで `$this->search = null` を設定すると、クエリ文字列に `?search=` として表示します。

## エイリアスの使用

Livewireを使用すると、URLのクエリ文字列に表示する名前を完全に制御できます。たとえば、`$search` プロパティがある場合に、実際のプロパティ名を難読化したり、`q` に短縮したりしたい場合があります。

`#[Url]` アトリビュートに `as` パラメータを指定することで、クエリ文字列エイリアスを指定できます。

```php
use Livewire\Attributes\Url;
use Livewire\Component;

class ShowUsers extends Component
{
    #[Url(as: 'q')]
    public $search = '';

    // …
}
```

これで、ユーザーが検索フィールドに「bob」と入力すると、URLは `?search=bob` ではなく `https://example.com/users?q=bob` を表示します。

## 特定の値の除外

デフォルトでは、Livewireは、値が初期化時から変わった場合にのみ、クエリ文字列にエントリを追加します。ほとんどの場合、これは望ましい動作ですが、Livewireがクエリ文字列から除外する値をより細かく制御したいシナリオがあります。このような場合は、 `except` パラメータを使用できます。

たとえば、以下のコンポーネントでは、 `$search` の初期値を `mount()` で変更しています。`search` の値が空の文字列の場合にのみブラウザがクエリ文字列から `search` を除外するように、 `#[Url]` に `except` パラメータを追加しています。

```php
use Livewire\Attributes\Url;
use Livewire\Component;

class ShowUsers extends Component
{
    #[Url(except: '')]
    public $search = '';

    public function mount() {
        $this->search = auth()->user()->username;
    }

    // …
}
```

上記の例で `except` がない場合、Livewireは `search` の値が `auth()->user()->username` の初期値と等しい場合は常に、クエリ文字列から `search` エントリを削除します。代わりに、 `except: ''` を使用しているため、Livewireは `search` が空の文字列の場合を除き、すべてのクエリ文字列値を保持します。

## ページロード時の表示

デフォルトでは、Livewireはページで値が変わった後にのみ、クエリ文字列に値を表示します。たとえば、 `$search` のデフォルト値が空の文字列 `""` の場合、実際の検索入力が空の場合、URLに値は表示しません。

値が空の場合でも、`?search` エントリを常にクエリ文字列に含める場合は、 `#[Url]` アトリビュートに `keep` パラメータを指定できます。

```php
use Livewire\Attributes\Url;
use Livewire\Component;

class ShowUsers extends Component
{
    #[Url(keep: true)]
    public $search = '';

    // …
}
```

これで、ページをロードすると、URLは次のように変わります: `https://example.com/users?search=`

## 履歴への保存

デフォルトでは、Livewireは [`history.pushState()`](https://developer.mozilla.org/en-US/docs/Web/API/History/pushState) の代わりに [`history.replaceState()`](https://developer.mozilla.org/en-US/docs/Web/API/History/replaceState) を使用してURLを変更します。これは、Livewireがクエリ文字列を更新するときに、ブラウザの履歴状態に新しいエントリを追加するのではなく、現在のエントリを変更することを意味します。

Livewireは現在の履歴を「置き換える」ため、ブラウザの「戻る」ボタンを押すと、以前の `?search=` 値ではなく、前のページに戻ります。

URLを更新するときにLivewireに `history.pushState` を強制的に使用させるには、 `#[Url]` アトリビュートに `history` パラメータを指定します。

```php
use Livewire\Attributes\Url;
use Livewire\Component;

class ShowUsers extends Component
{
    #[Url(history: true)]
    public $search = '';

    // …
}
```

上記の例では、ユーザーが検索値を「bob」から「frank」に変更してからブラウザの戻るボタンをクリックすると、以前にアクセスしたページへ移動するのではなく、検索値（およびURL）が「bob」に戻ります。

## queryStringメソッドの使用

クエリ文字列は、コンポーネントのメソッドとして定義することもできます。これは、一部のプロパティに動的なオプションがある場合に役立ちます。

```php
use Livewire\Component;

class ShowUsers extends Component
{
    // …

    protected function queryString()
    {
        return [
            'search' => [
                'as' => 'q',
            ],
        ];
    }
}
```

## Traitのフック

Livewireは、クエリ文字列用の[フック](/docs/4.x/lifecycle-hooks)も提供しています。

```php
trait WithSorting
{
    // …

    protected function queryStringWithSorting()
    {
        return [
            'sortBy' => ['as' => 'sort'],
            'sortDirection' => ['as' => 'direction'],
        ];
    }
}
```

## 関連項目

- **[プロパティ](/docs/4.x/properties)** — プロパティをURLパラメータと同期します
- **[ナビゲート](/docs/4.x/navigate)** — SPAナビゲーション中にURLの状態を維持します
- **[Url属性](/docs/4.x/attribute-url)** — プロパティをURLクエリ文字列にバインドします
- **[ページ](/docs/4.x/pages)** — ルートパラメータを扱います
