Livewireは、ページ上の異なるコンポーネント間で通信するために使用できる堅牢なイベントシステムを提供しています。内部的にはブラウザイベントを使用しているため、Livewireのイベントシステムを使用して、AlpineコンポーネントやプレーンなバニラJavaScriptとも通信可能です。

イベントをトリガーするには、コンポーネント内の任意の場所で`dispatch()`メソッドを使用し、ページ上の他のコンポーネントからそのイベントをリッスンします。

## イベントの発行

Livewireコンポーネントからイベントを発行するには、`dispatch()`メソッドを呼び出し、イベント名とイベントとともに送信する追加データを渡します。

以下は、`post.create`コンポーネントから`post-created`イベントを発行する例です。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Component;

new class extends Component {
    public function save()
    {
		// …

		$this->dispatch('post-created'); // [tl! highlight]
    }
};
```

この例では、`dispatch()`メソッドを呼び出すと、`post-created`イベントを発行し、このイベントをリッスンしているページ上の他のすべてのコンポーネントに通知します。

イベントと一緒に追加のデータを渡すには、データを`dispatch()`メソッドの第2引数として渡します。

```php
$this->dispatch('post-created', title: $post->title);
```

## イベントのリッスン

Livewireコンポーネントでイベントをリッスンするには、指定したイベントを発行したときに呼び出すメソッドの上に`#[On]`属性を追加します。

> [!warning] 属性クラスを必ずインポートしてください。
> すべての属性クラスを必ずインポートしてください。たとえば、以下の`#[On()]`属性には`use Livewire\Attributes\On;`のインポートが必要です。

```php
<?php // resources/views/components/⚡dashboard.blade.php

use Livewire\Component;
use Livewire\Attributes\On; // [tl! highlight]

new class extends Component {
	#[On('post-created')] // [tl! highlight]
    public function updatePostList($title)
    {
		// …
    }
};
```

これで、`post.create`から`post-created`イベントを発行すると、ネットワークリクエストをトリガーし、`updatePostList()`アクションを呼び出します。

ご覧のとおり、イベントとともに送信した追加データを、最初の引数としてアクションへ渡します。

### 動的なイベント名のリッスン

場合によっては、コンポーネントからのデータを使用して、実行時にイベントリスナ名を動的に生成したい場合があります。

たとえば、イベントリスナの範囲を特定のEloquentモデルに限定したい場合は、次のように発行時にモデルのIDをイベント名へ追加できます。

```php
<?php // resources/views/components/post/⚡edit.blade.php

use Livewire\Component;

new class extends Component {
    public function update()
    {
        // …

        $this->dispatch("post-updated.{$post->id}"); // [tl! highlight]
    }
};
```

次に、その特定のモデルをリッスンします。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Attributes\On; // [tl! highlight]
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

	#[On('post-updated.{post.id}')] // [tl! highlight]
    public function refreshPost()
    {
		// …
    }
};
```

上記の`$post`モデルのIDが`3`の場合、`post-updated.3`という名前のイベントだけが`refreshPost()`メソッドをトリガーします。

### 特定の子コンポーネントからのイベントのリッスン

Livewireでは、以下のようにBladeテンプレート内の個々の子コンポーネントでイベントを直接リッスンできます。

```blade
<div>
    <livewire:edit-post @saved="$refresh">

    <!-- … -->
