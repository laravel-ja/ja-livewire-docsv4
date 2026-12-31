
Livewireは、ユーザーがページ上の特定の要素をクリックしたときに、コンポーネントのメソッド（アクションとも呼ばれます）を呼び出すためのシンプルな `wire:click` ディレクティブを提供します。

たとえば、以下の `ShowInvoice` コンポーネントがあるとします。

```php
<?php

namespace App\Livewire;

use Livewire\Component;
use App\Models\Invoice;

class ShowInvoice extends Component
{
    public Invoice $invoice;

    public function download()
    {
        return response()->download(
            $this->invoice->file_path, 'invoice.pdf'
        );
    }
}
```

ユーザーが「Download Invoice」ボタンをクリックしたときに上記のクラスの `download()` メソッドを呼び出すには、`wire:click="download"` を追加します。

```html
<button type="button" wire:click="download"> <!-- [tl! highlight] -->
    Download Invoice
</button>
```

## パラメータを渡す

`wire:click` ディレクティブでアクションに直接パラメータを渡すことができます。

```blade
<button wire:click="delete({{ $post->id }})">Delete</button>
```

ボタンをクリックすると、投稿のIDを引数として `delete()` メソッドを呼び出します。

> [!warning] アクションパラメータを信用しない
> アクションパラメータはHTTPリクエストの入力と同様に扱うべきであり、信用してはいけません。データを更新する前に必ず所有権を認可してください。

## リンクで使用する場合

`wire:click` を `<a>` タグで使用する場合、リンクのデフォルト動作を防ぐために `.prevent` を追加する必要があります。そうしないと、ブラウザは指定した `href` に移動します。

```blade
<a href="#" wire:click.prevent="show">View Details</a>
```

## 再レンダを防ぐ

アクションの完了後にコンポーネントを再レンダしないようにするには、`.renderless` を使用します。これは副作用のみを実行するアクション（ログやアナリティクスなど）に便利です。

```blade
<button wire:click.renderless="trackClick">Track Event</button>
```

## スクロール位置を保持する

デフォルトでは、コンテンツを更新するとスクロール位置が変わる場合があります。現在のスクロール位置を維持するには、`.preserve-scroll` を使用します。

```blade
<button wire:click.preserve-scroll="loadMore">Load More</button>
```

## 並列実行

デフォルトでは、Livewireは同じコンポーネント内のアクションをキューに入れます。アクションを並列で実行できるようにするには、`.async` を使用します。

```blade
<button wire:click.async="process">Process</button>
```

## さらに深く掘り下げる

`wire:click` ディレクティブは、Livewireで使用可能な多くのイベントリスナの1つにすぎません。このディレクティブ（および他のイベントリスナ）の機能に関する完全なドキュメントについては、[Livewireアクションのドキュメントページ](/docs/4.x/actions)をご覧ください。

## 関連項目

- **[アクション](/docs/4.x/actions)** — コンポーネントアクションの完全ガイド
- **[イベント](/docs/4.x/events)** — クリックハンドラからイベントをディスパッチ
- **[wire:confirm](/docs/4.x/wire-confirm)** — アクションに確認ダイアログを追加

## リファレンス

```blade
wire:click="methodName"
wire:click="methodName(param1, param2)"
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.prevent` | ブラウザのデフォルト動作を防ぎます |
| `.stop` | イベントの伝播を停止します |
| `.self` | イベントがこの要素で発生した場合にのみトリガーします |
| `.once` | リスナを1回だけ呼び出すようにします |
| `.debounce` | ハンドラを250msでデバウンスします（カスタム期間には `.debounce.500ms` を使用） |
| `.throttle` | ハンドラを最小250msごとにスロットルします（カスタムには `.throttle.500ms` を使用） |
| `.window` | `window` オブジェクトのイベントをリッスンします |
| `.document` | `document` オブジェクトのイベントをリッスンします |
| `.outside` | 要素の外側のクリックのみをリッスンします |
| `.passive` | スクロールのパフォーマンスをブロックしません |
| `.capture` | キャプチャフェーズでリッスンします |
| `.camel` | イベント名をキャメルケースに変換します |
| `.dot` | イベント名をドット記法に変換します |
| `.renderless` | アクション完了後の再レンダをスキップします |
| `.preserve-scroll` | 更新中にスクロール位置を維持します |
| `.async` | キューに入れずに並列でアクションを実行します |