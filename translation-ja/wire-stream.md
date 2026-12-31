
Livewireでは、`wire:stream` API を使用して、リクエストが完了する前にコンテンツをWebページにストリームできます。これは、生成したレスポンスをストリームするAIチャットボットのようなものにとって非常に便利な機能です。

> [!warning] Laravel Octane との互換性はありません
> Livewire は現在、Laravel Octane で `wire:stream` を使用することをサポートしていません。

`wire:stream` の最も基本的な機能を示すために、以下に、ボタンを押すと「3」から「0」までのカウントダウンをユーザーに表示する簡単な CountDown コンポーネントを示します。

```php
use Livewire\Component;

class CountDown extends Component
{
    public $start = 3;

    public function begin()
    {
        while ($this->start >= 0) {
            // 現在のカウントをブラウザにストリームします...
            $this->stream(  // [tl! highlight:4]
                to: 'count',
                content: $this->start,
                replace: true,
            );

            // 数字の間を1秒間一時停止します...
            sleep(1);

            // カウンターを減らします...
            $this->start = $this->start - 1;
        };
    }

    public function render()
    {
        return <<<'HTML'
        <div>
            <button wire:click="begin">Start count-down</button>

            <h1>Count: <span wire:stream="count">{{ $start }}</span></h1> <!-- [tl! highlight] -->
        </div>
        HTML;
    }
}
```

ユーザーが「Start count-down」を押したときのユーザー視点からの動きは次のとおりです。
* ページに「Count: 3」が表示されます
* 「Start count-down」ボタンを押します
* 1秒経過すると「Count: 2」が表示されます
* このプロセスは「Count: 0」が表示されるまで続きます

上記のすべては、単一のネットワークリクエストをサーバに送信している間に起こります。

ボタンを押したときにシステム側で何が起こっているかは次のとおりです。
* `begin()`メソッドを呼び出すリクエストをLivewireに送信します
* `begin()`メソッドを呼び出し、`while`ループが始まります
* `$this->stream()`を呼び出すと、すぐにブラウザへの「ストリームしたレスポンス」を開始します
* ブラウザは、コンポーネント内の `wire:stream="count"` を持つ要素を見つけて、その内容を受信したペイロード（最初にストリームした数値の場合は "3"）で置き換えるよう指示する、ストリームレスポンスを受信します
* `sleep(1)`メソッドにより、サーバは1秒間ハングします
* `while`ループを繰り返し、新しい数値を毎秒ストリーミングするプロセスは、`while`条件が偽になるまで続きます
* `begin()`の実行が完了し、すべてのカウントをブラウザにストリーミングすると、Livewireはリクエストライフサイクルを終了し、コンポーネントをレンダリングして、最終的なレスポンスをブラウザに送信します

## チャットボットのレスポンスのストリーミング

`wire:stream` の一般的なユースケースは、ストリームレスポンスをサポートするAPI（[OpenAI の ChatGPT](https://chat.openai.com/) など）から受信したチャットボットのレスポンスをストリーミングすることです。

以下は、`wire:stream`を使用して ChatGPT のようなインターフェイスを実現する例です。

```php
use Livewire\Component;

class ChatBot extends Component
{
    public $prompt = '';

    public $question = '';

    public $answer = '';

    function submitPrompt()
    {
        $this->question = $this->prompt;

        $this->prompt = '';

        $this->js('$wire.ask()');
    }

    function ask()
    {
        $this->answer = OpenAI::ask($this->question, function ($partial) {
            $this->stream(to: 'answer', content: $partial); // [tl! highlight]
        });
    }

    public function render()
    {
        return <<<'HTML'
        <div>
            <section>
                <div>ChatBot</div>

                @if ($question)
                    <article>
                        <hgroup>
                            <h3>User</h3>
                            <p>{{ $question }}</p>
                        </hgroup>

                        <hgroup>
                            <h3>ChatBot</h3>
                            <p wire:stream="answer">{{ $answer }}</p> <!-- [tl! highlight] -->
                        </hgroup>
                    </article>
                @endif
            </section>

            <form wire:submit="submitPrompt">
                <input wire:model="prompt" type="text" placeholder="Send a message" autofocus>
            </form>
        </div>
        HTML;
    }
}
```

上記の例で何が起こっているかは次のとおりです。
* ユーザーは「Send a message」というラベルのテキストフィールドに入力して、チャットボットに質問します。
* [Enter]キーを押します。
* ネットワークリクエストをサーバに送信し、メッセージを `$question` プロパティに設定し、`$prompt` プロパティをクリアします。
* レスポンスをブラウザに送り返し、入力をクリアします。`$this->js('...')` を呼び出したため、`ask()` メソッドを呼び出す新しいリクエストをサーバへトリガーします。
* `ask()` メソッドは ChatBot API を呼び出し、コールバックの `$partial` パラメータを介してストリームしたレスポンスの部分を受信します。
* 各 `$partial` をブラウザにストリーミングし、ページの `wire:stream="answer"` 要素に書き込んで、回答が段階的に表示されていきます。
* レスポンス全体を受信すると、Livewire リクエストが完了し、ユーザーは完全なレスポンスを受信します。

## 置き換えと追加

`$this->stream()` を使用して要素にコンテンツをストリーミングする場合、Livewire にターゲット要素のコンテンツをストリームしたコンテンツで置き換えるか、既存のコンテンツに追加するかを指示できます。

置き換えまたは追加のどちらも、シナリオに応じて望ましい場合があります。たとえば、チャットボットからのレスポンスをストリーミングする場合、通常は追加が望ましい（したがってデフォルトです）。ただし、カウントダウンのようなものを表示する場合は、置き換えの方が適しています。

`replace:` パラメータにブール値を指定して `$this->stream` に渡すことで、置き換えと追加のどちらにするかを設定できます。

```php
// コンテンツを追加...
$this->stream(to: 'target', content: '...');

// コンテンツを置き換え...
$this->stream(to: 'target', content: '...', replace: true);
```

追加/置き換えは、`.replace` 修飾子を追加または削除することにより、ターゲット要素レベルで指定することもできます。

```blade
// コンテンツを追加...
<div wire:stream="target">

// コンテンツを置き換え...
<div wire:stream.replace="target">
```

## リファレンス

```blade
wire:stream="name"
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.replace` | 要素の内容を追加するのではなく置き換えます |
