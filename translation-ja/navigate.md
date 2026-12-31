
多くの現代的なWebアプリケーションは、「シングルページアプリケーション」(SPA)として構築されています。これらのアプリケーションでは、アプリケーションがレンダリングする各ページは、ブラウザによるページ全体のリロードを必要としなくなり、リクエストごとにJavaScriptとCSSアセットを再ダウンロードするオーバーヘッドを回避します。

*シングルページアプリケーション*の代替は、*マルチページアプリケーション*です。これらのアプリケーションでは、ユーザーがリンクをクリックするたびに、ブラウザが完全に新しいHTMLページをリクエストし、レンダリングします。

ほとんどのPHPアプリケーションは従来、マルチページアプリケーションでしたが、Livewireは、アプリケーション内のリンクに追加できるシンプルな属性`wire:navigate`を介して、シングルページアプリケーションの体験を提供します。

## 基本的な使い方

`wire:navigate`の使用例を見てみましょう。以下は、3つのLivewireコンポーネントをルートとして定義した、典型的なLaravelルートファイル（`routes/web.php`）です。

```php
use App\Livewire\Dashboard;
use App\Livewire\ShowPosts;
use App\Livewire\ShowUsers;

Route::livewire('/', 'pages::dashboard');

Route::livewire('/posts', 'pages::show-posts');

Route::livewire('/users', 'pages::show-users');
```

各ページのナビゲーションメニューの各リンクに`wire:navigate`を追加することで、Livewireはリンククリックの標準的な処理を防ぎ、独自のより高速なバージョンに置き換えます。

```blade
<nav>
    <a href="/" wire:navigate>Dashboard</a>
    <a href="/posts" wire:navigate>Posts</a>
    <a href="/users" wire:navigate>Users</a>
</nav>
```

以下は、`wire:navigate`リンクをクリックしたときに発生する処理の内訳です。

* ユーザーがリンクをクリックします
* Livewireはブラウザが新しいページにアクセスするのを防ぎます
* 代わりに、Livewireはバックグラウンドでページをリクエストし、ページ上部にローディングバーを表示します
* 新しいページのHTMLを受信すると、Livewireは現在のページのURL、`<title>`タグ、および`<body>`の内容を新しいページの要素に置き換えます

この手法は、ページロード時間を大幅に短縮し（多くの場合2倍の速さになり）、アプリケーションがJavaScriptで動作するシングルページアプリケーションのように「感じられる」ようになります。

## リダイレクト

Livewireコンポーネントのいずれかがアプリケーション内の別のURLにユーザーをリダイレクトする場合、Livewireに`wire:navigate`機能を使用して新しいページをロードするように指示することもできます。これを実現するには、`redirect()`メソッドに`navigate`引数を指定します。

```php
return $this->redirect('/posts', navigate: true);
```

これで、ページ全体のリクエストでユーザーを新しいURLへリダイレクトする代わりに、Livewireが現在のページの内容とURLを新しいページのものに置き換えます。

## リンクのプリフェッチ

デフォルトでは、Livewireは、ユーザーがリンクをクリックする前にページを*プリフェッチ*するための緩やかな戦略を含んでいます。

* ユーザーがマウスボタンを押し下げます
* Livewireはページのリクエストを開始します
* マウスボタンを放して*クリック*を完了します
* Livewireはリクエストを完了し、新しいページに移動します

驚くべきことに、ユーザーがマウスボタンを押し下げて放すまでの時間は、サーバからページ全体、またはその半分をロードするのに十分な時間であることがよくあります。

プリフェッチに対するさらに積極的なアプローチが必要な場合は、リンクに`.hover`修飾子を使用します。

```blade
<a href="/posts" wire:navigate.hover>Posts</a>
```

`.hover`修飾子は、ユーザーがリンクに`60`ミリ秒間カーソルを合わせるかフォーカスした後、Livewireにページをプリフェッチするように指示します。これにより、キーボードユーザーがタブでリンクに移動するときにも先手を取れます。遅延が経過する前にフォーカスが外れると、保留中のフォーカスによるプリフェッチをキャンセルします。