</div>
```

上記のシナリオで、`edit-post`子コンポーネントが`saved`イベントを発行すると、親の`$refresh`を呼び出し、親をリフレッシュします。

`$refresh`を渡す代わりに、`wire:click`などへ渡すのと同じように、任意のメソッドを渡すことができます。モーダルダイアログを閉じる`close()`メソッドを呼び出す例を以下に示します。

```blade
<livewire:edit-post @saved="close">
```

たとえば、`$this->dispatch('saved', postId: 1)`のように、子がリクエストとともにパラメータを発行した場合、以下の構文を使用して、そうした値を親メソッドへ転送できます。

```blade
<livewire:edit-post @saved="close($event.detail.postId)">
```

## JavaScriptを使用したイベントの操作

Livewireのイベントシステムは、アプリケーション内のJavaScriptから操作すると、はるかに強力になります。これにより、アプリ内の他のJavaScriptが、ページ上のLivewireコンポーネントと通信できるようになります。

### コンポーネントスクリプト内でのイベントのリッスン

コンポーネントのテンプレート内から、次のように`<script>`タグを使用して`post-created`イベントを簡単にリッスンできます。

```html
<script>
    this.$on('post-created', () => {
        //
    });
</script>
```

上記のコードスニペットは、登録したコンポーネント内で`post-created`イベントをリッスンします。コンポーネントがページに存在しなくなった場合、イベントリスナはトリガーされなくなります。

[Livewireコンポーネント内でのJavaScriptの使用について詳しく読む →](/docs/4.x/javascript#using-javascript-in-livewire-components)

### コンポーネントスクリプトからのイベントの発行

さらに、次のようにコンポーネントの`<script>`タグ内からイベントを発行することもできます。

```html
<script>
    this.$dispatch('post-created');
</script>
```

上記のスクリプトを実行すると、そのスクリプトを定義したコンポーネントに`post-created`イベントを発行します。

スクリプトが存在するコンポーネントにのみイベントを発行し、ページ上の他のコンポーネントには発行しないようにするには (イベントが「バブリング」するのを防ぐため)、`dispatchSelf()`を使用します。

```js
this.$dispatchSelf('post-created');
```

イベントに追加のパラメータを渡すには、`dispatch()`の第2引数としてオブジェクトを渡します。

```html
<script>
    this.$dispatch('post-created', { refreshPosts: true });
</script>
```

これで、Livewireクラスと他のJavaScriptイベントリスナの両方から、これらのイベントパラメータへアクセスできるようになりました。

Livewireクラス内で`refreshPosts`パラメータを受信する例を以下に示します。

```php
use Livewire\Attributes\On;

// …

#[On('post-created')]
public function handleNewPost($refreshPosts = false)
{
    //
}
```

`$wire.$on()`で登録したコンポーネントリスナは、イベントデータをコールバック引数として直接受け取ります。

```html
<script>
    this.$on('post-created', (data) => {
        let refreshPosts = data.refreshPosts

        // …
    });
</script>
```

これは`Livewire.on()`コールバックにも当てはまります。[Alpineでリッスンする](#listening-for-livewire-events-in-alpine)場合、ブラウザイベントから同じデータにアクセスするには`$event.detail`を使用します。

[Livewireコンポーネント内でのJavaScriptの使用について詳しく読む →](/docs/4.x/javascript#using-javascript-in-livewire-components)

### グローバルJavaScriptからのLivewireイベントのリッスン

もしくは、`Livewire.on`を使用して、アプリケーション内の任意のスクリプトからLivewireイベントをグローバルにリッスンできます。

```html
<script>
    document.addEventListener('livewire:init', () => {
       Livewire.on('post-created', (event) => {
           //
       });
    });
</script>
```

上記のコードスニペットは、ページ上の任意のコンポーネントが発行した`post-created`イベントをリッスンします。

何らかの理由でこのイベントリスナを削除したい場合は、返ってきた`cleanup`関数を使用して削除できます。

```html
<script>
    document.addEventListener('livewire:init', () => {
        let cleanup = Livewire.on('post-created', (event) => {
            //
        });

        // "cleanup()"を呼び出すと、上記のイベントリスナの登録を解除します
        cleanup();
    });
