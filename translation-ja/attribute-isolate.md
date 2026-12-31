`#[Isolate]` 属性を使用すると、コンポーネントのリクエストを他のコンポーネントの更新とバンドルせずに、並列で実行できるようにします。

## バンドルが重要である理由

Livewireのすべてのコンポーネント更新は、ネットワークリクエストを発生させます。デフォルトでは、複数のコンポーネントが同時に更新をトリガーすると、Livewireはそれらを単一のリクエストにバンドルします。

これにより、サーバへのネットワーク接続が減り、サーバの負荷を大幅に軽減できます。パフォーマンスの向上に加えて、複数のコンポーネント間の連携を必要とする機能（[リアクティブプロパティ](/docs/4.x/nesting#reactive-props)、[Modelableプロパティ](/docs/4.x/nesting#binding-to-child-data-using-wiremodel)など）も内部的に利用可能になります。

しかし、パフォーマンス上の理由から、このバンドルを無効にしたい場合があります。そこで `#[Isolate]` の出番です。

## 基本的な使い方

分離したリクエストを送信するコンポーネントに `#[Isolate]` 属性を適用します。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Attributes\Isolate;
use Livewire\Component;
use App\Models\Post;

new #[Isolate] class extends Component { // [tl! highlight]
    public Post $post;

    public function refreshStats()
    {
        // 高コストな処理
        $this->post->recalculateStatistics();
    }
};
```

`#[Isolate]` を使用すると、このコンポーネントのリクエストを他のコンポーネントの更新とバンドルせず、並列で実行できるようになります。

> [!tip] バンドルが役立つ場合と害になる場合
> バンドルはほとんどのシナリオで便利ですが、コンポーネントがコストのかかる操作を実行する場合、バンドルによってリクエスト全体が遅くなる可能性があります。そのコンポーネントを分離すると、他の更新と並列で実行できるようになります。

## 使用する場合

`#[Isolate]` は、次のような場合に使用します。

* コンポーネントがコストのかかる操作（複雑なクエリ、API呼び出し、重い計算）を実行する場合
* 複数のコンポーネントが `wire:poll` を使用しており、ポーリング間隔を独立させたい場合
* コンポーネントがイベントをリッスンしており、遅いコンポーネント1つが他のコンポーネントをブロックしたくない場合
* コンポーネントがページ上の他のコンポーネントと連携する必要がない場合

## 例: ポーリングコンポーネント

複数のポーリングコンポーネントを使った実用的な例を次に示します。

```php
<?php // resources/views/components/⚡system-status.blade.php

use Livewire\Attributes\Isolate;
use Livewire\Component;

new #[Isolate] class extends Component { // [tl! highlight]
    public function checkStatus()
    {
        // 高コストな外部API呼び出し
        return ExternalService::getStatus();
    }
};
```

```blade
<div wire:poll.5s>
    Status: {{ $this->checkStatus() }}
</div>
```

`#[Isolate]` がない場合、このコンポーネントの遅いAPI呼び出しがページ上の他のコンポーネントを遅延させます。これがある場合、コンポーネントは他のコンポーネントをブロックせずに独立してポーリングします。

## Livewireは遅延コンポーネントをデフォルトで分離します

`#[Lazy]` 属性を使用すると、Livewireはコンポーネントを自動的に分離し、並列でロードします。必要に応じてこの動作を無効にできます。

```php
<?php // resources/views/components/⚡revenue.blade.php

use Livewire\Attributes\Lazy;
use Livewire\Component;

new #[Lazy(isolate: false)] class extends Component { // [tl! highlight]
    // …
};
```

これで、複数の `revenue` コンポーネントが、遅延ロードリクエストを単一のネットワークリクエストにバンドルするようになります。

## トレードオフ

**利点:**
* 遅いコンポーネントが他の更新をブロックするのを防ぎます
* コストのかかる操作の真の並列実行を可能にします
* 独立したポーリングとイベント処理

**欠点:**
* サーバへのネットワークリクエストが増えます
* 同じリクエスト内で他のコンポーネントと連携できません
* 複数の接続によるサーバのオーバーヘッドがわずかに増えます
