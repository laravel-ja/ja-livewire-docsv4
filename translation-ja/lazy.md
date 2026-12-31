Livewireでは、初期ページロードを遅くする可能性のあるコンポーネントを遅延ロードできます。

## 遅延ロードと遅延実行

Livewireはコンポーネントのロードを遅延させる2つの方法を提供します。

- **遅延ロード（`lazy`）**: コンポーネントはビューポートに表示されたときにロードします（ユーザーがスクロールして表示したとき）
- **遅延実行（`defer`）**: コンポーネントは初回ページロード完了直後にロードします

どちらのアプローチも遅いコンポーネントが初回ページレンダをブロックするのを防ぎますが、コンポーネントが実際にロードするタイミングが異なります。

## 基本的な例

たとえば、`mount()`に遅いデータベースクエリを含む`revenue`コンポーネントがあるとします。

```php
<?php // resources/views/components/⚡revenue.blade.php

use Livewire\Component;
use App\Models\Transaction;

new class extends Component {
    public $amount;

    public function mount()
    {
        // 遅いデータベースクエリ...
        $this->amount = Transaction::monthToDate()->sum('amount');
    }
};
?>

<div>
    Revenue this month: {{ $amount }}
</div>
```

遅延ロードを使用しない場合、このコンポーネントはページ全体のロードを遅延させ、アプリケーション全体の動作が遅く感じられます。

遅延ロードを有効にするには、`lazy` パラメータをコンポーネントに渡します。

```blade
<livewire:revenue lazy />
```

これで、Livewire はコンポーネントをすぐにロードする代わりに、このコンポーネントをスキップし、コンポーネントなしでページをロードします。次に、コンポーネントがビューポートに表示されると、Livewire はネットワークリクエストを行い、このコンポーネントをページに完全にロードします。