</script>
```

## Alpine でのイベント

Livewire イベントは内部的にはプレーンなブラウザイベントであるため、Alpine を使用してそれらをリッスンしたり、発行したりすることもできます。

### Alpine での Livewire イベントのリッスン

たとえば、Alpineを使用して`post-created`イベントを簡単にリッスンします。

```blade
<div x-on:post-created="..."></div>
```

上記のコードスニペットは、`x-on`ディレクティブを割り当てているHTML要素の子である、Livewireコンポーネントからの`post-created`イベントをリッスンします。

ページ上の任意のLivewireコンポーネントからのイベントをリッスンするには、リスナに`.window`を追加できます。

```blade
<div x-on:post-created.window="..."></div>
```

イベントとともに送信した追加データにアクセスするには、`$event.detail`を使用します。

```blade
<div x-on:post-created="notify('New post: ' + $event.detail.title)"></div>
```

Alpineのドキュメントは、[イベントのリッスン](https://alpinejs.dev/directives/on)に関する詳細情報を提供しています。

### AlpineからのLivewireイベントの発行

Alpineが発行したイベントは、Livewireコンポーネントで傍受できます。

たとえば、Alpineから`post-created`イベントを簡単に発行します。

```blade
<button x-on:click="$dispatch('post-created')">...</button>
```

Livewireの`dispatch()`メソッドと同様に、データをメソッドの第2引数として渡せば、イベントと一緒に追加のデータを渡せます。

```blade
<button x-on:click="$dispatch('post-created', { title: 'Post Title' })">...</button>
```

Alpineを使用したイベントの発行の詳細については、[Alpineドキュメント](https://alpinejs.dev/magics/dispatch)を参照してください。

> [!tip] イベントが必要ない場合があります。
> イベントを使用して子から親の動作を呼び出す場合は、代わりにBladeテンプレートで`$parent`を使用してアクションを子から直接呼び出すことができます。例。
>
> ```blade
> <button wire:click="$parent.showCreatePostForm()">Create Post</button>
> ```
>
> [$parentについて詳しく知る](/docs/4.x/nesting#directly-accessing-the-parent-from-the-child)。

## 別のコンポーネントへの直接発行

イベントを使用して、ページ上の2つのコンポーネント間で直接通信する場合は、`dispatch()->to()`修飾子を使用できます。

以下は、`post.create`コンポーネントが、その特定のイベントをリッスンしている他のコンポーネントをスキップして、`post-created`イベントを`dashboard`コンポーネントに直接発行する例です。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Component;

new class extends Component {
    public function save()
    {
		// …

		$this->dispatch('post-created')->to(component: Dashboard::class);
    }
};
```

## コンポーネント自身へのイベントの発行

`dispatch()->self()`修飾子を使用すると、イベントをトリガー元のコンポーネントのみが傍受するように制限できます。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Component;

new class extends Component {
    public function save()
    {
		// …

		$this->dispatch('post-created')->to(self: true);
    }
};
```

## Bladeテンプレートからのイベント発行

`$dispatch` JavaScript関数を使用して、Bladeテンプレートから直接イベントを発行できます。これは、ボタンクリックなどのユーザーインタラクションからイベントを発行したい場合に便利です。

```blade
<button wire:click="$dispatch('show-post-modal', { id: {{ $post->id }} })">
    EditPost
</button>
```

この例では、ボタンをクリックすると、`show-post-modal`イベントを指定したデータとともに発行します。

別のコンポーネントへ直接イベントを発行したい場合は、`$dispatchTo()` JavaScript関数を使用できます。

```blade
<button wire:click="$dispatchTo('posts', 'show-post-modal', { id: {{ $post->id }} })">
    EditPost
</button>
```

この例では、ボタンをクリックすると、`show-post-modal`イベントを`Posts`コンポーネントへ直接発行します。

## 発行したイベントのテスト

コンポーネントが発行したイベントをテストするには、Livewireテストで`assertDispatched()`メソッドを使用します。このメソッドは、コンポーネントのライフサイクル中に特定のイベントを発行したことを確認します。

```php
<?php

use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;

uses(RefreshDatabase::class);

