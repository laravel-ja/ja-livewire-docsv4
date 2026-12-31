Livewireの`wire:intersect`ディレクティブを使用すると、要素がビューポートに入ったとき、または出たときにアクションを実行できます。これは、コンテンツの遅延ロード、分析のトリガー、スクロールベースのインタラクションの作成に便利です。

## 基本的な使い方

最もシンプルな形式は、要素が見えるようになったときにアクションを実行します。

```blade
<div wire:intersect="loadMore">
    <!-- Content loads when scrolled into view -->
</div>
```

要素がビューポートに入ると、コンポーネントの`loadMore`アクションを呼び出します。

## 入場と退出のイベント

入場時、退出時、またはその両方でアクションを実行するかを指定できます。

```blade
<!-- Runs when entering viewport (default) -->
<div wire:intersect="trackView">...</div>

<!-- Runs when entering viewport (explicit) -->
<div wire:intersect:enter="trackView">...</div>

<!-- Runs when leaving viewport -->
<div wire:intersect:leave="pauseVideo">...</div>
```

## 可視性修飾子

トリガーする前に要素がどれだけ見えている必要があるかを制御します。

```blade
<!-- Trigger when any part is visible (default) -->
<div wire:intersect="load">...</div>

<!-- Trigger when half is visible -->
<div wire:intersect.half="load">...</div>

<!-- Trigger when fully visible -->
<div wire:intersect.full="load">...</div>

<!-- カスタムしきい値（0-100）でトリガ-->
<div wire:intersect.threshold.25="load">...</div>
```

## マージン

ビューポートの周囲にマージンを追加して、要素の入場の前後でアクションをトリガーします。

```blade
<!-- Trigger 200px before entering viewport -->
<div wire:intersect.margin.200px="loadMore">...</div>

<!-- Use percentage-based margin -->
<div wire:intersect.margin.10%="loadMore">...</div>

<!-- 各辺ごとに異なるマージン（上、右、下、左）-->
<div wire:intersect.margin.10%.25px.25px.25px="loadMore">...</div>
```

## 一度だけ実行する

アクションを最初の交差でのみ実行するには、`.once`修飾子を使用します。

```blade
<div wire:intersect.once="trackImpression">
    <!-- 複数回スクロールしてもアクションは一度だけ発火-->
</div>
```

これは、ユーザーが何かを初めて見た時のみを記録したい分析やトラッキングに特に便利です。

## 継続的な表示を要求する

アクションを実行する前に要素が見え続ける必要がある場合は`.dwell`を使用します。デフォルトの滞在時間は250ミリ秒です。

```blade
<div wire:intersect.dwell="trackView">...</div>
```

別の間隔を選択するには、期間修飾子を追加します。

```blade
<!-- Run after 500 milliseconds of continuous visibility -->
<div wire:intersect.dwell.500ms="trackView">...</div>
```

要素が可視性のしきい値を満たさなくなった場合、またはページがバックグラウンドに移動した場合、滞在タイマーをリセットします。表示されているページで要素が条件を満たすようになると、タイマーを再び開始します。

`wire:intersect:leave`の場合、滞在間隔は代わりに可視性が設定済みのしきい値を下回った後に始まります。

```blade
<div wire:intersect:leave.half.dwell.500ms="pauseVideo">...</div>
```

`.dwell`を可視性しきい値および`.once`と組み合わせて、有効なインプレッションを記録します。

```blade
<div wire:intersect.once.half.dwell.1000ms="trackImpression">...</div>
```

## 修飾子の組み合わせ

複数の修飾子を組み合わせて、精密な動作を作成できます。

```blade
<!-- 半分表示されたときに読み込み、一度のみ、100px のマージン付き-->
<div wire:intersect.once.half.margin.100px="loadSection">
    <!-- … -->
</div>
```

## 一般的なユースケース

### 無限スクロール

```blade
<?php

use Livewire\Component;

new class extends Component {
    public $page = 1;
    public $posts = [];

    public function mount()
    {
        $this->loadPosts();
    }

    public function loadPosts()
    {
        $newPosts = Post::latest()
            ->skip(($this->page - 1) * 10)
            ->take(10)
            ->get();

        $this->posts = array_merge($this->posts, $newPosts->toArray());
        $this->page++;
    }
};
?>

<div>
    @foreach ($posts as $post)
        <div>{{ $post['title'] }}</div>
    @endforeach

    <div wire:intersect="loadPosts">
        Loading more posts...
    </div>
</div>
```

### 画像の遅延ロード

```blade
<?php

use Livewire\Component;

new class extends Component {
    public $imageLoaded = false;

    public function loadImage()
    {
        $this->imageLoaded = true;
    }
};
?>

<div>
    @if ($imageLoaded)
        <img src="/path/to/image.jpg" alt="Product">
    @else
        <div wire:intersect.once="loadImage" class="bg-gray-200 h-64">
            <!-- Placeholder -->
        </div>
    @endif
</div>
```

### 可視性のトラッキング

```blade
<div wire:intersect:enter.once="trackView" wire:intersect:leave="trackLeave">
    <!-- Track when users view and leave this content -->
</div>
```

## Alpineのx-intersectとの比較

Alpine.jsに精通している方なら、`wire:intersect`は`x-intersect`と同様に動作しますが、Alpineの式ではなくLivewireアクションをトリガーします。修飾子と動作は、Alpineユーザーが親しみやすいと感じるように設計されています。

## リファレンス

```blade
wire:intersect="action"
wire:intersect:enter="action"
wire:intersect:leave="action"
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.once` | 最初の交差でのみアクションを実行する |
| `.dwell.[duration]` | 実行前に継続的な表示を要求する（デフォルトは`250ms`） |
| `.half` | 要素の半分が見えたときにトリガーする |
| `.full` | 要素全体が見えたときにトリガーする |
| `.threshold.[0-100]` | カスタムの可視性しきい値パーセンテージでトリガーする |
| `.margin.[value]` | ビューポートの周囲にマージンを追加する（例：`.margin.200px`、`.margin.10%`） |
| `.parent` | ブラウザのビューポートではなく、要素の親内での可視性を監視する |
| `.renderless` | コンポーネントをレンダせずにアクションを実行する |
| `.async` | 並行リクエストでアクションを実行する |
| `.preserve-scroll` | アクションを通じてページのスクロール位置を保持する |
