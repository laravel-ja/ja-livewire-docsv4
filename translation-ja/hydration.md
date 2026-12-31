
Livewireを使うと、まるでサーバサイドのPHPクラスを直接Webブラウザにアタッチしているように感じられます。ボタンを押すだけでサーバサイドの関数を直接呼び出せるなどの機能が、この錯覚を支えています。しかし実際には、それは単なる錯覚に過ぎません。

バックグラウンドでは、Livewireは実際には標準的なWebアプリケーションと非常によく似た動作をします。静的なHTMLをブラウザにレンダリングし、ブラウザのイベントをリッスンし、AJAXリクエストを送信してサーバサイドのコードを呼び出します。

Livewireがサーバに送信する各AJAXリクエストは「ステートレス」（コンポーネントの状態を保持する長時間実行されるバックエンドプロセスがないことを意味します）であるため、Livewireは更新を行う前に、コンポーネントの直近に把握していた状態を再作成する必要があります。

Livewireは、サーバサイドの更新を行うたびにPHPコンポーネントの「スナップショット」を作成し、次のリクエストでコンポーネントを再作成または*再開*できるようにします。

このドキュメント全体を通して、スナップショットを作成するプロセスを「デハイドレート(dehydration)」、スナップショットからコンポーネントを再作成するプロセスを「ハイドレート(hydration)」と呼びます。

## デハイドレート

Livewireがサーバサイドのコンポーネントを*デハイドレート*(dehydrate)する場合、次の2つのことを行います。

* コンポーネントのテンプレートをHTMLにレンダリングする
* コンポーネントのJSONスナップショットを作成する

### HTMLのレンダリング

コンポーネントをマウントした後、または更新を行った後、Livewireはコンポーネントの`render()`メソッドを呼び出して、Bladeテンプレートを生のHTMLに変換します。

たとえば、以下の `counter` コンポーネントを見てみましょう。

```php
<?php

use Livewire\Component;

new class extends Component {
    public $count = 1;

    public function increment()
    {
        $this->count++;
    }

    public function render()
    {
        return <<<'HTML'
        <div>
            Count: {{ $count }}

            <button wire:click="increment">+</button>
        </div>
        HTML;
    }
};
```

マウントまたは更新のたびに、Livewireは上記の `counter` コンポーネントを次のHTMLにレンダします。

```html
<div>
    Count: 1

    <button wire:click="increment">+</button>
</div>
```

### スナップショット

次のリクエストの際にサーバ上で `counter` コンポーネントを再作成するために、Livewireはコンポーネントの状態を可能な限り多く捕捉するJSONスナップショットを作成します。

```js
{
    state: {
        count: 1,
    },

    memo: {
        name: 'counter',

        id: '1526456',
    },
}
```

スナップショットの2つの異なる部分、`memo`と`state`に注目してください。

`memo`部分はコンポーネントを識別して再作成するために必要な情報を格納するために使用され、`state`部分はコンポーネントのすべてのパブリックプロパティの値を格納します。

