`#[Defer]`属性は、初期ページロードが完了した直後にコンポーネントをロードし、遅いコンポーネントがページのレンダをブロックするのを防ぎます。

## 基本的な使い方

遅延させたいコンポーネントに`#[Defer]`属性を適用します。

```php
<?php // resources/views/components/⚡revenue.blade.php

use Livewire\Attributes\Defer;
use Livewire\Component;
use App\Models\Transaction;

new #[Defer] class extends Component { // [tl! highlight]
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

`#[Defer]`を使用すると、コンポーネントは最初に空の`<div></div>`としてレンダし、その後、ビューポートに入るのを待たずに、ページのロードが完了した直後にロードします。

## LazyとDeferの違い

Livewireはコンポーネントのロードを遅らせる2つの方法を提供します。

* **Lazyロード（`#[Lazy]`）** - コンポーネントはビューポートに表示されたとき（ユーザーがスクロールして到達したとき）にロードします
* **Deferロード（`#[Defer]`）** - コンポーネントは初期ページロードが完了した直後にロードします

どちらも遅いコンポーネントが初期ページのレンダをブロックするのを防ぎますが、コンポーネントが実際にロードするタイミングが異なります。

## プレースホルダーのレンダリング

デフォルトでは、Livewireはコンポーネントがロードする前に空の`<div></div>`をレンダします。`placeholder()`メソッドを使用してカスタムプレースホルダーを提供できます。

```php
<?php // resources/views/components/⚡revenue.blade.php

use Livewire\Attributes\Defer;
use Livewire\Component;
use App\Models\Transaction;

new #[Defer] class extends Component {
    public $amount;

    public function mount()
    {
        $this->amount = Transaction::monthToDate()->sum('amount');
    }

    public function placeholder() // [tl! highlight:start]
    {
        return <<<'HTML'
        <div>
            <svg><!-- Loading spinner... --></svg>
        </div>
        HTML;
    } // [tl! highlight:end]
};
?>

<div>
    Revenue this month: {{ $amount }}
</div>
```

コンポーネントが完全にロードするまで、ユーザーにはロードスピナーが表示されます。

> [!warning] プレースホルダーの要素タイプを一致させる
> プレースホルダーのルート要素が`<div>`である場合、コンポーネントも`<div>`要素を使用する必要があります。

## リクエストのバンドル

デフォルトでは、遅延コンポーネントは独立したネットワークリクエストで並行してロードします。複数の遅延コンポーネントを1つのリクエストにバンドルするには、`bundle`パラメータを使用します。

```php
<?php // resources/views/components/⚡revenue.blade.php

use Livewire\Attributes\Defer;
use Livewire\Component;

new #[Defer(bundle: true)] class extends Component { // [tl! highlight]
    // …
};
```

これで、ページに10個の`revenue`コンポーネントがある場合、10個すべてが10個の並行リクエストではなく、単一のバンドルしたネットワークリクエストを介してロードします。

## 別の方法

### deferパラメータを使う

属性の代わりに、`defer`パラメータを使用して特定のコンポーネントインスタンスを遅延させることができます。

```blade
<livewire:revenue defer />
```

コンポーネントの特定のインスタンスのみを遅延させたい場合に役立ちます。

### 属性を上書きする

コンポーネントに`#[Defer]`が付いているが、特定のケースではすぐにロードしたい場合は、上書きできます。

```blade
<livewire:revenue :defer="false" />
```

## いつ使うか

次の場合に`#[Defer]`を使用します。

* コンポーネントにページのロードを遅延させる遅い処理（データベースクエリ、API呼び出し）が含まれている場合
* コンポーネントが初期ページロード時に常に表示される場合（フォールドより下にある場合は、代わりに`#[Lazy]`を使用します）
* ページをより速く表示することで体感パフォーマンスを向上させたい場合

## 詳細情報

プレースホルダーやバンドル戦略を含む、LazyロードとDeferロードの完全なドキュメントについては、[Lazyロードのドキュメント](/docs/4.x/lazy)を参照してください。

## リファレンス

```php
#[Defer(
    bool|null $bundle = null,
)]
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$bundle` | `bool\|null` | `null` | 複数の遅延コンポーネントを単一のネットワークリクエストにバンドルする |
