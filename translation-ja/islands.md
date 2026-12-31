アイランドを使用すると、Livewireコンポーネント内に独立して更新する分離した領域を作成できます。アイランド内でアクションが発生すると、コンポーネント全体ではなくそのアイランドのみが再レンダします。

これにより、個別の子コンポーネントを作成したり、propsを管理したり、コンポーネント間の通信を扱ったりするオーバーヘッドなしに、コンポーネントをより小さな部分に分割するパフォーマンスのメリットを得られます。

## 基本的な使い方

アイランドを作成するには、Bladeテンプレートの任意の部分を`@island`ディレクティブで囲みます。

```blade
<?php // resources/views/components/⚡dashboard.blade.php

use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Revenue;

new class extends Component {
    #[Computed]
    public function revenue()
    {
        // 高コストな計算またはクエリ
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

「Refresh」ボタンをクリックすると、revenue計算を含むアイランドのみが再レンダします。コンポーネントの残りの部分は変わりません。

高負荷の計算が算出プロパティ内にあるため—オンデマンドで評価されます—アイランドが再レンダするときにのみ呼び出し、ページの他の部分が更新されるときは呼び出しません。ただし、アイランドはデフォルトでページとともにロードするため、`revenue`プロパティを初回ページロード時に計算します。

## 遅延ロード

初期ページロードをブロックすべきでない高負荷の計算や遅いAPI呼び出しがある場合があります。`lazy`パラメータを使用して、アイランドの初回レンダをページのロード後まで遅延させることができます。

```blade
<?php // resources/views/components/⚡dashboard.blade.php

use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Revenue;

new class extends Component {
    #[Computed]
    public function revenue()
    {
        // 高コストな計算またはクエリ
        return Revenue::yearToDate();
    }
};
?>

<div>
    @island(lazy: true)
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

アイランドは最初にローディング状態を表示し、その後、別のリクエストでコンテンツをフェッチしてレンダします。

### 遅延ロードと遅延実行の違い

デフォルトでは、`lazy`はアイランドがビューポートに表示されるときにロードをトリガーするためにintersection observerを使用します。アイランドを可視性に関係なくページのロード直後にロードしたい場合は、代わりに`defer`を使用します。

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

### カスタムローディング状態

`@placeholder`ディレクティブを使用して、遅延アイランドのロード中に表示する内容をカスタマイズできます。

```blade
@island(lazy: true)
    @placeholder
        <!-- Loading indicator -->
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

## 名前付きアイランド

コンポーネント内の別の場所からアイランドをトリガーするには、アイランドに名前を付け、`wire:island`を使用して参照します。

```blade
<div>
    @island(name: 'revenue')
        <div>
            Revenue: {{ $this->revenue }}
        </div>
    @endisland

    <button type="button" wire:click="$refresh" wire:island="revenue">
        Refresh revenue
    </button>
</div>
```

`wire:island`ディレクティブは、`wire:click`、`wire:submit`などのアクションディレクティブと組み合わせて機能し、更新を特定のアイランドに限定します。

同じ名前のアイランドが複数ある場合、それらをリンクし、常にグループとしてレンダします。

```blade
@island(name: 'revenue')
    <div class="sidebar">
        Revenue: {{ $this->revenue }}
    </div>
@endisland

@island(name: 'revenue')
    <div class="header">
        Revenue: {{ $this->revenue }}
    </div>
@endisland

<button type="button" wire:click="$refresh" wire:island="revenue">
    Refresh revenue
</button>
```

いずれかをトリガーするたびに、両方のアイランドが一緒に更新します。

## 追加と前置モード

コンテンツを完全に置き換える代わりに、アイランドは新しいコンテンツを追加または先頭に挿入できます。これは、ペジネーション、無限スクロール、リアルタイムフィードに最適です。

```blade
<?php // resources/views/components/⚡activity-feed.blade.php

use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Activity;

new class extends Component {
    public $page = 1;

    public function loadMore()
    {
        $this->page++;
    }

    #[Computed]
    public function activities()
    {
        return Activity::latest()
            ->forPage($this->page, 10)
            ->get();
    }
};
?>

<div>
    @island(name: 'feed')
        @foreach ($this->activities as $activity)
            <x-activity-item wire:key="{{ $activity->id }}" :activity="$activity" />
        @endforeach
    @endisland

    <button type="button" wire:click="loadMore" wire:island.append="feed">
        Load more
    </button>
</div>
```

利用可能なモード。
- `wire:island.append` - 末尾に追加する
- `wire:island.prepend` - 先頭に追加する

## ネストしたアイランド

アイランドは互いにネストできます。外側のアイランドが再レンダすると、内側のアイランドをデフォルトでスキップします。

```blade
@island(name: 'revenue')
    <div>
        Total revenue: {{ $this->revenue }}

        @island(name: 'breakdown')
            <div>
                Monthly breakdown: {{ $this->monthlyBreakdown }}

                <button type="button" wire:click="$refresh">
                    Refresh breakdown
                </button>
            </div>
        @endisland

        <button type="button" wire:click="$refresh">
            Refresh revenue
        </button>
    </div>
