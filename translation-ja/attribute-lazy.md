`#[Lazy]`属性を使用すると、コンポーネントはビューポートに表示されたときにのみロードするため、遅いコンポーネントが初回ページレンダをブロックするのを防ぎます。

## 基本的な使い方

遅延ロードするコンポーネントに`#[Lazy]`属性を適用します。

```php
<?php // resources/views/components/⚡revenue.blade.php

use Livewire\Attributes\Lazy;
use Livewire\Component;
use App\Models\Transaction;

new #[Lazy] class extends Component { // [tl! highlight]
    public $amount;

    public function mount()
    {
        // 遅いデータベースクエリ
        $this->amount = Transaction::monthToDate()->sum('amount');
    }
};
?>

<div>
    Revenue this month: {{ $amount }}
</div>
```

`#[Lazy]`を使用すると、コンポーネントは最初に空の`<div></div>`としてレンダし、ビューポートに入ったとき（通常はユーザーがスクロールして到達したとき）にロードします。

## 遅延ロードと遅延実行の違い

Livewireはコンポーネントのロードを遅延させる2つの方法を提供しています。

* **遅延ロード（`#[Lazy]`）** - コンポーネントはビューポートに表示されたとき（ユーザーがスクロールして到達したとき）にロードします
* **遅延実行（`#[Defer]`）** - コンポーネントは初回ページロードが完了した直後にロードします

ユーザーがスクロールして到達しないかもしれない画面外のコンポーネントには遅延ロードを使用します。常に表示されるがページのレンダ後にロードしたいコンポーネントには遅延実行を使用します。

## プレースホルダのレンダ

デフォルトでは、Livewireはコンポーネントをロードする前に空の`<div></div>`をレンダします。`placeholder()`メソッドを使用してカスタムプレースホルダを指定できます。

```php
<?php // resources/views/components/⚡revenue.blade.php

use Livewire\Attributes\Lazy;
use Livewire\Component;
use App\Models\Transaction;

new #[Lazy] class extends Component {
    public $amount;

    public function mount()
    {
        $this->amount = Transaction::monthToDate()->sum('amount');
    }

    public function placeholder() // [tl! highlight:start]
    {
        return <<<'HTML'
        <div>
            <div class="animate-pulse bg-gray-200 h-20 rounded"></div>
        </div>
        HTML;
    } // [tl! highlight:end]
};
?>

<div>
    Revenue this month: {{ $amount }}
</div>
```

コンポーネントがビューポートに入ってロードするまで、ユーザーにはスケルトンプレースホルダが表示されます。

> [!warning] プレースホルダの要素タイプを一致させる
> プレースホルダのルート要素が`<div>`の場合、コンポーネントも`<div>`要素を使用する必要があります。

## リクエストのバンドル

デフォルトでは、遅延コンポーネントは独立したネットワークリクエストで並行してロードします。複数の遅延コンポーネントを単一のリクエストにバンドルするには、`bundle`パラメータを使用します。

```php
<?php // resources/views/components/⚡revenue.blade.php

use Livewire\Attributes\Lazy;
use Livewire\Component;

new #[Lazy(bundle: true)] class extends Component { // [tl! highlight]
    // …
};
```

これで、ページに10個の`revenue`コンポーネントがある場合、10個すべてが10件の並行リクエストではなく、1つのバンドルしたネットワークリクエストでロードします。

## 代替の方法

### lazyパラメータを使用する

属性の代わりに、`lazy`パラメータを使用して特定のコンポーネントインスタンスを遅延ロードできます。

```blade
<livewire:revenue lazy />
```

これは、コンポーネントの特定のインスタンスのみを遅延ロードしたい場合に便利です。

### 属性をオーバーライドする

コンポーネントに`#[Lazy]`があるが、特定のケースではすぐにロードしたい場合は、オーバーライドできます。

```blade
<livewire:revenue :lazy="false" />
```

## 使用するタイミング

次のような場合に`#[Lazy]`を使用します。

* コンポーネントに、ページのロードを遅延させる遅い操作（データベースクエリ、API呼び出し）が含まれている
* コンポーネントが画面外にあり、ユーザーがスクロールして到達しない可能性がある
* ページをより速く表示して体感パフォーマンスを改善したい
* 1つのページに負荷の高いコンポーネントが複数ある

## 詳細情報

プレースホルダ、バンドル戦略、propsの受け渡しなど、遅延ロードの完全なドキュメントについては、[遅延ロードのドキュメント](/docs/4.x/lazy)を参照してください。

## リファレンス

```php
#[Lazy(
    bool|null $bundle = null,
)]
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$bundle` | `bool\|null` | `null` | 複数の遅延コンポーネントを単一のネットワークリクエストにバンドルする |