> [!info] 遅延リクエストと遅延実行リクエストはデフォルトで分離されています
> Livewireの他のネットワークリクエストとは異なり、遅延および遅延実行コンポーネントの更新を、サーバに送信する際に互いに分離します。これにより、各コンポーネントを並列でロードしてロードを高速に保ちます。[コンポーネントのバンドルに関する詳細はこちら →](#bundling-multiple-lazy-components)

## プレースホルダーHTMLのレンダリング

デフォルトでは、Livewire はコンポーネントを完全にロードする前に、空の `<div></div>` を挿入します。コンポーネントは最初はユーザーには見えないため、コンポーネントが突然ページに表示されると、唐突に感じられることがあります。

コンポーネントがロード中であることをユーザーに示すには、ローディングスピナーやスケルトンプレースホルダーなどのプレースホルダーHTMLをレンダできます。

### @placeholderディレクティブの使用

単一ファイルおよびマルチファイルコンポーネントの場合は、ビューで`@placeholder`ディレクティブを直接使用して、プレースホルダーコンテンツを指定できます。

```php
<?php // resources/views/components/⚡revenue.blade.php

use Livewire\Component;
use App\Models\Transaction;

new class extends Component {
    public $amount;

    public function mount()
    {
        // 遅いデータベースクエリ...
        $this->amount = Transaction::monthToDate()->sum('amount');
    }
};
?>

@placeholder
    <div>
        <!-- ローディングスピナー-->
        <svg>...</svg>
    </div>
@endplaceholder

<div>
    Revenue this month: {{ $amount }}
</div>
```

`@placeholder`と`@endplaceholder`の間のコンテンツは、コンポーネントがロードされている間に表示され、ロード完了後に実際のコンポーネントコンテンツに置き換わります。

> [!tip] プレースホルダーディレクティブはビューベースのコンポーネント専用です
> `@placeholder`ディレクティブはビューベースのコンポーネント（単一ファイルおよびマルチファイルコンポーネント）でのみ利用できます。クラスベースのコンポーネントの場合は、代わりに`placeholder()`メソッドを使用してください。

> [!warning] プレースホルダーとコンポーネントは同じ要素タイプを共有する必要があります
> たとえば、プレースホルダーのルート要素タイプが「div」の場合、コンポーネントも「div」要素を使用する必要があります。

### placeholder()メソッドの使用

クラスベースのコンポーネントの場合、またはプログラムによる制御を好む場合は、HTMLを返す`placeholder()`メソッドを定義できます。

```php
<?php

namespace App\Livewire;

use Livewire\Component;
use App\Models\Transaction;

class Revenue extends Component
{
    public $amount;

    public function mount()
    {
        // 遅いデータベースクエリ...
        $this->amount = Transaction::monthToDate()->sum('amount');
    }

    public function placeholder()
    {
        return <<<'HTML'
        <div>
            <!-- ローディングスピナー-->
            <svg>...</svg>
        </div>
        HTML;
    }

    public function render()
    {
        return view('livewire.revenue');
    }
}
```

より複雑なローダー（スケルトンなど）の場合は、`placeholder()`メソッドから`view`を返すことができます。

```php
public function placeholder(array $params = [])
{
    return view('livewire.placeholders.skeleton', $params);
}
```

遅延ロード中のコンポーネントからのパラメータは、`placeholder()`メソッドに渡す`$params`引数として使用できます。

## ページロード直後のロード

デフォルトでは、遅延ロードしたコンポーネントは、たとえばユーザーがスクロールしたときにブラウザのビューポートに入るまで完全にはロードしません。

ビューポートに入るのを待たずに、ページのロード直後にコンポーネントをロードしたい場合は、代わりに`defer`パラメータを使用できます。

```blade
<livewire:revenue defer />
```

これで、このコンポーネントはビューポート内に表示されるのを待たずに、ページの準備ができ次第ロードします。

また、`#[Defer]`属性を使用して、コンポーネントをデフォルトで遅延実行ロードにすることもできます。

```php
<?php

namespace App\Livewire;

use Livewire\Component;
use Livewire\Attributes\Defer;

#[Defer]
class Revenue extends Component
{
    // …
}
```

> [!tip] 旧on-load構文
> `lazy="on-load"`も使用でき、`defer`と同じように動作します。新しいコードには`defer`パラメータを推奨します。

## プロパティの受け渡し

一般に、`lazy` コンポーネントは通常のコンポーネントと同じように扱うことができます。外部からデータを渡すことができるためです。

たとえば、親コンポーネントから `Revenue` コンポーネントに時間間隔を渡すシナリオを次に示します。

```blade
<input type="date" wire:model="start">
<input type="date" wire:model="end">

<livewire:revenue lazy :$start :$end />
```

他のコンポーネントと同様に、`mount()` でこのデータを受け入れることができます。

```php
<?php // resources/views/components/⚡revenue.blade.php

use Livewire\Component;
use App\Models\Transaction;

new class extends Component {
    public $amount;

    public function mount($start, $end)
    {
        // コストのかかるデータベースクエリ...
        $this->amount = Transactions::between($start, $end)->sum('amount');
    }
};
?>

@placeholder
    <div>
        <!-- ローディングスピナー-->
        <svg>...</svg>
    </div>
@endplaceholder

<div>
    Revenue this month: {{ $amount }}
</div>
```

ただし、通常のコンポーネントのロードとは異なり、`lazy` コンポーネントは渡したすべてのプロパティをシリアル化または "デハイドレート" し、コンポーネントを完全にロードするまでクライアント側に一時的に保存する必要があります。

たとえば、次のように`revenue`コンポーネントにEloquentモデルを渡したい場合があります。

```blade
<livewire:revenue lazy :$user />
```

通常のコンポーネントでは、実際のPHPのメモリ内`$user`モデルを`revenue`の`mount()`メソッドに渡します。ただし、次のネットワークリクエストまで`mount()`を実行しないため、Livewireは内部的に`$user`をJSONにシリアライズし、次のリクエストを処理する前にデータベースから再クエリします。

通常、このシリアル化によってアプリケーションの動作に違いが生じることはありません。

## デフォルトで遅延ロードを強制する

コンポーネントのすべての使用を遅延ロードまたは遅延実行にすることを強制したい場合は、コンポーネントクラスの上に`#[Lazy]`または`#[Defer]`属性を追加できます。

```php
<?php

namespace App\Livewire;

use Livewire\Component;
use Livewire\Attributes\Lazy;

#[Lazy]
class Revenue extends Component
{
    // …
}
```

または遅延実行ロードの場合。

```php
<?php

namespace App\Livewire;

use Livewire\Component;
use Livewire\Attributes\Defer;

#[Defer]
class Revenue extends Component
{
    // …
}
```

コンポーネントをレンダするときにこれらのデフォルトを上書きできます。

```blade
{{-- 遅延読み込みを無効化--}}
<livewire:revenue :lazy="false" />

{{-- Disable deferred loading --}}
<livewire:revenue :defer="false" />
```

## 複数の遅延コンポーネントのバンドル

デフォルトでは、ページに遅延ロードしたコンポーネントが複数ある場合、各コンポーネントは並列で独立したネットワークリクエストを行います。これは各コンポーネントが独立してロードするため、パフォーマンスにとってしばしば望ましい動作です。

ただし、ページに多数の遅延コンポーネントがある場合は、サーバのオーバーヘッドを削減するために、それらを単一のネットワークリクエストにバンドルしたい場合があります。

### bundleパラメータの使用

`bundle: true`パラメータを使用してバンドルを有効にできます。

```php
<?php

namespace App\Livewire;

use Livewire\Component;
use Livewire\Attributes\Lazy;

#[Lazy(bundle: true)]
class Revenue extends Component
{
    // …
}
```

これで、同じページに10個の`Revenue`コンポーネントがある場合、ページのロード時に10個すべての更新をバンドルし、単一のネットワークリクエストとしてサーバに送信します。

### bundle修飾子の使用

コンポーネントをレンダするときにbundle修飾子を使用して、インラインでバンドルを有効にすることもできます。

```blade
<livewire:revenue lazy.bundle />
```

これは遅延実行コンポーネントでも機能します。

```blade
<livewire:revenue defer.bundle />
```

または属性を使用する場合。

```php
<?php

namespace App\Livewire;

use Livewire\Component;
use Livewire\Attributes\Defer;

#[Defer(bundle: true)]
class Revenue extends Component
{
    // …
}
```

### バンドルを使用すべき場合

**バンドルを使用すべき場合：**
- 1つのページに多数（5+）の遅延または遅延実行コンポーネントがある
- コンポーネントの複雑さとロード時間が似ている
- サーバのオーバーヘッドとHTTP接続数を削減したい

**バンドルを使用すべきでない場合：**
- コンポーネントのロード時間が大きく異なる（遅いコンポーネントが速いコンポーネントをブロックする）
- 個々のコンポーネントの準備ができ次第表示したい
- ページに遅延コンポーネントが少数しかない

> [!tip] 旧isolate構文
> `isolate: false`も使用でき、`bundle: true`と同じように動作します。`bundle`パラメータは意図がより明確なため、新しいコードに推奨します。

## フルページ遅延ロード

ルートメソッドを使用して、フルページのLivewireコンポーネントを遅延ロードまたは遅延実行できます。

### フルページの遅延ロード

`->lazy()`を使用して、コンポーネントがビューポートに入ったときにロードします。

```php
Route::livewire('/dashboard', 'pages::dashboard')->lazy();
```

### フルページの遅延実行

`->defer()`を使用して、ページロード直後にコンポーネントをロードします。

```php
Route::livewire('/dashboard', 'pages::dashboard')->defer();
```

### 遅延/遅延実行ロードの無効化

コンポーネントが（`#[Lazy]`または`#[Defer]`属性により）デフォルトで遅延または遅延実行になっている場合は、`enabled: false`を使用してオプトアウトできます。

```php
Route::livewire('/dashboard', 'pages::dashboard')->lazy(enabled: false);
Route::livewire('/dashboard', 'pages::dashboard')->defer(enabled: false);
```

## デフォルトのプレースホルダービュー

すべてのコンポーネントにデフォルトのプレースホルダービューを設定する場合は、`/config/livewire.php` 設定ファイルでビューを参照することで実行できます。

```php
'component_placeholder' => 'livewire.placeholder',
```

これで、遅延ロードしたコンポーネントで `placeholder()` が定義されていない場合、Livewire は設定された Blade ビュー (この場合は `livewire.placeholder`) を使用します。

## テストでの遅延ロードの無効化

遅延コンポーネント、またはネストした遅延コンポーネントを含むページをユニットテストする場合、最終的なレンダリング結果をアサートできるように、"遅延" 動作を無効にします。そうしないと、これらのコンポーネントはテスト中にプレースホルダーとしてレンダリングします。

次のように、`Livewire::withoutLazyLoading()` テストヘルパを使用して、遅延ロードを簡単に無効にできます。

```php
<?php

use Livewire\Livewire;

it('renders the revenue component without lazy loading', function () {
    Livewire::withoutLazyLoading() // [tl! highlight]
        ->test('revenue')
        ->assertSee('Revenue this month:');
});
```

これで、このテスト用に`revenue`コンポーネントをレンダすると、`placeholder()`のレンダをスキップし、遅延ロードがまったく適用されていないかのようにコンポーネント全体をレンダします。

## 関連情報

- **[アイランド](/docs/4.x/islands)** — 1つのコンポーネント内の更新を分離する
- **[ローディング状態](/docs/4.x/loading-states)** — コンポーネントのロード中にプレースホルダーを表示する
- **[@placeholder](/docs/4.x/directive-placeholder)** — プレースホルダーコンテンツを定義する
- **[Lazy属性](/docs/4.x/attribute-lazy)** — コンポーネントを遅延ロードとしてマークする