it('dispatches the post-created event', function () {
    Livewire::test('post.create')
        ->call('save')
        ->assertDispatched('post-created');
});
```

この例では、テストは、`post.create`コンポーネントで`save()`メソッドを呼び出したときに、`post-created`イベントが指定したデータで発行されることを保証します。

### イベントリスナのテスト

イベントリスナをテストするには、テスト環境からイベントを発行し、イベントへの応答として期待するアクションを実行することをアサートします。

```php
<?php

use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;

uses(RefreshDatabase::class);

it('updates the post count when a post is created', function () {
    Livewire::test('dashboard')
        ->assertSee('Posts created: 0')
        ->dispatch('post-created')
        ->assertSee('Posts created: 1');
});
```

この例では、テストは`post-created`イベントを発行し、次に`dashboard`コンポーネントがイベントを適切に処理して更新後のカウントを表示することをチェックします。

## Laravel Echoを使用したリアルタイムイベント

Livewireは[Laravel Echo](https://laravel.com/docs/broadcasting#client-side-installation)と連携して、WebSocketを使用してWebページにリアルタイム機能を提供します。

> [!warning] Laravel Echoのインストールは必須です。
> この機能は、Laravel Echoがインストール済みであり、`window.Echo`オブジェクトがアプリケーションでグローバルに利用可能であることを前提としています。echoのインストールに関する詳細については、[Laravel Echoドキュメント](https://laravel.com/docs/broadcasting#client-side-installation)を確認してください。

### Echoイベントのリッスン

Laravelアプリケーションに`OrderShipped`という名前のイベントがあるとします。

```php
<?php

namespace App\Events;

use App\Models\Order;
use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class OrderShipped implements ShouldBroadcast
{
    use Dispatchable, InteractsWithSockets, SerializesModels;

    public Order $order;

    public function broadcastOn()
    {
        return new Channel('orders');
    }
}
```

アプリケーションの別の部分からこのイベントを以下のように発行できます。

```php
use App\Events\OrderShipped;

OrderShipped::dispatch();
```

Laravel Echoのみを使用してJavaScriptでこのイベントをリッスンする場合、次のようになります。

```js
Echo.channel('orders')
    .listen('OrderShipped', e => {
        console.log(e.order)
    })
```

Laravel Echoがインストールおよび構成されていると仮定すると、Livewireコンポーネント内からこのイベントをリッスンできます。

以下は、新しい注文の視覚的な表示をユーザーに示すために`OrderShipped`イベントをリッスンする`order-tracker`コンポーネントの例です。

```php
<?php // resources/views/components/⚡order-tracker.blade.php

use Livewire\Attributes\On; // [tl! highlight]
use Livewire\Component;

new class extends Component {
    public $showNewOrderNotification = false;

    #[On('echo:orders,OrderShipped')]
    public function notifyNewOrder()
    {
        $this->showNewOrderNotification = true;
    }

    // …
};
```

（Order IDなど）変数を含むEchoチャネルがある場合は、`#[On]`属性の代わりに`getListeners()`メソッドを介してリスナを定義できます。

```php
<?php // resources/views/components/⚡order-tracker.blade.php

use Livewire\Attributes\On; // [tl! highlight]
use Livewire\Component;
use App\Models\Order;

new class extends Component {
    public Order $order;

    public $showOrderShippedNotification = false;

    public function getListeners()
    {
        return [
            "echo:orders.{$this->order->id},OrderShipped" => 'notifyShipped',
        ];
    }

    public function notifyShipped()
    {
        $this->showOrderShippedNotification = true;
    }

    // …
};
```

または、必要に応じて、動的なイベント名構文を使用できます。

```php
#[On('echo:orders.{order.id},OrderShipped')]
public function notifyNewOrder()
{
    $this->showNewOrderNotification = true;
}
```

イベントペイロードにアクセスする必要がある場合は、受け取った`$event`パラメータを介してアクセスできます。

