ポーリングは、Webアプリケーションでアップデートのためにサーバを「ポーリングする」（一定間隔でリクエストを送信する）手法です。[WebSocket](/docs/4.x/events#real-time-events-using-laravel-echo)のようなより高度な技術を必要とせず、ページを最新の状態に保つためのシンプルな方法です。

## 基本的な使い方

Livewire内でポーリングを使用するには、`wire:poll`を要素に追加するだけです。

以下は、ユーザーの登録者数を表示する`SubscriberCount`コンポーネントの例です。

```php
<?php

namespace App\Livewire;

use Illuminate\Support\Facades\Auth;
use Livewire\Component;

class SubscriberCount extends Component
{
    public function render()
    {
        return view('livewire.subscriber-count', [
            'count' => Auth::user()->subscribers->count(),
        ]);
    }
}
```

```blade
<div wire:poll> <!-- [tl! highlight] -->
    Subscribers: {{ $count }}
</div>
```

通常、このコンポーネントはユーザーの登録者数を表示し、ページをリフレッシュするまで更新されません。しかし、コンポーネントのテンプレートに`wire:poll`があるため、このコンポーネントは`2.5`秒ごとに自動的にリフレッシュし、登録者数を最新の状態に保ちます。

`wire:poll`に値を渡すことで、ポーリング間隔ごとに実行するアクションを指定することもできます。

```blade
<div wire:poll="refreshSubscribers">
    Subscribers: {{ $count }}
</div>
```

これで、コンポーネントの`refreshSubscribers()`メソッドを`2.5`秒ごとに呼び出します。

## タイミング制御

ポーリングの主な欠点は、リソースを大量に消費する可能性があることです。ポーリングを使用するページに1000人の訪問者がいる場合、`2.5`秒ごとに1000件のネットワークリクエストが発生します。

このシナリオでリクエストを減らすための最良の方法は、ポーリング間隔を長くすることです。

`wire:poll`に指定した時間を追加することで、コンポーネントのポーリング頻度を手作業で制御できます。

```blade
<div wire:poll.1m> <!-- In minutes... -->

<div wire:poll.15s> <!-- 秒単位... -->

<div wire:poll.15000ms> <!-- ミリ秒単位... -->
```

## バックグラウンドスロットリング

サーバリクエストをさらに削減するために、Livewireはページがバックグラウンドにある場合、自動的にポーリングをスロットリングします。たとえば、ユーザーが別のブラウザタブでページを開いたままにすると、Livewireはユーザーがそのタブに戻るまで、ポーリングリクエストの数を95％削減します。

この動作をオプトアウトして、タブがバックグラウンドにある場合でも継続的にポーリングする場合は、`.keep-alive`修飾子を`wire:poll`に追加します。

```blade
<div wire:poll.keep-alive>
```

## ビューポートスロットリング

必要な場合にのみポーリングを行うためのもう1つの対策は、`.visible`修飾子を`wire:poll`に追加することです。`.visible`修飾子は、コンポーネントがページに表示されている場合にのみポーリングするようにLivewireに指示します。

```blade
<div wire:poll.visible>
```

`wire:visible`を使用するコンポーネントが長いページの下部にある場合、ユーザーがそれをビューポートにスクロールするまでポーリングを開始しません。ユーザーがスクロールして離れると、再度ポーリングを停止します。

## リファレンス

```blade
wire:poll
wire:poll="action"
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.[number]m` | ポーリング間隔（分単位、例：`.1m`） |
| `.[number]s` | ポーリング間隔（秒単位、例：`.15s`） |
| `.[number]ms` | ポーリング間隔（ミリ秒単位、例：`.15000ms`） |
| `.keep-alive` | タブがバックグラウンドにある場合でもポーリングを続ける |
| `.visible` | 要素がビューポートに表示されている場合にのみポーリングする |
