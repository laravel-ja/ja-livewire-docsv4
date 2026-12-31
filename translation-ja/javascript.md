
## LivewireコンポーネントでのJavaScriptの使用

LivewireとAlpineは、HTML内で直接動的なコンポーネントを構築するための多くのユーティリティを提供しますが、HTMLの外に出てコンポーネント用の素のJavaScriptを実行した方が便利な場合もあります。

> [!warning] クラスベースのコンポーネントでは @@script ディレクティブが必要です
> このページの例では素の `<script>` タグを使用しており、これは**単一ファイル**および**マルチファイル**コンポーネントで動作します。**クラスベースのコンポーネント**（BladeビューがPHPクラスとは別のファイルにある場合）を使用している場合は、スクリプトタグを `@@script` ディレクティブで囲む必要があります。
>
> ```blade
> @@script
> <script>
>     // Your JavaScript here...
> </script>
> @@endscript
> ```
>
> これにより、Livewireは、クラスベースのコンポーネントでも実行タイミングを適切に処理できるようになります。

### スクリプトの実行

コンポーネントのテンプレート内に直接 `<script>` タグを追加すると、コンポーネントのロード時にJavaScriptを実行できます。

Livewireがこれらのスクリプトを処理するため、ページをロードした後、Livewireコンポーネントがレンダする前という完璧なタイミングで実行されます。つまり、スクリプトを正しくロードするために `document.addEventListener('...')` でラップする必要がなくなりました。

これはまた、遅延ロードまたは条件付きでロードしたLivewireコンポーネントが、ページの初期化後もJavaScriptを実行できることを意味します。

```blade
<div>
    ...
</div>

<script>
    // このJavascriptはこのコンポーネントがページにロードされるたびに実行されます...
</script>
```

Livewireコンポーネント内で使うJavaScriptアクションを登録するなど、より完全な例を次に示します。

```blade
<div>
    <button wire:click="$js.increment">+</button>
</div>

<script>
    this.$js.increment = () => {
        console.log('increment')
    }
</script>
```