> [!info]
> 上記のスナップショットは、Livewireの実際のスナップショットを簡略化したものです。実際のアプリケーションでは、スナップショットにはバリデーションエラー、子コンポーネントのリスト、ロケールなど、さらに多くの情報が含まれます。スナップショットオブジェクトの詳細については、[スナップショットスキーマのドキュメント](/docs/4.x/javascript#the-snapshot-object)を参照してください。

### HTMLへのスナップショットの埋め込み

コンポーネントが最初にレンダリングすると、LivewireはスナップショットをJSONとして`wire:snapshot`というHTML属性内に保存します。これにより、LivewireのJavaScriptコアはJSONを抽出し、ランタイムオブジェクトに変換できます。

```html
<div wire:id="..." wire:snapshot="{ state: {...}, memo: {...} }">
    Count: 1

    <button wire:click="increment">+</button>
</div>
```

## ハイドレート

コンポーネントの更新をトリガーすると、たとえば `counter` コンポーネントで「+」ボタンを押すと、次のようなペイロードをサーバに送信します。

```js
{
    calls: [
        { method: 'increment', params: [] },
    ],

    snapshot: {
        state: {
            count: 1,
        },

        memo: {
            name: 'counter',

            id: '1526456',
        },
    }
}
```

Livewireが `increment` メソッドを呼び出す前に、まず新しい `counter` インスタンスを作成し、スナップショットの状態で初期化する必要があります。

この結果を実現するPHPの疑似コードを次に示します。

```php
$state = request('snapshot.state');
$memo = request('snapshot.memo');

$instance = Livewire::new($memo['name'], $memo['id']);

foreach ($state as $property => $value) {
    $instance[$property] = $value;
}
```

上記のスクリプトをたどると、`counter` オブジェクトを作成した後、そのパブリックプロパティがスナップショットが提供する状態に基づいて設定されていることがわかります。

## 高度なハイドレーション

上記の `counter` の例はハイドレーションの概念を説明するのに適していますが、整数（`1`）のような単純な値のハイドレートをLivewireがどのように扱うかを示しているにすぎません。

ご存知のように、Livewireは整数以外にも、より高度なプロパティタイプを多数サポートしています。

もう少し複雑な例、`todos` コンポーネントを見てみましょう。

```php
<?php

use Livewire\Component;

new class extends Component {
    public $todos;

    public function mount() {
        $this->todos = collect([
            'first',
            'second',
            'third',
        ]);
    }
};
```

ご覧のとおり、`$todos`プロパティに、3つの文字列を内容とする[Laravel collection](https://laravel.com/docs/collections#main-content)を設定しています。

JSONだけではLaravelコレクションを表現する方法がないため、Livewireは代わりに、スナップショット内の純粋なデータにメタデータを関連付ける独自のパターンを作成しました。

この `todos` コンポーネントのスナップショットのstateオブジェクトは次のとおりです。

```js
state: {
    todos: [
        [ 'first', 'second', 'third' ],
        { s: 'clctn', class: 'Illuminate\\Support\\Collection' },
    ],
},
```

次のような、より単純なものを期待していた方は、戸惑うかもしれません。

```js
state: {
    todos: [ 'first', 'second', 'third' ],
},
```

ただし、Livewireがこのデータに基づいてコンポーネントをハイドレートする場合、それがプレーンな配列ではなくコレクションであることを知る方法はありません。

したがって、Livewireは、タプル（2つのアイテムの配列）の形式で、代替の状態構文をサポートしています。

```js
todos: [
    [ 'first', 'second', 'third' ],
    { s: 'clctn', class: 'Illuminate\\Support\\Collection' },
],
```

Livewireがコンポーネントの状態をhydrationするときにタプルを検出すると、タプルの2番目の要素に格納されている情報を使用して、1番目の要素に格納されている状態をよりインテリジェントにhydrationします。

より明確に示すために、上記のスナップショットに基づいてLivewireがコレクションプロパティを再作成する方法を示す簡略化したコードを次に示します。

```php
[ $state, $metadata ] = request('snapshot.state.todos');

$collection = new $metadata['class']($state);
```

ご覧のとおり、Livewireは状態に関連付けたメタデータを使用して、完全なコレクションクラスを導き出します。

### 深くネストしたタプル

このアプローチの明確な利点の1つは、深くネストしたプロパティをデハイドレートおよびハイドレートできることです。

たとえば、上記の `todos` の例で、コレクションの3番目のアイテムをプレーンな文字列ではなく [Laravel Stringable](https://laravel.com/docs/helpers#method-str) にした場合を考えてみましょう。

```php
<?php

use Livewire\Component;

new class extends Component {
    public $todos;

    public function mount() {
        $this->todos = collect([
            'first',
            'second',
            str('third'),
        ]);
    }
};
```

このコンポーネントの状態のデハイドレート後のスナップショットは、次のようになります。

```js
todos: [
    [
        'first',
        'second',
        [ 'third', { s: 'str' } ],
    ],
    { s: 'clctn', class: 'Illuminate\\Support\\Collection' },
],
```

ご覧のとおり、コレクションの3番目のアイテムは、メタデータタプルにデハイドレート済みです。タプルの最初の要素はプレーンな文字列値であり、2番目の要素は、この文字列が*stringable*であることをLivewireに示すフラグです。

### カスタムプロパティタイプのサポート

内部的には、Livewireは最も一般的なPHPおよびLaravelタイプのハイドレートをサポートしています。ただし、Livewireがサポートしていないタイプに対応したい場合は、[シンセサイザ](/docs/4.x/synthesizers) — プリミティブ以外のプロパティタイプをハイドレート/デハイドレートするためのLivewireの内部メカニズム — を使用してこれを行うことができます。

## 関連項目

- **[ライフサイクルフック](/docs/4.x/lifecycle-hooks)** — hydrate() と dehydrate() フックを使用する
- **[プロパティ](/docs/4.x/properties)** — リクエスト間でプロパティを保持する仕組み
- **[モーフィング](/docs/4.x/morphing)** — LivewireがDOMを更新する仕組み
- **[シンセサイザ](/docs/4.x/synthesizers)** — プロパティのシリアライズをカスタマイズする
- **[リリーストークン](/docs/4.x/release-tokens)** — デプロイにより非互換になったスナップショットを期限切れにする