```php
#[On('echo:orders.{order.id},OrderShipped')]
public function notifyNewOrder($event)
{
    $order = Order::find($event['orderId']);

    //
}
```

### `broadcastAs()`でブロードキャストイベント名をカスタマイズする

デフォルトでは、Laravelはイベントクラス名を使用してイベントをブロードキャストします。ただし、イベントクラスで`broadcastAs()`メソッドを実装することで、ブロードキャストイベント名をカスタマイズできます。

たとえば、`ScoreSubmitted`イベントがあり、それを`score.submitted`としてブロードキャストしたい場合。

```php
<?php

namespace App\Events;

use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class ScoreSubmitted implements ShouldBroadcast
{
    use Dispatchable, InteractsWithSockets, SerializesModels;

    public function broadcastOn()
    {
        return new Channel('scores');
    }

    public function broadcastAs(): string
    {
        return 'score.submitted';
    }
}
```

Livewireコンポーネントでこのイベントをリッスンする場合は、クラス名ではなく`broadcastAs()`が返すカスタムブロードキャスト名を使用する必要があります。**重要:** カスタムブロードキャスト名を使用する場合は、名前空間付きイベントクラス名と区別するために、先頭にドット（`.`）を付ける必要があります。これは[Laravel Echoの規約](https://laravel.com/docs/broadcasting#broadcast-name)です。

```php
<?php

namespace App\Livewire;

use Livewire\Attributes\On;
use Livewire\Component;

class ScoreBoard extends Component
{
    public $scores = [];

    #[On('echo:scores,.score.submitted')]
    public function handleScoreSubmitted($event)
    {
        $this->scores[] = $event['score'];
    }
}
```

上記の例では、Livewireコンポーネントは`ScoreSubmitted`（クラス名）ではなく`.score.submitted`（ドットを先頭に付けたカスタムブロードキャスト名）をリッスンします。ドットプレフィックスは、Laravel Echoにイベント名へアプリケーションの名前空間（`App\Events`）を前置しないよう指示します。

カスタムブロードキャスト名は動的チャネル名でも使用できます。

```php
#[On('echo:scores.{game.id},.score.submitted')]
public function handleScoreSubmitted($event)
{
    $this->scores[] = $event['score'];
}
```

### プライベートチャネルとプレゼンスチャネル

プライベートチャネルとプレゼンスチャネルにブロードキャストしたイベントをリッスンすることもできます。

> [!info]
> 続行する前に、ブロードキャストチャネルの<a href="https://laravel.com/docs/master/broadcasting#defining-authorization-callbacks">認証コールバック</a>を定義していることを確認してください。

```php
<?php // resources/views/components/⚡order-tracker.blade.php

use Livewire\Component;

new class extends Component {
    public $showNewOrderNotification = false;

    public function getListeners()
    {
        return [
            // Publicチャンネル
            "echo:orders,OrderShipped" => 'notifyNewOrder',

            // Privateチャンネル
            "echo-private:orders,OrderShipped" => 'notifyNewOrder',

            // Presenceチャンネル
            "echo-presence:orders,OrderShipped" => 'notifyNewOrder',
            "echo-presence:orders,here" => 'notifyNewOrder',
            "echo-presence:orders,joining" => 'notifyNewOrder',
            "echo-presence:orders,leaving" => 'notifyNewOrder',
        ];
    }

    public function notifyNewOrder()
    {
        $this->showNewOrderNotification = true;
    }
};
```

## 関連情報

- **[ネスト](/docs/4.x/nesting)** — 親コンポーネントと子コンポーネント間で通信する
- **[アクション](/docs/4.x/actions)** — コンポーネントのアクションからイベントをトリガーする
- **[Alpine](/docs/4.x/alpine)** — Alpineでイベントを発行してリッスンする
- **[On属性](/docs/4.x/attribute-on)** — #[On]属性を使用してイベントをリッスンする
