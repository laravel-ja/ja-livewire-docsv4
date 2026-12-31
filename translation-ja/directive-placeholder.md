`@placeholder` ディレクティブは、遅延コンポーネントやアイランドのロード中にカスタムコンテンツを表示します。

## 遅延コンポーネントでの基本的な使い方

単一ファイルコンポーネントとマルチファイルコンポーネントでは、`@placeholder` を使ってロード中に表示する内容を指定します。

```php
<?php // resources/views/components/⚡revenue.blade.php

use Livewire\Component;
use App\Models\Transaction;

new class extends Component {
    public $amount;

    public function mount()
    {
        // 遅いデータベースクエリ
        $this->amount = Transaction::monthToDate()->sum('amount');
    }
};
?>

@placeholder
    <div>
        <!-- ローディングスピナー-->
        <svg class="animate-spin h-5 w-5">...</svg>
    </div>
@endplaceholder

<div>
    Revenue this month: {{ $amount }}
</div>
```

`<livewire:revenue lazy />` でレンダすると、コンポーネントがロードするまでプレースホルダが表示されます。

> [!tip] ビューベースのコンポーネントのみ
> `@@placeholder` ディレクティブは、単一ファイルコンポーネントとマルチファイルコンポーネントで動作します。クラスベースのコンポーネントでは、代わりに `placeholder()` メソッドを使用してください。

> [!warning] ルート要素のタイプを一致させる
> プレースホルダとコンポーネントは、同じルート要素タイプを共有する必要があります。プレースホルダが `<div>` を使用している場合、コンポーネントも `<div>` を使用する必要があります。

## アイランドでの使い方

遅延アイランド内で `@placeholder` を使用して、ロード中の状態をカスタマイズします。

```blade
@island(lazy: true)
    @placeholder
        <div class="animate-pulse">
            <div class="h-32 bg-gray-200 rounded"></div>
        </div>
    @endplaceholder

    <div>
        Revenue: {{ $this->revenue }}

        <button type="button" wire:click="$refresh">Refresh</button>
    </div>
@endisland
```

プレースホルダはアイランドのロード中に表示され、その後、実際のコンテンツに置き換わります。

## スケルトンプレースホルダ

プレースホルダは、コンテンツのレイアウトに合わせたスケルトンローダーに最適です。

```blade
@placeholder
    <div class="space-y-4">
        <div class="h-4 bg-gray-200 rounded w-3/4"></div>
        <div class="h-4 bg-gray-200 rounded"></div>
        <div class="h-4 bg-gray-200 rounded w-5/6"></div>
    </div>
@endplaceholder

<div>
    <!-- 実際のコンテンツ-->
    <h2>{{ $post->title }}</h2>
    <p>{{ $post->content }}</p>
</div>
```

## 詳細情報

遅延コンポーネントのロードについては、[遅延ロードのドキュメント](/docs/4.x/lazy)を参照してください。

アイランドのロード状態については、[アイランドのドキュメント](/docs/4.x/islands)を参照してください。