> [!warning] ホバー時のプリフェッチはサーバの使用量を増やします
> すべてのユーザーがカーソルを合わせた、またはフォーカスしたリンクをたどるとは限らないため、`.hover`を追加すると、不要になる可能性があるページをリクエストします。ただし、Livewireはページをプリフェッチする前に`60`ミリ秒待機することで、このオーバーヘッドの一部を軽減しようとします。

## ページ訪問間で要素を永続化する

オーディオやビデオプレーヤーなど、ページロード間で永続化する必要があるユーザーインターフェイスのパーツがある場合があります。たとえば、ポッドキャストアプリケーションでは、ユーザーが他のページを閲覧しながらエピソードを聞き続けたい場合があります。

これは、Livewireで`@persist`ディレクティブを使用して実現できます。

要素を`@persist`でラップし、名前を付けることで、`wire:navigate`を使用して新しいページを要求したときに、Livewireは一致する`@persist`を持つ新しいページの要素を探します。通常どおり要素を置き換える代わりに、Livewireは前のページの既存のDOM要素を新しいページで使用し、要素内の状態を保持します。

以下は、`@persist`を使用してページ間で永続化した`<audio>`プレーヤー要素の例です。

```blade
@persist('player')
    <audio src="{{ $episode->file }}" controls></audio>
@endpersist
```

上記のHTMLが両方のページ（現在のページと次のページ）に表示される場合、元の要素を新しいページで再利用します。オーディオプレーヤーの場合、あるページから別のページに移動しても、オーディオの再生が中断することはありません。

永続化した要素は、Livewireコンポーネントの外に配置する必要があることに注意してください。一般的な方法は、永続化した要素をメインレイアウト（`resources/views/layouts/app.blade.php`など）に配置することです。

```html
<!-- resources/views/layouts/app.blade.php -->

<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">

        <title>{{ $title ?? config('app.name') }}</title>

        @vite(['resources/css/app.css', 'resources/js/app.js'])

        @livewireStyles
    </head>
    <body>
        <main>
            {{ $slot }}
        </main>

        @persist('player') <!-- [tl! highlight:2] -->
            <audio src="{{ $episode->file }}" controls></audio>
        @endpersist

        @livewireScripts
    </body>
</html>
```

### アクティブなリンクの強調表示

以下のように、サーバ側のBladeを使用して、ナビゲーションバーで現在アクティブなページリンクを強調表示することに慣れているかもしれません。

```blade
<nav>
    <a href="/" class="@if (request->is('/')) font-bold text-zinc-800 @endif">Dashboard</a>
    <a href="/posts" class="@if (request->is('/posts')) font-bold text-zinc-800 @endif">Posts</a>
    <a href="/users" class="@if (request->is('/users')) font-bold text-zinc-800 @endif">Users</a>
</nav>
```

ただし、この方法は、Livewireがページロード間で再利用する永続化した要素の中では機能しません。代わりに、ナビゲーション中にアクティブなリンクを強調表示するには、2つの方法があります。

#### `data-current`属性を使用する

Livewireは、現在のページと一致する任意の`wire:navigate`リンクに自動的に`data-current`属性を追加します。これにより、追加のディレクティブなしで、CSSやTailwindを使ってアクティブなリンクをスタイリングできます。

```blade
<nav>
    <a href="/dashboard" wire:navigate class="data-current:font-bold data-current:text-zinc-800">Dashboard</a>
    <a href="/posts" wire:navigate class="data-current:font-bold data-current:text-zinc-800">Posts</a>
    <a href="/users" wire:navigate class="data-current:font-bold data-current:text-zinc-800">Users</a>
</nav>
```

`/posts`ページにアクセスすると、「Posts」リンクは自動的に`data-current`属性を受け取り、それに応じてスタイリングされます。

プレーンなCSSを使ってアクティブなリンクをスタイリングすることもできます。

```css
[data-current] {
    font-weight: bold;
    color: #18181b;
}
```

`wire:navigate`を使用しつつこの動作を無効にしたい場合は、`wire:current.ignore`ディレクティブを追加します。

```blade
<a href="/posts" wire:navigate wire:current.ignore>Posts</a>
```

#### `wire:current`ディレクティブを使用する