@endisland
```

「Refresh revenue」をクリックすると外側のアイランドのみが更新し、「Refresh breakdown」をクリックすると内側のアイランドのみが更新します。

## 親と常にレンダする

デフォルトでは、コンポーネントが再レンダするときにアイランドをスキップします。`always`パラメータを使用して、親コンポーネントが更新されるたびにアイランドを強制的に更新できます。

```blade
<div>
    @island(always: true)
        <div>
            Revenue: {{ $this->revenue }}

            <button type="button" wire:click="$refresh">Refresh revenue</button>
        </div>
    @endisland

    <button type="button" wire:click="$refresh">Refresh</button>
</div>
```

`always: true`を使用すると、コンポーネントの任意の部分が更新されるたびにアイランドが再レンダします。これは、常にコンポーネントの状態と同期している必要がある重要なデータに役立ちます。

これはネストしたアイランドにも機能します — `always: true`の内側のアイランドは、親アイランドが更新されるたびに更新します。

## 初回レンダのスキップ

`skip`パラメータは、アイランドが最初にレンダするのを防ぎます。オンデマンドのコンテンツに最適です。

```blade
@island(skip: true)
    @placeholder
        <button type="button" wire:click="$refresh">
            Load revenue details
        </button>
    @endplaceholder

    <div>
        Revenue: {{ $this->revenue }}

        <button type="button" wire:click="$refresh">Refresh</button>
    </div>
@endisland
```

プレースホルダーコンテンツが最初に表示されます。トリガーすると、アイランドがレンダし、プレースホルダーを置き換えます。

## アイランドのポーリング

アイランド内で`wire:poll`を使用して、そのアイランドだけを一定間隔でリフレッシュできます。

```blade
@island(skip: true)
    <div wire:poll.3s>
        Revenue: {{ $this->revenue }}

        <button type="button" wire:click="$refresh">Refresh</button>
    </div>
@endisland
```

Livewireはポーリングをアイランドにスコープします — コンポーネント全体ではなく、アイランドのみが3秒ごとにリフレッシュします。

## JavaScriptからアイランドをトリガーする

`wire:island`ディレクティブは、`wire:click`のようなLivewireアクションディレクティブと組み合わせてのみ機能します。AlpineまたはJavaScriptからアイランドにアクションをスコープするには、`$wire.$island()`を使用します。

```blade
<button type="button" x-on:click="$wire.$island('feed').loadMore()">
    Load more
</button>
```

これは`wire:click="loadMore" wire:island="feed"`と同等ですが、Alpine式やJavaScriptロジックの柔軟性を提供します。

オプションのパラメータを介して、追加と前置モードをサポートします。

```blade
<button type="button" x-on:click="$wire.$island('feed', { mode: 'append' }).loadMore()">
    Load more
</button>
```

`$refresh()`、`$set()`、`$toggle()`を含む任意の`$wire`メソッドが`$island()`で機能します。

```blade
<button type="button" x-on:click="$wire.$island('revenue').$refresh()">
    Refresh revenue
</button>
```

## 注意点

アイランドは強力な分離を提供しますが、次の点に留意してください。

**データスコープ**: アイランドはコンポーネントのプロパティとメソッドにアクセスできますが、アイランドの外部で定義したテンプレート変数にはアクセスできません。親テンプレートの`@php`変数やループ変数はアイランド内では利用できません。

```blade
@php
    $localVariable = 'This won\'t be available in the island';
@endphp

@island
    {{-- ❌ This will error - $localVariable is not accessible --}}
    {{ $localVariable }}

    {{-- ✅ コンポーネントのプロパティは問題なく動作する--}}
    {{ $this->revenue }}
@endisland
```

**アイランドはループや条件内で使用できません**: アイランドはループ変数や条件コンテキストにアクセスできないため、`@foreach`、`@if`、その他の制御構造内で使用できません。

```blade
{{-- ❌ This won't work --}}
@foreach ($items as $item)
    @island
        {{ $item->name }}
    @endisland
@endforeach

{{-- ❌ This won't work either --}}
@if ($showRevenue)
    @island
        Revenue: {{ $this->revenue }}
    @endisland
@endif

{{-- ✅ 代わりに、ループ/条件をアイランド内に置く--}}
@island
    @if ($this->showRevenue)
        Revenue: {{ $this->revenue }}
    @endif

    @foreach ($this->items as $item)
        {{ $item->name }}
    @endforeach
@endisland
```

**状態の同期**: アイランドのリクエストは並列で実行しますが、アイランドとルートコンポーネントの両方が同じコンポーネント状態を変更できます。複数のリクエストが同時に実行中の場合、状態が分岐する可能性があります — 最後に返ってきたレスポンスが状態の競合に勝ちます。

**アイランドを使用すべき場合**: アイランドは次のようなケースで最も有益です。
- 初期ページロードをブロックすべきでない高負荷の計算
- 独自のインタラクションを持つ独立した領域
- UIの一部のみに影響するリアルタイム更新
- 大きなコンポーネントにおけるパフォーマンスのボトルネック

静的なコンテンツ、密結合したUI、またはすでに高速にレンダするシンプルなコンポーネントには、アイランドは必要ありません。

## 関連情報

- **[ネスト](/docs/4.x/nesting)** — 子コンポーネントを使用した代替アプローチ
- **[遅延ロード](/docs/4.x/lazy)** — 高負荷のコンテンツのロードを遅延させる
- **[算出プロパティ](/docs/4.x/computed-properties)** — メモ化でアイランドのパフォーマンスを最適化する
- **[@island](/docs/4.x/directive-island)** — 分離した更新領域を作成する
