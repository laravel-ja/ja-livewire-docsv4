
Livewireでは、`wire:submit`ディレクティブを使ってフォームの送信を簡単に処理できます。`<form>`要素に`wire:submit`を追加すると、Livewireはフォームの送信をインターセプトし、デフォルトのブラウザ処理を防止し、Livewireコンポーネントのメソッドを呼び出します。

以下は、`wire:submit`を使って「Create Post」フォームの送信を処理する基本的な例です。

```php
<?php

namespace App\Livewire;

use Livewire\Component;
use App\Models\Post;

class CreatePost extends Component
{
    public $title = '';

    public $content = '';

    public function save()
    {
        Post::create([
            'title' => $this->title,
            'content' => $this->content,
        ]);

        $this->redirect('/posts');
    }

    public function render()
    {
        return view('livewire.create-post');
    }
}
```

```blade
<form wire:submit="save"> <!-- [tl! highlight] -->
    <input type="text" wire:model="title">

    <textarea wire:model="content"></textarea>

    <button type="submit">Save</button>
</form>
```

上記の例では、ユーザーが「Save」をクリックしてフォームを送信すると、`wire:submit`が`submit`イベントをインターセプトし、サーバ上で`save()`アクションを呼び出します。

> [!info] Livewireは自動的に`preventDefault()`を呼び出します
> `wire:submit`は、他のLivewireイベントハンドラとは異なり、内部的に`event.preventDefault()`を呼び出すため、`.prevent`修飾子は必要ありません。これは、`submit`イベントをリッスンしながらデフォルトのブラウザ処理（エンドポイントへのフォームのフル送信）を防止したくないケースはほとんどないためです。

> [!info] Livewireは送信中にフォームを自動的に無効にします
> デフォルトでは、Livewireがフォームの送信をサーバに送っている間、フォームの送信ボタンを無効にし、すべてのフォーム入力を`readonly`としてマークします。これにより、ユーザーは最初の送信が完了するまで、同じフォームを再度送信できません。

## さらに詳しく

`wire:submit`は、Livewireが提供する多くのイベントリスナの1つにすぎません。次の2つのページでは、アプリケーションでの`wire:submit`の使用について、より詳しいドキュメントを提供しています。

* [Livewireでブラウザイベントに応答する](/docs/4.x/actions)
* [Livewireでフォームを作成する](/docs/4.x/forms)

## 関連情報

- **[フォーム](/docs/4.x/forms)** — Livewireでフォーム送信を処理する
- **[アクション](/docs/4.x/actions)** — アクションでフォームデータを処理する
- **[バリデーション](/docs/4.x/validation)** — 送信前にフォームをバリデーションする

## リファレンス

```blade
wire:submit="methodName"
wire:submit="methodName(param1, param2)"
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.prevent` | デフォルトのブラウザ動作を防止する（`wire:submit`では自動） |
| `.stop` | イベントの伝播を停止する |
| `.self` | イベントがこの要素で発生した場合にのみトリガーする |
| `.once` | リスナを1回だけ呼び出すことを保証する |
| `.debounce` | ハンドラを250msデバウンスする（カスタム期間には`.debounce.500ms`を使用） |
| `.throttle` | ハンドラを最低250msごとにスロットルする（カスタムには`.throttle.500ms`を使用） |
| `.window` | `window`オブジェクトのイベントをリッスンする |
| `.document` | `document`オブジェクトのイベントをリッスンする |
| `.passive` | スクロールのパフォーマンスをブロックしない |
| `.capture` | キャプチャフェーズ中にリッスンする |
| `.renderless` | アクション完了後の再レンダリングをスキップする |
| `.preserve-scroll` | 更新中もスクロール位置を維持する |
| `.async` | アクションをキューに入れず並列で実行する |