あるいは、Livewireの`wire:current`ディレクティブを使って、現在アクティブなリンクにCSSクラスを追加できます。

```blade
<nav>
    <a href="/dashboard" ... wire:current="font-bold text-zinc-800">Dashboard</a>
    <a href="/posts" ... wire:current="font-bold text-zinc-800">Posts</a>
    <a href="/users" ... wire:current="font-bold text-zinc-800">Users</a>
</nav>
```

これで、`/posts`ページにアクセスすると、「Posts」リンクは他のリンクよりも太字で強調表示されます。

> [!tip] シンプルさならdata-currentをお勧めします
> どちらの方法もうまく機能しますが、`data-current`属性を使うほうが、追加のディレクティブを必要とせず、Tailwindのデータ属性バリアントとシームレスに連携できるため、しばしばシンプルで柔軟です。

詳細については、[`wire:current`のドキュメント](/docs/4.x/wire-current)をお読みください。

### スクロール位置の保持

デフォルトでは、Livewireはページ間を前後に移動するときにページのスクロール位置を保持します。ただし、ページロード間で永続化している個々の要素のスクロール位置を保持したい場合があります。

これを行うには、以下のように、スクロールバーを含む要素に`wire:navigate:scroll`を追加する必要があります。

```html
@persist('sidebar')
<div class="overflow-y-scroll" wire:navigate:scroll> <!-- [tl! highlight] -->
    <!-- … -->
</div>
@endpersist
```

## JavaScriptフック

各ページナビゲーションは、3つのライフサイクルフックをトリガーします。

* `livewire:navigate`
* `livewire:navigating`
* `livewire:navigated`

すべてのタイプのナビゲーションで、Livewireがこれらのフックイベントをディスパッチすることに注意が必要です。これには、`Livewire.navigate()`を使用した手作業ナビゲーション、ナビゲーションが有効になっているリダイレクト、およびブラウザの戻るボタンと進むボタンの押下が含まれます。

以下は、これらの各イベントのリスナを登録する例です。

```js
document.addEventListener('livewire:navigate', (event) => {
    // ナビゲーションがトリガーされたときにトリガーされます。

    // 「キャンセル」できます（ナビゲートが実際に実行されるのを防ぎます）。
    event.preventDefault()

    // ナビゲーションのトリガーに関する役立つコンテキストが含まれています。
    let context = event.detail

    // ナビゲーションの目的地のURLオブジェクト...
    context.url

    // これが、戻る/進む（履歴状態）ナビゲーションによってトリガーされたナビゲーションであるか
    // どうかを示すブール値[true/false]...
    context.history

    // これのキャッシュされたバージョンがあるかどうかを示す
    // ブール値[true/false]。ネットワークラウンドトリップを介して
    // 新しいものをフェッチする代わりに...
    context.cached
})

document.addEventListener('livewire:navigating', (e) => {
    // 新しい HTML がページにスワップされる直前にトリガ

    // これは、ページがナビゲートされる前に
    // HTMLを変化させるのに適した場所です...

    // その後にコードを実行する onSwap コールバックを登録できる
    // new HTML is swapped onto the page but before scripts are loaded.
    // ダークモードなどの重要なスタイルを適用するのに適した場所
    // to prevent flickering...
    e.detail.onSwap(() => {
        // …
    })
})

document.addEventListener('livewire:navigated', () => {
    // ページナビゲーションの最終ステップとしてトリガーされます...

    // 「DOMContentLoaded」の代わりにページロード時にもトリガーされます...
})
```

> [!warning] イベントリスナはページ間で永続化します
>
> イベントリスナをドキュメントにアタッチすると、別のページに移動しても残ります。これにより、特定のページに移動した後にのみコードを実行する必要がある場合、またはページごとに同じイベントリスナを追加する場合に、予期しない動作が発生する可能性があります。イベントリスナを削除しないと、存在しない要素を探している場合に他のページで例外が発生したり、ナビゲーションごとにイベントリスナを複数回実行してしまったりする可能性があります。
>
> 実行が済んだイベントリスナを削除する簡単な方法は、`addEventListener`関数に3番目のパラメーターとしてオプション`{once: true}`を渡すことです。
> ```js
> document.addEventListener('livewire:navigated', () => {
>     // ...
> }, { once: true })
> ```

