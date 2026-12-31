`@island`ディレクティブは、コンポーネント全体を再レンダせずに独立して更新される領域をコンポーネント内に作成します。

## 基本的な使い方

テンプレートの任意の部分を`@island`で囲んで、独立した領域を作成します。

```blade
<?php // resources/views/components/⚡dashboard.blade.php

use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Revenue;

new class extends Component {
    #[Computed]
    public function revenue()
    {
        // 高コストな計算
        return Revenue::yearToDate();
    }
};
?>

<div>
    @island
        <div>
            Revenue: {{ $this->revenue }}

            <button type="button" wire:click="$refresh">Refresh</button>
        </div>
    @endisland

    <div>
        <!-- その他のコンテンツ-->
    </div>
</div>
```

「Refresh」ボタンをクリックすると、アイランドのみが再レンダし、コンポーネントの残りの部分は変更されません。

## アイランドの遅延ロード

`lazy`パラメータを使用して、アイランドの初回レンダをページのロード後まで遅延させます。

```blade
@island(lazy: true)
    <div>
        Revenue: {{ $this->revenue }}
    </div>
@endisland
```

アイランドは最初にローディング状態を表示し、その後、別のリクエストでコンテンツをフェッチします。

### 遅延ロードと遅延実行の違い

デフォルトでは、`lazy`はアイランドがビューポートに表示されるまで待機します。ページのロード直後にロードするには`defer`を使用します。

```blade
{{-- Loads when scrolled into view --}}
@island(lazy: true)
    <!-- … -->
@endisland

{{-- Loads immediately after page load --}}
@island(defer: true)
    <!-- … -->
@endisland
```

## カスタムローディング状態

ロード中に表示する内容をカスタマイズするには`@placeholder`を使用します。

```blade
@island(lazy: true)
    @placeholder
        <div class="animate-pulse">
            <div class="h-32 bg-gray-200 rounded"></div>
        </div>
    @endplaceholder

    <div>
        Revenue: {{ $this->revenue }}
    </div>
@endisland
```

## 名前付きアイランド

コンポーネント内の他の場所から対象指定できるように、アイランドに名前を付けます。

```blade
@island(name: 'revenue')
    <div>Revenue: {{ $this->revenue }}</div>
@endisland

<button type="button" wire:click="$refresh" wire:island="revenue">
    Refresh revenue
</button>
```

`wire:island`ディレクティブは、更新を特定のアイランドに限定します。

## アイランドを使う理由

アイランドは、別の子コンポーネントを作成したり、propsを管理したり、コンポーネント間の通信を扱ったりするオーバーヘッドなしに、パフォーマンスの分離を提供します。

**アイランドを使うべき場合：**
* 負荷の高い計算を分離したい
* 1つのコンポーネント内に独立した更新領域が必要
* ネストしたコンポーネントよりもシンプルなアーキテクチャにしたい

[アイランドの詳細を読む →](/docs/4.x/islands)

## リファレンス

```blade
@island(
    ?string $name = null,
    bool $lazy = false,
    bool $defer = false,
)
    <!-- Content -->
@endisland
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$name` | `?string` | `null` | `wire:island`でアイランドを対象指定するための一意な名前 |
| `$lazy` | `bool` | `false` | アイランドがビューポートに表示されるまでレンダを遅延させる |
| `$defer` | `bool` | `false` | ビューポートに表示されるのを待たず、ページのロード直後にロードする |