JavaScriptアクションの詳細については、[アクションのドキュメント](/docs/4.x/actions#javascript-actions)をご覧ください。

### スクリプトの実行タイミング

コンポーネントのスクリプトは、マークアップがDOMに存在するとき、ただしAlpineがそれを初期化する前に実行します。Livewireはスクリプトが終了するまでコンポーネントツリーの初期化を中断するため、スクリプトが登録するもの（`Alpine.data()` プロバイダ、`$js` アクション、カスタムディレクティブ）は、コンポーネントのマークアップ内のどの式を評価する前にも存在することを保証します。

```blade
<div x-data="audioUploader">
    <span x-text="message"></span>
</div>

<script>
    Alpine.data('audioUploader', () => ({
        message: 'Loaded',
    }))
</script>
```

これは初回のページロード時と、コンポーネントがページに登場するすべての方法（遅延ロード、親の更新からの動的マウント、アイランド、`wire:navigate`）に当てはまります。

このタイミングの結果として知っておくべきことがいくつかあります。

* `$wire.$el` や通常のDOMクエリは機能します。スクリプト実行時にマークアップが存在しているためです。
* マークアップの初期化で生じるもの（`$refs`、Alpineコンポーネントの状態）はまだ存在しません。Alpineコンポーネントの `init()` フックまたは `await $wire.$nextTick()` の後に取得してください。
* スクリプトの読み込み中は、コンポーネントのマークアップは表示されていますが、まだインタラクティブではありません。このウィンドウは通常気づかないほど短いですが、重いモジュールの場合は、スクリプトの準備が整うまで表示したくない要素に [`x-cloak`](https://alpinejs.dev/directives/cloak) を付けることができます。これはコンポーネントの初期化まで有効です。
* スクリプトの読み込みに失敗したり例外が発生したりしても、Livewireはエラーをログに記録し、コンポーネントを初期化するのでページは動作し続けます。

### スクリプトからの`$wire`の使用

コンポーネント内に `<script>` タグを追加すると、Livewireコンポーネントの `$wire` オブジェクトに自動的にアクセスできるようになります。

以下は、単純な `setInterval` を使用して2秒ごとにコンポーネントをリフレッシュする例です（[`wire:poll`](/docs/4.x/wire-poll) で簡単に実現できますが、要点を示すためのシンプルな方法です）。

```blade
<script>
    setInterval(() => {
        $wire.$refresh()
    }, 2000)
</script>
```

## `$wire` オブジェクト

`$wire` オブジェクトは、Livewireコンポーネントに対するJavaScriptインターフェイスです。コンポーネントのプロパティやメソッド、サーバと対話するためのユーティリティへのアクセスを提供します。

コンポーネントスクリプト内では、`$wire` を直接使用できます。以下に、よく使用する最も重要なメソッドを示します。

```js
// Access and modify properties
$wire.count
$wire.count = 5
$wire.$set('count', 5)

// Call component methods
$wire.save()
$wire.delete(postId)

// Refresh the component
$wire.$refresh()

// イベントをディスパッチ
$wire.$dispatch('post-created', { postId: 2 })

// Listen for events
$wire.$on('post-created', (event) => {
    console.log(event.postId)
})

// ルート要素にアクセス
$wire.$el.querySelector('.modal')
```

> [!tip] $wire の完全なリファレンス
> すべての `$wire` メソッドとプロパティの包括的なリストについては、このページ下部の [$wire リファレンス](#the-wire-object-1)をご覧ください。

## アセットの読み込み

コンポーネントの `<script>` タグは、Livewireコンポーネントがロードするたびに少量のJavaScriptを実行するのに便利ですが、コンポーネントと一緒にページ上にスクリプトやスタイルのアセット全体を読み込みたい場合もあります。

以下は、`@assets` を使用して [Pikaday](https://github.com/Pikaday/Pikaday) という日付ピッカーライブラリを読み込み、コンポーネント内で初期化する例です。

```blade
<div>
    <input type="text" data-picker>
</div>

@assets
<script src="https://cdn.jsdelivr.net/npm/pikaday/pikaday.js" defer></script>
<link rel="stylesheet" type="text/css" href="https://cdn.jsdelivr.net/npm/pikaday/css/pikaday.css">
@endassets

<script>
    new Pikaday({ field: $wire.$el.querySelector('[data-picker]') });
</script>
```

このコンポーネントがロードすると、Livewireはスクリプトを評価する前に、`@assets` をそのページに確実に読み込むようにします。さらに、指定された `@assets` は、このコンポーネントのインスタンスがページにいくつあっても、1ページにつき1回だけ読み込みます。これは、ページ上のコンポーネントインスタンスごとに評価するコンポーネントスクリプトとは異なります。

## インターセプタ

Livewireリクエストは、**アクション**（最も細かい単位）、**メッセージ**（コンポーネント単位）、**リクエスト**（HTTPレベル）の3つのレベルでインターセプトできます。

```js
// Action interceptors - fire for each action call
$wire.intercept(callback)                     // All actions on this component
$wire.intercept('save', callback)             // Only 'save' action
Livewire.interceptAction(callback)            // Global (all components)

// Message interceptors - fire for each component message
$wire.interceptMessage(callback)              // Messages from this component
$wire.interceptMessage('save', callback)      // Only when message contains 'save'
Livewire.interceptMessage(callback)           // Global (all components)

// リクエストインターセプタ - 各HTTPリクエストで発火
$wire.interceptRequest(callback)              // Requests involving this component
$wire.interceptRequest('save', callback)      // Only when request contains 'save'
Livewire.interceptRequest(callback)           // Global (all requests)
```

すべてのインターセプタは、購読を解除する関数を返します。

```js
let unsubscribe = $wire.intercept(callback)
unsubscribe() // Remove the interceptor
```

### アクションインターセプタ

アクションインターセプタは最も細かい単位です。コンポーネントの各メソッド呼び出しに対して発火します。

```js
$wire.intercept(({ action, onSend, onCancel, onSuccess, onError, onFailure, onFinish }) => {
    // action.name        - Method name ('save', '$refresh', etc.)
    // action.params      - Method parameters
    // action.component   - Component instance
    // action.cancel()    - Cancel this action

    onSend(({ call }) => {
        // call: { method, params, metadata }
    })

    onCancel(() => {})

    onSuccess((result) => {
        // result: Return value from PHP method
    })

    onError(({ response, body, preventDefault }) => {
        preventDefault() // Prevent error modal
    })

    onFailure(({ error }) => {
        // error: Network error
    })

    onFinish(() => {
        // DOM morphが完了した後（またはエラー/キャンセル時）に実行
    })
})
```

### メッセージインターセプタ

メッセージインターセプタは各コンポーネントの更新に対して発火します。メッセージは1つ以上のアクションを含みます。

```js
$wire.interceptMessage(({ message, cancel, onSend, onCancel, onSuccess, onSkipped, onError, onFailure, onStream, onFinish }) => {
    // message.component  - Component instance
    // message.actions    - Set of actions in this message
    // message.isSkipped() - True if the server skipped this message
    // cancel()           - Cancel this message

    onSend(({ payload }) => {
        // payload: { snapshot, updates, calls }
    })

    onCancel(() => {})

    onSuccess(({ payload, onSync, onEffect, onMorph, onMorphed, onRender }) => {
        // payload: { snapshot, effects }

        onSync(() => {})          // 状態同期後
        onEffect(() => {})        // After effects processed
        onMorph(async () => {})   // Advanced: add awaited DOM morph work
        onMorphed(() => {})       // After all DOM morph work completes
        onRender(() => {})        // 次のアニメーションフレームで
    })

    onSkipped(() => {
        // サーバがこのメッセージを意図的にスキップした（例：未変更の
        // reactive child). No payload, no morph, no render — but action
        // promises still resolve. Use for telemetry or dev tools.
    })

    onError(({ response, body, preventDefault }) => {
        preventDefault() // Prevent error modal
    })

    onFailure(({ error }) => {})

    onStream(async ({ json }) => {
        // json: Parsed stream chunk
        // 次のチャンクが処理される前に非同期処理が待機される
    })

    onFinish(() => {
        // DOM morphが完了した後（またはエラー/キャンセル/スキップ時）に実行
    })
})
```

`onMorph` は、Livewireが待機する必要がある非同期のDOM処理を提供するための高度なフックです。更新したDOMにアクセスする必要があるほとんどのコードは `onMorphed` を使用すべきです。これはレスポンスのコンポーネント、アイランド、スロットのモーフがすべて完了した後、アクションプロミスが解決して `onFinish` を実行する前に実行します。

#### タイミング

成功したリクエストでのフックの実行順序。

1. `onSuccess` - サーバのレスポンス直後
2. `onSync` - 状態のマージ後
3. `onEffect` - エフェクトの処理後
4. `onMorph` - 待機中のDOMモーフフェーズ中
5. `onMorphed` - すべてのDOMモーフ処理の完了後
6. `onFinish` - `onMorphed` の後
7. `onRender` - 次の `requestAnimationFrame` で

スキップしたメッセージ（変更のないリアクティブな子など）では、`onSuccess` の代わりに `onSkipped` が発火し、その後 `onFinish` が発火します。適用するものがないため、モーフやレンダに関するフックは発火しません。

アクションプロミス（`.then()`）は `onFinish` と同じタイミングで解決します（モーフ後、またはスキップ時は即座に）。

### リクエストインターセプタ

リクエストインターセプタは各HTTPリクエストに対して発火します。1つのリクエストは、複数のコンポーネントからのメッセージを含む場合があります。

```js
$wire.interceptRequest(({ request, onSend, onCancel, onSuccess, onError, onFailure, onResponse, onParsed, onStream, onRedirect, onDump, onFinish }) => {
    // request.messages   - Set of messages in this request
    // request.cancel()   - Cancel this request

    onSend(({ responsePromise }) => {})

    onCancel(() => {})

    onResponse(({ response }) => {
        // response: Fetch Response (before body read)
    })

    onParsed(({ response, body }) => {
        // body: Response body as string
    })

    onSuccess(({ response, body, json }) => {})

    onError(({ response, body, preventDefault }) => {
        preventDefault() // Prevent error modal
    })

    onFailure(({ error }) => {})

    onStream(({ response }) => {})

    onRedirect(({ url, preventDefault }) => {
        preventDefault() // Prevent redirect
    })

    onDump(({ html, preventDefault }) => {
        preventDefault() // Prevent dump modal
    })

    onFinish(() => {})
})
```

### 例

**コンポーネントのローディング状態:**

```blade
<script>
    $wire.intercept(({ onSend, onFinish }) => {
        onSend(() => $wire.$el.classList.add('opacity-50'))
        onFinish(() => $wire.$el.classList.remove('opacity-50'))
    })
</script>
```

**削除前の確認:**

```blade
<script>
    $wire.intercept('delete', ({ action }) => {
        if (!confirm('Are you sure?')) {
            action.cancel()
        }
    })
</script>
```

**グローバルなセッション有効期限切れの処理:**

```js
Livewire.interceptRequest(({ onError }) => {
    onError(({ response, preventDefault }) => {
        if (response.status === 419) {
            preventDefault()
            if (confirm('Session expired. Refresh?')) {
                window.location.reload()
            }
        }
    })
})
```

**アクション固有の成功通知:**

```blade
<script>
    $wire.intercept('save', ({ onSuccess, onError }) => {
        onSuccess(() => showToast('Saved!'))
        onError(() => showToast('Failed to save', 'error'))
    })
</script>
```

## グローバルLivewireイベント

Livewireは、外部スクリプトからカスタム拡張ポイントを登録するための2つの役立つブラウザイベントをディスパッチします。

```html
<script>
    document.addEventListener('livewire:init', () => {
        // Livewireがロードされた後、ページで初期化される前に実行されます...
        // ページ上で初期化される前に...
    })

    document.addEventListener('livewire:initialized', () => {
        // Livewireがページでの初期化を完了した直後に実行されます...
        // ページ上で初期化される前に...
    })
</script>
```

> [!info]
> [カスタムディレクティブの登録](#registering-custom-directives)または[ライフサイクルフック](#javascript-hooks)を`livewire:init`内で登録すると、Livewireがページでの初期化を開始する前に使用できるようになるため、多くの場合有益です。

## `Livewire`グローバルオブジェクト

Livewireのグローバルオブジェクトは、外部スクリプトからLivewireと対話するための最適な出発点です。

クライアント側のコード内のどこからでも、`window`でグローバル`Livewire` JavaScriptオブジェクトにアクセスできます。

`livewire:init`イベントリスナ内で`window.Livewire`を使用すると便利なことがよくあります。

### コンポーネントへのアクセス

次のメソッドを使用して、現在のページにロードされている特定のLivewireコンポーネントにアクセスできます。

```js
// ページ上の最初のコンポーネントの$wireオブジェクトを取得します...
let component = Livewire.first()

// IDで指定されたコンポーネントの`$wire`オブジェクトを取得します...
let component = Livewire.find(id)

// 名前でコンポーネント`$wire`オブジェクトの配列を取得します...
let components = Livewire.getByName(name)

// ページ上のすべてのコンポーネントの`$wire`オブジェクトを取得します...
let components = Livewire.all()
```

> [!info]
> これらの各メソッドは、Livewireのコンポーネントの状態を表す`$wire`オブジェクトを返します。
> <br><br>
> これらのオブジェクトの詳細については、[`$wire`ドキュメント](#the-wire-object)を参照してください。

### イベントの操作

PHPで個々のコンポーネントからイベントをディスパッチおよびリッスンすることに加えて、グローバルの `Livewire` オブジェクトを使用すると、アプリケーション内のどこからでも [Livewireのイベントシステム](/docs/4.x/events) と対話できます。

```js
// リスニングしているLivewireコンポーネントにイベントをディスパッチします...
Livewire.dispatch('post-created', { postId: 2 })

// 名前で指定されたLivewireコンポーネントにイベントをディスパッチします...
Livewire.dispatchTo('dashboard', 'post-created', { postId: 2 })

// Livewireコンポーネントからディスパッチされたイベントをリッスンします...
Livewire.on('post-created', ({ postId }) => {
    // …
})
```

特定のシナリオでは、グローバルなLivewireイベントの登録を解除する必要がある場合があります。たとえば、Alpineコンポーネントと`wire:navigate`を使用する場合、ページ間を移動する際に`init`を呼び出すと、複数のリスナを登録してしまう可能性があります。これに対処するには、Alpineが自動的に呼び出す`destroy`関数を使用します。この関数内のすべてのリスナをループして登録を解除し、不要な累積を防ぎます。

```js
Alpine.data('MyComponent', () => ({
    listeners: [],
    init() {
        this.listeners.push(
            Livewire.on('post-created', (options) => {
                // 何かをする...
            })
        );
    },
    destroy() {
        this.listeners.forEach((listener) => {
            listener();
        });
    }
}));
```
### ライフサイクルフックの使用

Livewireでは、`Livewire.hook()`を使用してグローバルライフサイクルのさまざまな部分にフックできます。

```js
// 指定された内部Livewireフックで実行するコールバックを登録します...
Livewire.hook('component.init', ({ component, cleanup }) => {
    // …
})
```

LivewireのJavaScriptフックの詳細については、[下記](#javascript-hooks)を参照してください。

### カスタムディレクティブの登録

Livewireでは、`Livewire.directive()`を使用してカスタムディレクティブを登録できます。

以下は、JavaScriptの`confirm()`ダイアログを使用して、サーバに送信する前にアクションを確認またはキャンセルするカスタム`wire:confirm`ディレクティブの例です。

```html
<button wire:confirm="Are you sure?" wire:click="delete">Delete post</button>
```

`Livewire.directive()`を使用した`wire:confirm`の実装を次に示します。

```js
Livewire.directive('confirm', ({ el, directive, component, cleanup }) => {
    let content =  directive.expression

    // 「directive」オブジェクトを使用すると、解析されたディレクティブにアクセスできます。
    // たとえば、wire:click.prevent = "deletePost(1)"の値は次のとおりです。
    //
    // directive.raw = wire:click.prevent
    // directive.value = "click"
    // directive.modifiers = ['prevent']
    // directive.expression = "deletePost(1)"

    let onClick = e => {
        if (! confirm(content)) {
            e.preventDefault()
            e.stopImmediatePropagation()
        }
    }

    el.addEventListener('click', onClick, { capture: true })

    // ページがアクティブなままである間に、LivewireコンポーネントがDOMから削除された場合に、
    // `cleanup()`内にクリーンアップコードを登録します。
    // LivewireコンポーネントがDOMから削除された場合に...
    cleanup(() => {
        el.removeEventListener('click', onClick)
    })
})
```

## JavaScript フック

高度なユーザー向けに、Livewire は内部のクライアント側「フック」システムを公開しています。次のフックを使用して、Livewire の機能を拡張したり、Livewire アプリケーションに関する詳細情報を取得したりできます。

### コンポーネントの初期化

Livewire が新しいコンポーネントを検出するたびに（最初のページロード時または後で）、`component.init` イベントをトリガーします。`component.init` にフックして、新しいコンポーネントに関連するものをインターセプトまたは初期化できます。

```js
Livewire.hook('component.init', ({ component, cleanup }) => {
    //
})
```

Livewireの初期エフェクト（イベントリスナ、スクリプト、サーバがディスパッチしたJavaScriptなど）に依存する高度な統合には、`component.initialized` を使用します。これはLivewireがそれらのエフェクトを処理した後、コンポーネントの子要素の初期化を続ける前に実行します。

```js
Livewire.hook('component.initialized', ({ component }) => {
    //
})
```

詳細については、[コンポーネントオブジェクトに関するドキュメント](#the-component-object)を参照してください。

### DOM 要素の初期化

新しいコンポーネントを初期化するときにイベントをトリガーすることに加えて、Livewire は特定の Livewire コンポーネント内の各 DOM 要素に対してイベントをトリガーします。

これは、アプリケーション内でカスタム Livewire HTML 属性を提供するために使用できます。

```js
Livewire.hook('element.init', ({ component, el }) => {
    //
})
```

### DOM Morph フック

DOM モーフィングフェーズ中（Livewire がネットワークラウンドトリップを完了した後）、Livewire は変更したすべての要素に対して一連のイベントをトリガーします。

```js
Livewire.hook('morph.updating',  ({ el, component, toEl, skip, childrenOnly }) => {
	//
})

Livewire.hook('morph.updated', ({ el, component }) => {
	//
})

Livewire.hook('morph.removing', ({ el, component, skip }) => {
	//
})

Livewire.hook('morph.removed', ({ el, component }) => {
	//
})

Livewire.hook('morph.adding',  ({ el, component }) => {
	//
})

Livewire.hook('morph.added',  ({ el }) => {
	//
})
```

要素ごとに発生するイベントに加えて、Livewire コンポーネントごとに `morph` イベントと `morphed` イベントが発生します。

```js
Livewire.hook('morph',  ({ el, component }) => {
	// `component`内の子要素がmorphされる直前に実行（部分的なmorphを除く）
})

Livewire.hook('morphed',  ({ el, component }) => {
    // Runs after all child elements in `component` are morphed (excluding partial morphing)
})
```

## サーバサイドでのJavaScript評価

コンポーネント内で直接JavaScriptを実行する以外に、`js()` メソッドを使用してサーバサイドのPHPコードからJavaScript式を評価できます。

これは通常、サーバ側のアクションを実行した後に、何らかのクライアント側のフォローアップを実行する場合に役立ちます。

たとえば、以下は投稿をデータベースに保存した後にクライアント側のアラートダイアログをトリガーする `post.create` コンポーネントです。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Component;

new class extends Component {
    public $title = '';

    public function save()
    {
        // Save post to database...

        $this->js("alert('Post saved!')");
    }
};
```

サーバで投稿をデータベースに保存し、レスポンスのDOMモーフが完了した後に、JavaScript式 `alert('Post saved!')` をクライアントで実行します。

式の中から現在のコンポーネントの `$wire` オブジェクトにアクセスできます。

```php
$this->js('$wire.$refresh()');
$this->js('$wire.$dispatch("post-created", { id: ' . $post->id . ' })');
```

## 一般的なパターン

実際のアプリケーションでLivewireとJavaScriptを使用する際の一般的なパターンをいくつか紹介します。

### サードパーティライブラリの統合

多くのJavaScriptライブラリは、要素をページに追加したときに初期化する必要があります。コンポーネントのロード時にライブラリを初期化するには、コンポーネントスクリプトを使用します。

```blade
<div>
    <div id="map" style="height: 400px;"></div>
</div>

@assets
<script src="https://maps.googleapis.com/maps/api/js?key=YOUR_KEY"></script>
@endassets

<script>
    new google.maps.Map($wire.$el.querySelector('#map'), {
        center: { lat: {{ $latitude }}, lng: {{ $longitude }} },
        zoom: 12
    });
</script>
```

### localStorageとの同期

`$watch` を使用して、コンポーネントの状態をlocalStorageと同期できます。

```blade
<script>
    // 初期化時にlocalStorageから読み込む
    if (localStorage.getItem('draft')) {
        $wire.content = localStorage.getItem('draft');
    }

    // 変更時にlocalStorageへ保存
    $wire.$watch('content', (value) => {
        localStorage.setItem('draft', value);
    });
</script>
```

### `@js` ディレクティブの使用

PHPデータをJavaScriptで直接使用できるように出力する必要がある場合は、`@js` ディレクティブを使用できます。

```blade
<script>
    let posts = @js($posts)

    // "posts" will now be a JavaScript array of post data from PHP.
</script>
```

## ベストプラクティス

### コンポーネントスクリプトとグローバルスクリプト

**コンポーネントスクリプトを使用すべき場合:**
- JavaScriptがそのコンポーネントの機能に固有のものである場合
- `$wire` やコンポーネント固有のデータにアクセスする必要がある場合
- コンポーネントがロードするたびにコードを実行する必要がある場合

**グローバルスクリプトを使用すべき場合:**
- カスタムディレクティブやフックを登録する場合
- グローバルなイベントリスナを設定する場合
- アプリ全体のJavaScriptを初期化する場合

### メモリリークの回避

コンポーネントスクリプトでイベントリスナを追加すると、Livewireはコンポーネントを削除したときに自動的にクリーンアップします。ただし、グローバルなインターセプタやフックを使用している場合は、適切なタイミングでクリーンアップしてください。

```js
// Component-level - automatically cleaned up ✓
$wire.intercept(({ onSend }) => {
    onSend(() => console.log('Sending...'));
});

// グローバルレベル - ページのライフサイクル全体にわたって存続
Livewire.interceptMessage(({ onSend }) => {
    onSend(() => console.log('Sending...'));
});
```

### デバッグのヒント

**ブラウザコンソールからコンポーネントにアクセス:**
```js
// ページ上の最初のコンポーネントを取得
let $wire = Livewire.first()

// コンポーネントの状態を確認
console.log($wire.count)

// メソッドを呼び出す
$wire.increment()
```

**すべてのリクエストを監視:**
```js
Livewire.interceptRequest(({ onSend }) => {
    onSend(() => {
        console.log('Request sent:', Date.now());
    });
});
```

**コンポーネントのスナップショットを表示:**
```js
let component = Livewire.first().__instance()
console.log(component.snapshot)
```

### パフォーマンスの考慮事項

- LivewireのDOMモーフの対象にしたくない要素には `wire:ignore` を使用する
- `wire:model.debounce` やJavaScriptのデバウンスを使用して、コストの高い操作をデバウンスする
- すぐに表示されないコンポーネントには遅延ロード（`lazy` パラメータ）を使用する
- 独立して更新する孤立した領域にはアイランドの使用を検討する

## 関連項目

- **[スタイル](/docs/4.x/styles)** — コンポーネントにスコープ付きCSSを追加する
- **[Alpine](/docs/4.x/alpine)** — クライアント側のインタラクティビティにAlpineを使用する
- **[アクション](/docs/4.x/actions)** — コンポーネントでJavaScriptアクションを作成する
- **[プロパティ](/docs/4.x/properties)** — $wireでJavaScriptからプロパティにアクセスする
- **[イベント](/docs/4.x/events)** — JavaScriptでイベントをディスパッチおよびリッスンする

## リファレンス

LivewireのJavaScriptシステムを拡張する場合は、遭遇する可能性のあるさまざまなオブジェクトを理解することが重要です。

以下は、Livewireの関連する内部プロパティの網羅的なリファレンスです。

念のため述べておくと、平均的なLivewireユーザーはこれらと対話することはまずありません。これらのオブジェクトのほとんどは、Livewireの内部システムまたは上級ユーザー向けに用意したものです。

### `$wire`オブジェクト

次の一般的な`Counter`コンポーネントを考えてみましょう。

```php
<?php

namespace App\Livewire;

use Livewire\Component;

class Counter extends Component
{
    public $count = 1;

    public function increment()
    {
        $this->count++;
    }

    public function render()
    {
        return view('livewire.counter');
    }
}
```

Livewireは、一般に`$wire`と呼ぶオブジェクトの形式で、サーバ側のコンポーネントのJavaScript表現を公開します。

```js
let $wire = {
    // すべてのコンポーネントのパブリックプロパティは、$wireで直接アクセスできます...
    count: 0,

    // すべてのパブリックメソッドは公開され、$wireで呼び出し可能です...
    increment() { ... },

    // 親コンポーネントが存在する場合、親コンポーネントの`$wire`オブジェクトにアクセスします...
    $parent,

    // LivewireコンポーネントのルートDOM要素にアクセスします...
    $el,

    // 現在のLivewireコンポーネントのIDにアクセスします...
    $id,

    // 名前でプロパティの値を取得します...
    // 使用法：$wire.$get('count')
    $get(name) { ... },

    // 名前でコンポーネントのプロパティを設定します...
    // 使用法：$wire.$set('count', 5)
    $set(name, value, live = true) { ... },

    // ブール値プロパティの値を切り替えます...
    $toggle(name, live = true) { ... },

    // メソッドを呼び出します...
    // 使用法：$wire.$call('increment')
    $call(method, ...params) { ... },

    // JavaScriptアクションを定義します...
    // 使用法：$wire.$js('increment', () => { ... })
    // Usage: $wire.$js.increment = () => { ... }
    $js(name, callback) { ... },

    // [DEPRECATED] Entangle - You probably don't need this.
    // 代わりに $wire を直接使用してプロパティにアクセス
    // 使用法：<div x-data="{ count: $wire.$entangle('count') }">
    $entangle(name, live = false) { ... },

    // プロパティの値の変更を監視します...
    // 使用法：Alpine.$watch('count', (value, old) => { ... })
    $watch(name, callback) { ... },

    // 次のアクションを名前付きアイランドにスコープ
    // 任意のメソッド呼び出しをチェーンできるよう $wire を返す
    // The chained action will only re-render the named island.
    // Usage: $wire.$island('revenue').$refresh()
    // Usage: $wire.$island('feed', { mode: 'append' }).loadMore()
    $island(name, options = {}) { ... },

    // サーバにメッセージを送信してコンポーネントをリフレッシュ
    // HTMLを再レンダリングしてページにスワップします...
    $refresh() { ... },

    // 上記の`$refresh`と同じです。より技術的な名前です...
    $commit() { ... }, // Alias for $refresh()

    // このコンポーネントまたはその子からディスパッチされたイベントをリッスンします...
    // 使用法：$wire.$on('post-created', () => { ... })
    $on(event, callback) { ... },

    // このコンポーネントまたはリクエストからトリガーされたライフサイクルフックをリッスンします...
    // Usage: $wire.$hook('message.sent', () => { ... })
    $hook(name, callback) { ... },

    // このコンポーネントからイベントをディスパッチします...
    // 使用法：$wire.$dispatch('post-created', { postId: 2 })
    $dispatch(event, params = {}) { ... },

    // 別のコンポーネントにイベントをディスパッチします...
    // 使用法：$wire.$dispatchTo('dashboard', 'post-created', { postId: 2 })
    $dispatchTo(otherComponentName, event, params = {}) { ... },

    // このコンポーネントのみにイベントをディスパッチします...
    $dispatchSelf(event, params = {}) { ... },

    // `wire:model`を介さずに、
    // ファイルをコンポーネントに直接アップロードするためのJS API...
    $upload(
        name, // プロパティ名
        file, // File JavaScriptオブジェクト
        finish = () => { ... }, // アップロードが完了すると実行されます...
        error = () => { ... }, // アップロード中にエラーが発生した場合に実行されます...
        progress = (event) => { // アップロードの進行状況に合わせて実行されます...
            event.detail.progress // 1〜100の整数...
        },
    ) { ... },

    // 複数のファイルを同時にアップロードするためのAPI...
    $uploadMultiple(name, files, finish, error, progress) { },

    // 一時的にアップロードされたが保存されていないアップロードを削除します...
    $removeUpload(name, tmpFilename, finish, error) { ... },

    // このコンポーネントインスタンスのアクションインターセプタを登録
    // Usage: $wire.intercept(({ action, onSend, onCancel, onSuccess, onError, onFailure, onFinish }) => { ... })
    // Or scope to specific action: $wire.intercept('save', ({ action, onSuccess }) => { ... })
    intercept(actionOrCallback, callback) { ... },

    // Alias for intercept
    interceptAction(actionOrCallback, callback) { ... },

    // Register a message interceptor for this component instance
    // Usage: $wire.interceptMessage(({ message, cancel, onSend, onCancel, onSuccess, onSkipped, onError, onFailure, onFinish }) => { ... })
    // Or scope to specific action: $wire.interceptMessage('save', callback)
    interceptMessage(actionOrCallback, callback) { ... },

    // Register a request interceptor for this component instance
    // Usage: $wire.interceptRequest(({ request, onSend, onCancel, onSuccess, onError, onFailure, onFinish }) => { ... })
    // Or scope to specific action: $wire.interceptRequest('save', callback)
    interceptRequest(actionOrCallback, callback) { ... },

    // 基になる「コンポーネント」オブジェクトを取得します...
    __instance() { ... },
}
```

`$wire` の詳細については、[JavaScriptでプロパティにアクセスするためのLivewireドキュメント](/docs/4.x/properties#accessing-properties-from-javascript)をご覧ください。

### `snapshot` オブジェクト

ネットワークリクエストごとに、Livewire は PHP コンポーネントを JavaScript で利用できるオブジェクトにシリアライズします。このスナップショットを使用してコンポーネントを PHP オブジェクトにアンシリアライズし直すため、改ざんを防ぐためのメカニズムが組み込まれています。

```js
let snapshot = {
    // コンポーネントのシリアライズされた状態（public プロパティ）...
    data: { count: 0 },

    // コンポーネントに関する長期的な情報...
    memo: {
        // コンポーネントの一意の ID...
        id: '0qCY3ri9pzSSMIXPGg8F',

        // コンポーネントの名前。例：<livewire:[name] />
        name: 'counter',

        // コンポーネントが最初にロードされた
        // Web ページの URI、メソッド、およびロケール。
        // これは、元のリクエストから後続のコンポーネント更新リクエスト（コミット）に
        // to subsequent component update requests (messages)...
        path: '/',
        method: 'GET',
        locale: 'en',

        // ネストされた「子」コンポーネントのリスト。
        // 内部テンプレート ID をキーとし、コンポーネント ID を値とします...
        children: [],

        // このコンポーネントが "lazy loaded" されたかどうか
        lazyLoaded: false,

        // 最後の要求中に発生した
        // 検証エラーのリスト...
        errors: [],
    },

    // このスナップショットの安全に暗号化されたハッシュ。
    // これにより、悪意のあるユーザーがサーバ上の所有されていないリソースに
    // アクセスする目的でスナップショットを改ざんした場合、
    // チェックサム検証は失敗し、
    // エラーがスローされます...
    checksum: '1bc274eea17a434e33d26bcaba4a247a4a7768bd286456a83ea6e9be2d18c1e7',
}
```

### `component` オブジェクト

ページ上のすべてのコンポーネントには、その状態を追跡し、基盤となる機能を公開する、対応するコンポーネントオブジェクトが舞台裏にあります。これは `$wire` よりも 1 つ深いレイヤーです。高度な使用を目的としています。

以下は、上記の `Counter` コンポーネントの実際のコンポーネントオブジェクトで、JS コメントに関連するプロパティの説明を記載しています。

```js
let component = {
    // コンポーネントのルート HTML 要素...
    el: HTMLElement,

    // コンポーネントの一意の ID...
    id: '0qCY3ri9pzSSMIXPGg8F',

    // コンポーネントの「名前」（<livewire:[name] />）...
    name: 'counter',

    // 最新の「effects」オブジェクト。Effects はサーバラウンドトリップからの「副作用」です。
    // これらには、リダイレクト、ファイルダウンロードなどが含まれます...
    effects: {},

    // コンポーネントの最後に認識されたサーバ側の状態...
    canonical: { count: 0 },

    // コンポーネントの可変データオブジェクト。
    // ライブクライアント側の状態を表します...
    ephemeral: { count: 0 },

    // `this.ephemeral` のリアクティブバージョン。
    // このオブジェクトへの変更は、AlpineJS 式によって取得されます...
    reactive: Proxy,

    // 通常 Alpine 内で `$wire` として使用される Proxy オブジェクト。
    // これは、Livewire コンポーネント用の使いやすい
    // JS オブジェクトインターフェイスを提供することを目的としています...
    $wire: Proxy,

    // ネストされた「子」コンポーネントのリスト。
    // 内部テンプレート ID をキーとし、コンポーネント ID を値とします...
    children: [],

    // このコンポーネントの最後に認識された「snapshot」表現。
    // スナップショットはサーバ側のコンポーネントから取得され、
    // バックエンドで PHP オブジェクトを再作成するために使用されます...
    snapshot: {...},

    // 上記のスナップショットの解析されていないバージョン。
    // これは、次のラウンドトリップでサーバに送り返すために使用されます。
    // JS 解析は PHP エンコーディングを混乱させ、チェックサムの不一致が頻繁に発生するためです。
    snapshotEncoded: '{"data":{"count":0},"memo":{"id":"0qCY3ri9pzSSMIXPGg8F","name":"counter","path":"\/","method":"GET","children":[],"lazyLoaded":true,"errors":[],"locale":"en"},"checksum":"1bc274eea17a434e33d26bcaba4a247a4a7768bd286456a83ea6e9be2d18c1e7"}',
}
```

### `message` ペイロード

ブラウザでLivewireコンポーネントに対してアクションを実行すると、ネットワークリクエストをトリガーします。そのネットワークリクエストには、1つまたは複数のコンポーネントと、サーバ向けのさまざまな命令が含まれます。内部的には、これらのコンポーネントのネットワークペイロードを「メッセージ」と呼びます。

「メッセージ」は、コンポーネントの更新が必要なときにフロントエンドからバックエンドへ送信するデータを表します。コンポーネントは、状態と更新を含むメッセージをバックエンドに送信する必要のあるアクションを実行するまで、フロントエンドでレンダおよび操作されます。

このスキーマは、ブラウザの DevTools のネットワークタブで確認できるペイロードや、[Livewire の JavaScript フック](#javascript-hooks) で見覚えがあるでしょう。

```js
let message = {
    // スナップショットオブジェクト
    snapshot: { ... },

    // サーバで更新するプロパティの
    // キーと値のペアリスト...
    updates: {},

    // サーバ側で呼び出すメソッド（パラメータ付き）の配列...
    calls: [
        { method: 'increment', params: [] },
    ],
}
```