## 新しいページの手作業訪問

`wire:navigate`に加えて、JavaScriptを使用して`Livewire.navigate()`メソッドを手作業で呼び出して、新しいページへのアクセスをトリガーできます。

```html
<script>
    // …

Livewire.navigate('/new/url')
</script>
```

## View Transitionsによるページ訪問のアニメーション

デフォルトでは、`wire:navigate`は新しいページを即座に切り替えます。要素に`wire:transition.navigate`を追加すると、ブラウザの[View Transitions API](https://developer.mozilla.org/en-US/docs/Web/API/View_Transition_API)を使ってその領域をアニメーション化できます。

```blade
<main wire:transition.navigate>
    <!-- … -->
</main>
```

このディレクティブは要素単位でスコープされます：トランジションするのはマークした`<main>`のみです。サイドバーやヘッダなどの兄弟要素は、アニメーションなしで更新します。トランジションは、離れるページまたは移動先のページのいずれかにマークした要素が含まれている場合に実行されるため、クリック、プログラムによるナビゲーション、ブラウザの戻る・進むによる訪問が一貫して動作します。

名前を指定しないディレクティブは、ページのプライマリトランジション領域です。各ページには、名前のない領域を1つだけ含められます。追加の領域には一意の名前を付けてください。

```blade
<main wire:transition.navigate>...</main>

<aside wire:transition.navigate="secondary">...</aside>
```

### サイドバーを静止させる

Livewireはトランジションを要素単位でスコープするため、永続化したアプリケーションシェルに特別なトランジションCSSは必要ありません。両方のページで変化するコンテンツをマークし、シェルはマークしないままにします。

```blade
<body>
    <aside>
        <!-- このサイドバーは視覚的に固定されたまま-->
    </aside>

    <main wire:transition.navigate="content">
        {{ $slot }}
    </main>
</body>
```

Livewireは、要素領域がトランジションしている間、ブラウザのルートアニメーションを一時的に無効にし、マークしていないサイドバーがページと一緒にフェードアウトするのを防ぎます。

### ページ全体をトランジションさせる

ブラウザネイティブのページ全体のトランジションを使用するには、アプリケーションのレイアウトのドキュメント要素にディレクティブを配置します。

```blade
<html wire:transition.navigate>
    <!-- … -->
</html>
```

`<body>`に配置して、body全体を1つの要素領域としてトランジションさせることもできます。

### アニメーションのカスタマイズ

カスタムのトランジションCSSは、アプリケーションの共有`resources/css/app.css`ファイルに記述します。これは、レイアウトが`@vite`を使って読み込むのと同じスタイルシートです。これらのスタイルを共有スタイルシートに置いておくと、すべてのナビゲーションの遷移元と遷移先の双方でスタイルが存在することを保証します。

名前のない領域は、トランジション名`livewire-navigate`を使用します。たとえば、以下はデフォルトのアニメーションを短いフェードと上昇に置き換えます。

```css
@keyframes navigate-out {
    to { opacity: 0; transform: translateY(-0.5rem); }
}

@keyframes navigate-in {
    from { opacity: 0; transform: translateY(0.5rem); }
}

html:active-view-transition-type(navigate)::view-transition-old(livewire-navigate) {
    animation: navigate-out 150ms ease-in both;
}

html:active-view-transition-type(navigate)::view-transition-new(livewire-navigate) {
    animation: navigate-in 200ms ease-out both;
}
```

ナビゲーションのトランジションは`navigate`トランジションタイプを持ち、これらのルールを通常のコンポーネントの`wire:transition`アニメーションから分離します。Firefoxは基になるトランジションをサポートしていますが、現在はトランジションタイプを無視するため、タイプを指定しないフォールバックセレクタも提供しない限り、ブラウザのデフォルトのアニメーションを使用します。

### ページ間で要素をモーフする

両方のページで対応する要素に同じトランジション名を付けると、一方がもう一方へモーフします。

```blade
<!-- /posts -->
<h2 wire:transition.navigate="post-{{ $post->id }}">{{ $post->title }}</h2>

<!-- /posts/1 -->
<h1 wire:transition.navigate="post-{{ $post->id }}">{{ $post->title }}</h1>
```

Livewireは、トランジションの直前に基になる`view-transition-name`を割り当て、アニメーションが終了するとそれをクリアします。名前付き要素はプライマリ領域の内側に入れ子にできます。ブラウザはそれらを親のスナップショットから取り出し、独立してトランジションさせます。

通常の`wire:transition`要素は、Livewireコンポーネントの更新にスコープされたままです。`wire:navigate`のページトランジションが名前を付けたりアニメーション化したりすることはありません。

> [!warning] トランジション名はページごとに一意である必要があります
> `id`属性と同様、トランジション名は1ページにつき1回しか現れません。ループで名前をレンダリングするときは、一意の識別子を含めてください。

View Transitionsをサポートしていないブラウザ、動きを減らす設定を好むユーザー、ダイアログやポップオーバーが開いているページは、即時の切り替えにフォールバックします。

## アナリティクスソフトウェアとの併用

アプリで`wire:navigate`を使用してページをナビゲートする場合、`<head>`の`<script>`タグは、ページが最初にロードされたときにのみ評価されます。

これにより、[Fathom Analytics](https://usefathom.com/)などのアナリティクスソフトウェアに問題が発生します。これらのツールは、最初のページ変更だけでなく、すべてのページ変更で`<script>`スニペットが評価されることに依存しています。

[Google Analytics](https://marketingplatform.google.com/about/analytics/)などのツールは、これを自動的に処理するのに十分なほどスマートですが、Fathom Analyticsを使用する場合は、各ページのアクセスを適切に追跡するように、`data-spa="auto"`をスクリプトタグに追加する必要があります。

```blade
<head>
    <!-- … -->

    <!-- Fathom Analytics -->
    @if (! config('app.debug'))
        <script src="https://cdn.usefathom.com/script.js" data-site="ABCDEFG" data-spa="auto" defer></script> <!-- [tl! highlight] -->
    @endif
</head>
```

## スクリプトの評価

`wire:navigate`を使用して新しいページにナビゲートすると、ブラウザがページを変更したように*感じ*られます。ただし、ブラウザの観点から見ると、厳密には元のページにとどまっています。

このため、スタイルとスクリプトは最初のページで通常どおりに実行されますが、後続のページでは、通常JavaScriptを記述する方法を調整する必要がある場合があります。

以下に、`wire:navigate`を使用する場合に注意すべきいくつかの注意点とシナリオを示します。

### `DOMContentLoaded`に依存しない

実行したいコードを、ページが完全にロードされた後にのみ実行するように、JavaScriptを`DOMContentLoaded`イベントリスナ内に配置するのが一般的な方法です。

`wire:navigate`を使用する場合、ブラウザは`DOMContentLoaded`を最初のページアクセスでのみトリガーし、後続のアクセスではトリガーしません。

すべてのページアクセスでコードを実行するには、`DOMContentLoaded`のすべてのインスタンスを`livewire:navigated`に置き換えます。

```js
document.addEventListener('DOMContentLoaded', () => { // [tl! remove]
document.addEventListener('livewire:navigated', () => { // [tl! add]
    // …
})
```

これで、このリスナ内に配置したコードを、最初のページアクセス時、およびLivewireが後続のページへのナビゲートを完了した後に実行します。

このイベントをリッスンすることは、サードパーティライブラリを初期化するような場合に役立ちます。

### `<head>`のスクリプトは1回ロードされます

2つのページが`<head>`に同じ`<script>`タグを含んでいる場合、そのスクリプトを最初のページアクセスでのみ実行し、後続のページアクセスでは実行しません。

```blade
<!-- 1ページ目 -->
<head>
    <script src="/app.js"></script>
</head>

<!-- 2ページ目 -->
<head>
    <script src="/app.js"></script>
</head>
```

### 新しい`<head>`スクリプトが評価されます

後続のページに、最初のページアクセス時の`<head>`に存在しなかった新しい`<script>`タグが`<head>`に含まれている場合、Livewireは新しい`<script>`タグを実行します。

以下の例では、*2ページ目*には、サードパーティツール用の新しいJavaScriptライブラリが含まれています。ユーザーが*2ページ目*に移動すると、そのライブラリを評価します。

```blade
<!-- 1ページ目 -->
<head>
    <script src="/app.js"></script>
</head>

<!-- 2ページ目 -->
<head>
    <script src="/app.js"></script>
    <script src="/third-party.js"></script>
</head>
```

> [!info] ヘッドアセットは描画をブロックします
> `<head>`タグ内に`<script src="...">`のようなアセットを含む新しいページに移動する場合、そのアセットをフェッチして処理してからナビゲーションを完了し、新しいページを入れ替えます。これは意外な動作かもしれませんが、これらのアセットに依存するスクリプトがすぐにアクセスできるようにするためです。

### アセット変更時のリロード

アプリケーションのメインの JavaScript ファイル名にバージョンハッシュを含めることは一般的な方法です。これにより、アプリケーションの新しいバージョンをデプロイした後、ユーザーはブラウザのキャッシュが提供する古いバージョンではなく、最新の JavaScript アセットを受け取ることができます。

しかし、`wire:navigate`を使用し、各ページへのアクセスが新しいブラウザページのロードではなくなったため、ユーザーはデプロイ後も古い JavaScript を受け取っている可能性があります。

これを防ぐために、`<head>`内の`<script>`タグに`data-navigate-track`を追加します。

```blade
<!-- 1ページ目 -->
<head>
    <script src="/app.js?id=123" data-navigate-track></script>
</head>

<!-- 2ページ目 -->
<head>
    <script src="/app.js?id=456" data-navigate-track></script>
</head>
```

ユーザーが *2ページ目* にアクセスすると、Livewire は新しい JavaScript アセットを検出し、ブラウザのページ全体のリロードをトリガーします。

[LaravelのViteプラグイン](https://laravel.com/docs/vite#loading-your-scripts-and-styles) を使用してアセットをバンドルおよび提供している場合、Livewire はレンダリングした HTML アセットタグに`data-navigate-track`を自動的に追加します。通常どおりアセットとスクリプトを参照し続けることができます。

```blade
<head>
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
```

Livewire は、レンダリングした HTML タグに自動的に`data-navigate-track`を挿入します。

> [!warning] クエリ文字列の変更のみが追跡される
> Livewire は、`[data-navigate-track]`要素のクエリ文字列（`?id="456"`）が変わった場合にのみページをリロードし、URI 自体の変更（`/app.js`）ではリロードしません。

### `<body>` 内のスクリプトは再評価される

Livewire は新しいページごとに`<body>`の内容全体を置き換えるため、新しいページのすべての`<script>`タグを実行します。

```blade
<!-- 1ページ目 -->
<body>
    <script>
        console.log('Runs on page one')
    </script>
</body>

<!-- 2ページ目 -->
<body>
    <script>
        console.log('Runs on page two')
    </script>
</body>
```

`<body>`内に一度だけ実行したい`<script>`タグがある場合は、`<script>`タグに`data-navigate-once`属性を追加すると、Livewire は最初のページへのアクセス時にのみ実行します。

```blade
<script data-navigate-once>
    console.log('Runs only on page one')
</script>
```

## プログレスバーのカスタマイズ

ページのロードに 150ms より長くかかる場合、Livewire はページの上部にプログレスバーを表示します。

Livewire の設定ファイル（`config/livewire.php`）内で、このバーの色をカスタマイズしたり、完全に無効にしたりできます。

```php
'navigate' => [
    'show_progress_bar' => false,
    'progress_bar_color' => '#2299dd',
],
```

## 関連項目

- **[ページ](/docs/4.x/pages)** — ルーティング可能なページコンポーネントを作成する
- **[リダイレクト](/docs/4.x/redirecting)** — アクションからプログラムでナビゲーションする
- **[@persist](/docs/4.x/directive-persist)** — ページナビゲーションをまたいで要素を永続化する
- **[wire:navigate](/docs/4.x/wire-navigate)** — リンクにSPAナビゲーションを追加する
