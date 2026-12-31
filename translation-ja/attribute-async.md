`#[Async]` 属性を使用すると、アクションをキューに入れずに並列で実行できるため、他のリクエストが処理中であっても、アクションは即座に実行します。

## 基本的な使い方

並列で実行したいアクションメソッドに `#[Async]` 属性を適用します。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Attributes\Async;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    #[Async] // [tl! highlight]
    public function logActivity()
    {
        Activity::log('post-viewed', $this->post);
    }
};
```

```blade
<div wire:intersect="logActivity">
    <!-- 要素がビューポートに入ったときにアクティビティを非同期でログに記録する-->
</div>
```

`logActivity()` を呼び出すと、他のリクエストをブロックしたり、他のリクエストにブロックされたりすることなく、即座に実行します。

## 使用する場合

結果がページの表示に影響しない、投げっぱなし(fire-and-forget)の操作には `#[Async]` を使用します。

* **アナリティクスとロギング** - ユーザーの行動、ページビュー、インタラクションを追跡します
* **バックグラウンド操作** - ジョブの起動、通知の送信、外部サービスの更新を行います
* **JavaScriptのみの結果** - `await $wire.getData()` でデータを取得し、その結果をJavaScriptだけで使用します

外部リンクのクリックを追跡する例を次に示します。

```php
<?php // resources/views/components/⚡external-link.blade.php

use Livewire\Attributes\Async;
use Livewire\Component;

new class extends Component {
    public $url;

    #[Async] // [tl! highlight]
    public function trackClick()
    {
        Analytics::track('external-link-clicked', [
            'url' => $this->url,
            'user_id' => auth()->id(),
        ]);
    }
};
```

```blade
<a href="{{ $url }}" target="_blank" wire:click="trackClick">
    Visit External Site
</a>
```

追跡は非同期なので、ユーザーのクリックがネットワークリクエストによって遅延することはありません。

## 使用しない場合

> [!warning] 非同期アクションと状態変更は混在させないでください
> **コンポーネントの状態を変更し、その状態がUIに反映される場合は、非同期アクションを絶対に使用しないでください。** 非同期アクションは並列で実行するため、複数の同時リクエスト間でコンポーネントの状態が食い違い、予測できない競合状態が発生する可能性があります。

次の危険な例を見てください。

```php
// Warning: This snippet demonstrates what NOT to do...

<?php // resources/views/components/⚡counter.blade.php

use Livewire\Attributes\Async;
use Livewire\Component;

new class extends Component {
    public $count = 0;

    #[Async] // これはしないでください [tl! highlight]
    public function increment()
    {
        $this->count++; // State mutation in an async action [tl! highlight]
    }
};
```

ユーザーがインクリメントボタンを素早くクリックすると、複数の非同期リクエストが同時に発生します。各リクエストは同じ初期の `$count` 値から開始するため、更新が失われます。5回クリックしても、カウンターが1しか増えないように見えることがあります。

**経験則:** 非同期は、純粋な副作用のみを実行するアクションにのみ使用してください。つまり、コンポーネントのビューに影響するプロパティを一切変更しない操作です。

## 代替アプローチ

### .async 修飾子を使用する

属性を使用する代わりに、`.async` 修飾子を使って特定のアクション呼び出しを非同期にできます。

```blade
<button wire:click.async="logActivity">Track Event</button>
```

このアプローチは、ある場所ではアクションを非同期にしたいが、別の場所では同期的にしたい場合に便利です。

## 詳細情報

非同期アクション、競合状態、高度な使用例の詳細については、[アクションのドキュメント](/docs/4.x/actions#parallel-execution-with-async)を参照してください。
