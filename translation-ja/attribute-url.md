`#[Url]`属性は、プロパティの値をURLのクエリ文字列に保存し、ユーザーがページの特定の状態を共有したりブックマークしたりできるようにします。

## 基本的な使い方

URLに永続化する必要がある任意のプロパティに`#[Url]`属性を適用します。

```php
<?php // resources/views/components/user/⚡index.blade.php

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
?>

<div>
    <input type="text" wire:model.live="search" placeholder="Search users...">

    <ul>
        @foreach ($this->users as $user)
            <li wire:key="{{ $user->id }}">{{ $user->name }}</li>
        @endforeach
    </ul>
</div>
```

ユーザーが検索フィールドに「bob」と入力すると、URLは`https://example.com/users?search=bob`に変わります。このURLを共有したりページをリフレッシュしたりしても、検索値はそのまま残ります。

## 仕組み

`#[Url]`属性は2つのことを行います。

1. **URLへの書き込み** - プロパティが変わると、クエリ文字列を更新します
2. **URLからの読み取り** - ページロード時に、クエリ文字列からプロパティを初期化します

これにより、コンポーネントの状態を共有可能かつブックマーク可能にします。

## URLとセッションの比較

`#[Url]`と`#[Session]`はどちらもプロパティの値を永続化しますが、トレードオフが異なります。

| 機能 | `#[Url]` | `#[Session]` |
|---------|----------|--------------|
| リフレッシュをまたいで保持 | ✅ | ✅ |
| URLを共有しても保持 | ✅ | ❌ |
| URLをクリーンに保つ | ❌ | ✅ |
| ユーザーに見える | ✅ | ❌ |
| 状態を共有可能 | ✅ | ❌ |

現在の状態をユーザーが共有またはブックマークできるようにしたい場合は`#[Url]`を使用します。状態を非公開にしたい場合は`#[Session]`を使用します。

## エイリアスの使用

`as`パラメータを使用して、URL内のプロパティ名を短縮または難読化できます。

```php
<?php // resources/views/components/user/⚡index.blade.php

use Livewire\Attributes\Url;
use Livewire\Component;

new class extends Component {
    #[Url(as: 'q')] // [tl! highlight]
    public $search = '';
};
```

URLは`?search=bob`の代わりに`?q=bob`を表示します。

## 値の除外

デフォルトでは、Livewireは値が初期値と異なる場合にのみクエリパラメータを追加します。これをカスタマイズするには`except`を使用します。

```php
<?php // resources/views/components/user/⚡index.blade.php

use Livewire\Attributes\Url;
use Livewire\Component;

new class extends Component {
    #[Url(except: '')] // [tl! highlight]
    public $search = '';

    public function mount()
    {
        $this->search = auth()->user()->username;
    }
};
```

これで、Livewireは`search`が空文字列の場合にのみ`search`をURLから除外し、初期のユーザー名の値と等しい場合は除外しません。

## URLに常に表示

値が空の場合でもURLにパラメータを常に含めるには、`keep`を使用します。

```php
#[Url(keep: true)] // [tl! highlight]
public $search = '';
```

値が空の場合でも、URLは常に`?search=`を表示します。

## Nullableプロパティ

空のクエリパラメータを空文字列ではなく`null`として扱うには、Nullable型ヒントを使用します。

```php
<?php // resources/views/components/user/⚡index.blade.php

use Livewire\Attributes\Url;
use Livewire\Component;

new class extends Component {
    #[Url]
    public ?string $search; // [tl! highlight]
};
```

これで、`?search=`は`$search`を`''`ではなく`null`に設定します。

## ブラウザ履歴

デフォルトでは、Livewireは`history.replaceState()`を使用してブラウザ履歴にエントリを追加せずにURLを変更します。履歴エントリを追加する（戻るボタンで以前のクエリ値を復元できるようにする）には、`history`を使用します。

```php
#[Url(history: true)] // [tl! highlight]
public $search = '';
```

これで、ブラウザの戻るボタンをクリックすると、前のページに移動する代わりに以前の検索値を復元します。

## 使用するタイミング

`#[Url]`は次のような場合に使用します。

* 検索やフィルタのインターフェイスを構築する
* ペジネーションを実装する
* 共有可能なビュー（マップの位置、選択したフィルタなど）を作成する
* ユーザーが特定の状態をブックマークできるようにする
* 状態をまたいだブラウザの進む/戻るナビゲーションをサポートする

## 例：商品のフィルタリング

複数のURLパラメータで商品をフィルタリングする実践的な例を次に示します。

```php
<?php // resources/views/pages/⚡products.blade.php

use Livewire\Attributes\Computed;
use Livewire\Attributes\Url;
use Livewire\Component;
use App\Models\Product;

new class extends Component {
    #[Url(as: 'q')]
    public $search = '';

    #[Url]
    public $category = 'all';

    #[Url]
    public $minPrice = 0;

    #[Url]
    public $maxPrice = 1000;

    #[Url]
    public $sort = 'name';

    #[Computed]
    public function products()
    {
        return Product::query()
            ->when($this->search, fn($q) => $q->search($this->search))
            ->when($this->category !== 'all', fn($q) => $q->where('category', $this->category))
            ->whereBetween('price', [$this->minPrice, $this->maxPrice])
            ->orderBy($this->sort)
            ->paginate(20);
    }
};
?>

<div>
    <input type="text" wire:model.live="search" placeholder="Search products...">

    <select wire:model.live="category">
        <option value="all">All Categories</option>
        <option value="electronics">Electronics</option>
        <option value="clothing">Clothing</option>
    </select>

    <input type="range" wire:model.live="minPrice" min="0" max="1000">
    <input type="range" wire:model.live="maxPrice" min="0" max="1000">

    <select wire:model.live="sort">
        <option value="name">Name</option>
        <option value="price">Price</option>
        <option value="created_at">Newest</option>
    </select>

    @foreach($this->products as $product)
        <div wire:key="{{ $product->id }}">{{ $product->name }} - ${{ $product->price }}</div>
    @endforeach
</div>
```

ユーザーは次のようなURLを共有できます。
```
https://example.com/products?q=laptop&category=electronics&minPrice=500&maxPrice=1500&sort=price
```

## SEOの考慮事項

クエリパラメータは検索エンジンがインデックスし、アクセス解析にも含まれます。

* **SEOに有利** - 一意のクエリの組み合わせごとに、インデックス可能な一意のURLを作成します
* **アクセス解析の追跡** - ユーザーがどのフィルタや検索を使用しているかを追跡できます
* **ソーシャルメディアで共有可能** - リンクを共有する際にクエリパラメータを保持します

## 詳細情報

URLクエリパラメータの詳細（`queryString()`メソッドやトレイトのフックを含む）は、[URLクエリパラメータのドキュメント](/docs/4.x/url)を参照してください。

## リファレンス

```php
#[Url(
    ?string $as = null,
    bool $history = false,
    bool $keep = false,
    mixed $except = null,
    mixed $nullable = null,
)]
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$as` | `?string` | `null` | URL内のクエリパラメータのカスタム名 |
| `$history` | `bool` | `false` | URLの変更をブラウザ履歴にプッシュする（戻るボタンを有効にする） |
| `$keep` | `bool` | `false` | ページを離れるときにクエリパラメータを保持する |
| `$except` | `mixed` | `null` | URLから除外する値 |
| `$nullable` | `mixed` | `null` | URLにクエリパラメータが存在しない場合に使用する値 |
