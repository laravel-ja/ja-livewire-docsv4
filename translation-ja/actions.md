Livewireのアクションとは、ボタンのクリックやフォームの送信など、フロントエンドの操作により起動可能なコンポーネントのメソッドのことです。これにより、開発者はブラウザから直接PHPメソッドを呼び出すという開発者体験を得られ、アプリケーションのフロントエンドとバックエンドを結びつけるお決まりのコードの作成に手間取らずに、アプリケーションのロジックへ集中できます。

基本的な例として、`save`アクションの呼び出しを見てみましょう。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public $title = '';

    public $content = '';

    public function save()
    {
        Post::create([
            'title' => $this->title,
            'content' => $this->content,
        ]);

        return redirect()->to('/posts');
    }
};
?>

<form wire:submit="save"> <!-- [tl! highlight] -->
    <input type="text" wire:model="title">

    <textarea wire:model="content"></textarea>

    <button type="submit">Save</button>
</form>
```

上記の例では、ユーザーが"Save"をクリックしてフォームを送信すると、`wire:submit`が`submit`イベントをインターセプトし、サーバ上の`save()`アクションを呼び出します。

基本的に、アクションはAJAXリクエストを手作業で送信および処理する手間をかけずに、ユーザー操作をサーバ側の機能に簡単にマッピングする方法です。
## パラメータの受け渡し

Livewireでは、Bladeテンプレートからコンポーネントのアクションにパラメータを渡すことができ、アクションを呼び出すときに、そのアクションに追加のデータまたは状態をフロントエンドから提供できます。

たとえば、ユーザーが投稿を削除できる`ShowPosts`コンポーネントがあるとします。投稿のIDをパラメータとしてLivewireコンポーネントの`delete()`アクションへ渡すことができます。次に、アクションは関連する投稿をフェッチし、データベースから削除できます。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Auth::user()->posts;
    }

    public function delete($id)
    {
        $post = Post::findOrFail($id);

        $this->authorize('delete', $post);

        $post->delete();
    }
};
```

```blade
<div>
    @foreach ($this->posts as $post)
        <div wire:key="{{ $post->id }}">
            <h1>{{ $post->title }}</h1>
            <span>{{ $post->content }}</span>

            <button wire:click="delete({{ $post->id }})">Delete</button> <!-- [tl! highlight] -->
        </div>
    @endforeach
</div>
```

IDが２の投稿の場合、上記のBladeテンプレートの"Delete"ボタンは、ブラウザで次のようにレンダします。

```blade
<button wire:click="delete(2)">Delete</button>
```

このボタンをクリックすると、`delete()`メソッドを呼び出し、`$id`へ"2"の値を渡します。

> [!warning] アクションパラメータを信用しないでください。
> アクションパラメータは、HTTPリクエストの入力と同様に扱う必要があります。つまり、アクションパラメータの値を信用してはなりません。データベース内でエンティティを更新する前に、そのエンティティの所有権を常に確認する必要があります。
>
> 詳細については、[セキュリティ上の懸念とベストプラクティス](/docs/4.x/actions#security-concerns)に関するドキュメントを参照してください。


さらに便利な機能として、アクションにパラメータとして渡すモデルIDに対応するEloquentモデルを自動的に解決します。これは[ルートモデルバインディング](/docs/4.x/components#using-route-model-binding)と非常によく似ています。使い始めるには、アクションパラメータをモデルクラスで型ヒントすると、IDの代わりに該当するモデルをデータベースから自動的に取得し、アクションに渡します。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Auth::user()->posts;
    }

    public function delete(Post $post) // [tl! highlight]
    {
        $this->authorize('delete', $post);

        $post->delete();
    }
};
```

## 依存注入

アクションのシグネチャでパラメータを型ヒントすることにより、[Laravelの依存注入](https://laravel.com/docs/controllers#dependency-injection-and-controllers)システムを利用できます。LivewireとLaravelは、コンテナからアクションの依存関係を自動的に解決します。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Illuminate\Support\Facades\Auth;
use App\Repositories\PostRepository;
use Livewire\Attributes\Computed;
use Livewire\Component;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Auth::user()->posts;
    }

    public function delete(PostRepository $posts, $postId) // [tl! highlight]
    {
        $posts->deletePost($postId);
    }
};
```

```blade
<div>
    @foreach ($this->posts as $post)
        <div wire:key="{{ $post->id }}">
            <h1>{{ $post->title }}</h1>
            <span>{{ $post->content }}</span>

            <button wire:click="delete({{ $post->id }})">Delete</button> <!-- [tl! highlight] -->
        </div>
    @endforeach
</div>
```

この例では、`delete()`メソッドは、呼び出し元が渡す`$postId`パラメータを受け取る前に、[Laravelのサービスコンテナ](https://laravel.com/docs/container#main-content)が解決した`PostRepository`インスタンスを受け取ります。

## イベントリスナ

Livewireは、さまざまなユーザー操作に対応できるよう、さまざまなイベントリスナをサポートしています。

| リスナ        | 説明                               |
|-----------------|-------------------------------------------|
| `wire:click`    | 要素をクリックしたとき起動      |
| `wire:submit`   | フォームを送信したとき起動        |
| `wire:keydown`  | キーを押したとき起動      |
| `wire:keyup`  | キーを離したとき起動     |
| `wire:mouseenter`| マウスが要素へ入ったとき起動 |
| `wire:*`| `wire:`の後に続くテキストは、リスナのイベント名として使用 |

`wire:`の後のイベント名は何でもよいため、Livewireはリッスンする必要があるかもしれないあらゆるブラウザイベントをサポートします。たとえば、`transitionend`をリッスンするには、`wire:transitionend`を使用します。

### 特定キーのリッスン

Livewireの便利なエイリアスの１つを使用すると、キープレスイベントリスナを特定のキーまたはキーの組み合わせに絞り込めます。

たとえば、ユーザーが検索ボックスに入力した後で `Enter`キーを押したときに検索を実行するには、`wire:keydown.enter`を使用できます。

```blade
<input wire:model="query" wire:keydown.enter="searchPosts">
```

最初のキーエイリアスの後にさらにキーエイリアスをチェーンして、キーの組み合わせをリッスンできます。たとえば、`Shift`キーを押している間のみ`Enter`キーをリッスンする場合は、次のように記述します。

```blade
<input wire:keydown.shift.enter="...">
```

以下に、使用可能なすべてのキー修飾子のリストを示します。

| 修飾子      | キー                          |
|---------------|------------------------------|
| `.shift`      | Shift                        |
| `.enter`      | Enter                        |
| `.space`      | Space                        |
| `.ctrl`       | Ctrl                         |
| `.cmd`        | Cmd                          |
| `.meta`       | MacのCmd、WindowsのWindowsキー |
| `.alt`        | Alt                          |
| `.up`         | 上矢印                     |
| `.down`       | 下矢印                   |
| `.left`       | 左矢印                   |
| `.right`      | 右矢印                  |
| `.escape`     | Escape                       |
| `.tab`        | Tab                          |
| `.caps-lock`  | Caps Lock                    |
| `.equal`      | イコール、`=`                   |
| `.period`     | ピリオド、`.`                  |
| `.slash`      | スラッシュ、`/`           |

### イベントハンドラ修飾子

Livewireは、一般的なイベント処理タスクを簡単にするための便利な修飾子も用意しています。

たとえば、イベントリスナ内から`event.preventDefault()`を呼び出す必要がある場合は、イベント名の末尾に`.prevent`を付けます。

```blade
<input wire:keydown.prevent="...">
```

以下に、使用可能なすべてのイベントリスナ修飾子とその機能の完全なリストを示します。

| 修飾子         | 機能                                                     |
|------------------|---------------------------------------------------------|
| `.prevent`       | `.preventDefault()`の呼び出しと同等               |
| `.stop`          | `.stopPropagation()`の呼び出しと同等              |
| `.window`        | `window`オブジェクトでイベントをリッスン                 |
| `.outside`       | 要素の「外側(outside)」のクリックのみをリッスン            |
| `.document`      | `document`オブジェクトでイベントをリッスン              |
| `.once`          | リスナを１回だけ呼び出すようにする                 |
| `.debounce`      | ハンドラをデフォルト値の250msで間引く               |
| `.debounce.100ms`| 指定時間でハンドラを間引く       |
| `.throttle`      | 最低でも250ms間隔でしか呼び出さないようハンドラをスロットリング |
| `.throttle.100ms`| カスタム間隔でハンドラをスロットリング                |
| `.self`          | イベントがこの要素で発生した場合にのみリスナを呼び出し、子要素では呼び出さない |
| `.camel`         | イベント名をキャメルケースへ変換 （`wire:custom-event` -> "customEvent"） |
| `.dot`           | イベント名をドット表記へ変換（`wire:custom-event` -> "custom.event"） |
| `.passive`       | `wire:touchstart.passive`はスクロールパフォーマンスをブロックしない |
| `.capture`       | 「キャプチャ」フェーズでイベントをリッスンする                 |

`wire:`は[Alpine](https://alpinejs.dev)の`x-on`ディレクティブを内部で使用しているため、これらの修飾子はAlpineによって利用可能になっています。これらの修飾子をいつ使用すべきかについての詳細は、[Alpineのイベントドキュメント](https://alpinejs.dev/essentials/events)を参照してください。

### サードパーティイベントの処理

Livewireは、サードパーティライブラリによって発生した、カスタムイベントのリッスンもサポートしています。

たとえば、プロジェクトで[Trix](https://trix-editor.org/)リッチテキストエディターを使用しており、`trix-change`イベントをリッスンしてエディターのコンテンツをキャプチャしたいとします。これは、`wire:trix-change`ディレクティブを使用して実現できます。

```blade
<form wire:submit="save">
    <!-- … -->

    <trix-editor
        wire:trix-change="setPostContent($event.target.value)"
    ></trix-editor>

    <!-- … -->
</form>
```

この例では、`trix-change`イベントをトリガーするたびに`setPostContent`アクションを呼び出し、Livewireコンポーネントの`content`プロパティをTrixエディターの現在の値で更新します。

> [!info] `$event`を使用してイベントオブジェクトにアクセスできます。
> Livewireイベントハンドラ内では、`$event`を使用してイベントオブジェクトにアクセスできます。これは、イベントに関する情報を参照するのに役立ちます。たとえば、`$event.target`を使用して、イベントをトリガーした要素にアクセスできます。

> [!warning]
> 上記のTrixデモコードは不完全であり、イベントリスナのデモンストレーションとしてのみ役立ちます。そのまま使用すると、すべてのキーストロークでネットワークリクエストが発生します。よりパフォーマンスの高い実装は次のようになります。
>
> ```blade
> <trix-editor
>    x-on:trix-change="$wire.content = $event.target.value"
>></trix-editor>
> ```

### ディスパッチしたカスタムイベントのリッスン

アプリケーションでAlpineからカスタムイベントをディスパッチする場合、Livewireを使用してそれらのイベントをリッスンすることもできます。

```blade
<div wire:custom-event="...">

    <!-- このコンポーネント内で深くネストされている: -->
    <button x-on:click="$dispatch('custom-event')">...</button>

</div>
```

上記の例でボタンをクリックすると、`custom-event`イベントがディスパッチされ、Livewireコンポーネントのルートまでバブルアップし、そこで`wire:custom-event`がそれをキャッチして指定したアクションを呼び出します。

アプリケーションの他の場所でディスパッチしたイベントをリッスンする場合は、代わりにイベントが`window`オブジェクトまでバブルアップするのを待って、そこでリッスンする必要があります。幸いなことに、Livewireでは任意のイベントリスナに単純な`.window`修飾子を追加できるため、これを簡単に実現できます。

```blade
<div wire:custom-event.window="...">
    <!-- … -->
</div>

<!-- コンポーネントの外部のページのどこかでディスパッチする -->
<button x-on:click="$dispatch('custom-event')">...</button>
```

### フォームの送信中に入力を無効にする

以前に説明した、`CreatePost`の例を考えてみましょう。

```blade
<form wire:submit="save">
    <input wire:model="title">

    <textarea wire:model="content"></textarea>

    <button type="submit">Save</button>
</form>
```

ユーザーが"Save"をクリックすると、ネットワークリクエストをサーバに送信し、Livewireコンポーネントの`save()`アクションを呼び出します。

ただし、ユーザーが低速なインターネット接続でこのフォームに入力しているとしましょう。ユーザーは"Save"をクリックしますが、ネットワークリクエストに通常より時間がかかるため、最初は何も起こりません。送信に失敗したのではないかと思い、最初のリクエストをまだ処理している間に、もう一度"Save"ボタンをクリックしようとするかもしれません。

この場合、同じアクションに対して２つのリクエストを同時に処理することになります。

このシナリオを防ぐために、Livewireは、`wire:submit`アクションを処理している間、送信ボタンと`<form>`要素内のすべてのフォーム入力を自動的に無効にします。これにより、フォームを誤って２回送信することがなくなります。

低速な接続を使用しているユーザーの混乱をさらに軽減するため、わずかな背景色の変更やSVGアニメーションなど、何らかのローディングインジケーターを表示すると役立つことがあります。

Livewireはページのどこでも、ローディングインジケーターを簡単に表示／非表示する`wire:loading`ディレクティブを提供しています。"Save"ボタンの下にローディングメッセージを表示する`wire:loading`の簡単な使用例を以下に示します。

```blade
<form wire:submit="save">
    <textarea wire:model="content"></textarea>

    <button type="submit">Save</button>

    <span wire:loading>Saving...</span> <!-- [tl! highlight] -->
</form>
```

または、TailwindとLivewireの自動`data-loading`属性を使用して、ローディング状態を直接スタイル設定することもできます。

```blade
<form wire:submit="save">
    <textarea wire:model="content"></textarea>

    <button type="submit" class="data-loading:opacity-50">Save</button>

    <span class="not-data-loading:hidden">Saving...</span>
</form>
```

ほとんどの場合、`data-loading`セレクタを使用する方が`wire:loading`よりもシンプルで柔軟です。[ローディング状態の詳細 →](/docs/4.x/loading-states)

## コンポーネントのリフレッシュ

コンポーネントの単純な「リフレッシュ」をトリガーしたい場合があるでしょう。たとえば、データベース内の何かのステータスを確認するコンポーネントがある場合、表示している結果をリフレッシュできるボタンをユーザーに表示したい場合です。

これは、通常コンポーネントメソッドを参照できる場所ならどこでも、Livewireのシンプルな`$refresh`アクションを使用して実行可能です。

```blade
<button type="button" wire:click="$refresh">...</button>
```

`$refresh`アクションをトリガーすると、Livewireはサーバとのラウンドトリップを行い、メソッドを呼び出すことなくコンポーネントを再レンダリングします。

コンポーネント内の保留中のデータ更新（たとえば、`wire:model`バインディング）は、コンポーネントをリフレッシュするときにサーバ側で適用されることに注意してください。

LivewireコンポーネントでAlpineJSを使用して、コンポーネントのリフレッシュをトリガーすることもできます。

```blade
<button type="button" x-on:click="$wire.$refresh()">...</button>
```

Livewire内でのAlpineの使用方法については、[ドキュメント](/docs/4.x/alpine)を参照してください。
## アクションの確認

データベースから投稿を削除するなど、ユーザーが危険なアクションを実行できるようにする場合、そのアクションを実行するかどうかを確認するために、確認アラートを表示したいでしょう。

Livewireは、`wire:confirm`というシンプルなディレクティブを提供しており、これを簡単にできます。

```blade
<button
    type="button"
    wire:click="delete"
    wire:confirm="Are you sure you want to delete this post?"
>
    Delete post <!-- [tl! highlight:-2,1] -->
</button>
```

`wire:confirm`をLivewireアクションを含む要素に追加すると、ユーザーがそのアクションをトリガーしようとしたとき、指定したメッセージを含む確認ダイアログが表示されます。"OK"を押してアクションを確認するか、"Cancel"を押すか、Escapeキーを押すことができます。

詳細については、[`wire:confirm`のドキュメントページ](/docs/4.x/wire-confirm)を参照してください。
## Alpineからのアクション呼び出し

Livewireは[Alpine](https://alpinejs.dev/)とシームレスに統合しています。実際、内部的にすべてのLivewireコンポーネントは、Alpineコンポーネントでもあります。これは、コンポーネント内でAlpineを最大限に活用して、JavaScriptによるクライアント側のインタラクティブ性を追加できることを意味します。

この組み合わせをさらに強力にするために、LivewireはAlpineにマジック`$wire`オブジェクトを公開します。これはPHPコンポーネントのJavaScript表現として扱うことができます。[`$wire`を介したパブリックプロパティのアクセスと変更](/docs/4.x/properties#accessing-properties-from-javascript)に加えて、アクションを呼び出すこともできます。`$wire`オブジェクトでアクションを呼び出すと、対応するPHPメソッドをバックエンドのLivewireコンポーネントで呼び出します。

```blade
<button x-on:click="$wire.save()">Save Post</button>
```

さらに、より複雑な例を示すと、Alpineの[`x-intersect`](https://alpinejs.dev/plugins/intersect)ユーティリティを使用し、特定の要素がページ上に表示されたときに、Livewireアクション`incrementViewCount()`を起動できます。

```blade
<div x-intersect="$wire.incrementViewCount()">...</div>
```

### パラメータの受け渡し

`$wire`メソッドへ渡すパラメータはすべて、PHPクラスメソッドにも渡します。たとえば、次のLivewireアクションを考えてみましょう。

```php
public function addTodo($todo)
{
    $this->todos[] = $todo;
}
```

コンポーネントのBladeテンプレート内で、Alpineを介してこのアクションを呼び出し、アクションに渡すパラメータを指定できます。

```blade
<div x-data="{ todo: '' }">
    <input type="text" x-model="todo">

    <button x-on:click="$wire.addTodo(todo)">Add Todo</button>
</div>
```

ユーザーがテキスト入力に「ゴミを捨てる」と入力し、"Add Todo"ボタンを押した場合、`addTodo()`メソッドが起動し、`$todo`パラメータの値は「ゴミを捨てる」になります。

### 戻り値を受け取る

さらに強力な機能として、呼び出した`$wire`アクションは、ネットワークリクエストの処理中にpromiseを返します。サーバの応答を受信すると、promiseはバックエンドアクションが返した値で解決されます。

たとえば、次のアクションを持つLivewireコンポーネントを考えてみましょう。

```php
use App\Models\Post;

public function getPostCount()
{
    return Post::count();
}
```

`$wire`を使用すると、アクションを呼び出し、返ってきた値を解決します。

```blade
<span x-init="$el.innerHTML = await $wire.getPostCount()"></span>
```

この例で、`getPostCount()`メソッドが"10"を返した場合、`<span>`タグの中身も"10"になります。

> [!tip] JavaScriptが利用するアクションには#[Json]属性を使用する
> JavaScriptが主に利用するアクションには、[`#[Json]`属性](/docs/4.x/attribute-json)の使用を検討してください。Promiseの解決/拒否でデータを返し、バリデーションエラーをPromiseの拒否で自動的に処理し、再レンダをスキップしてパフォーマンスを向上させます。

Livewireを使用するとき、Alpineの知識は必須ではありません。しかし、これは非常に強力なツールであり、Alpineを知ることで、Livewireのエクスペリエンスと生産性が向上します。

## JavaScriptアクション

Livewireを使用すると、サーバリクエストを行わず、完全にクライアント側で実行されるJavaScriptアクションを定義できます。これは、以下の２つのシナリオで役立ちます。

1. サーバとの通信を必要としない単純なUI更新を実行する場合
2. サーバリクエストを行う前に、JavaScriptを使用してUIを楽観的に更新する場合

JavaScriptアクションを定義するには、コンポーネントの`<script>`タグ内で`$js()`関数を使用します。

以下は、サーバリクエストを行う前にJavaScriptアクションを使用してUIを楽観的に更新する、投稿をブックマークする例です。JavaScriptアクションは、即座に塗りつぶしたブックマークアイコンを表示し、それからリクエストを行い、そのブックマークをデータベースに永続化します。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    public $bookmarked = false;

    public function mount()
    {
        $this->bookmarked = $this->post->bookmarkedBy(auth()->user());
    }

    public function bookmarkPost()
    {
        $this->post->bookmark(auth()->user());

        $this->bookmarked = $this->post->bookmarkedBy(auth()->user());
    }
};
```

```blade
<div>
    <button wire:click="$js.bookmark" class="flex items-center gap-1">
        {{-- 輪郭だけのブックマークアイコン --}}
        <svg wire:show="!bookmarked" wire:cloak xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-6">
            <path stroke-linecap="round" stroke-linejoin="round" d="M17.593 3.322c1.1.128 1.907 1.077 1.907 2.185V21L12 17.25 4.5 21V5.507c0-1.108.806-2.057 1.907-2.185a48.507 48.507 0 0 1 11.186 0Z" />
        </svg>

        {{-- 塗りつぶしたブックマークアイコン --}}
        <svg wire:show="bookmarked" wire:cloak xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="size-6">
            <path fill-rule="evenodd" d="M6.32 2.577a49.255 49.255 0 0 1 11.36 0c1.497.174 2.57 1.46 2.57 2.93V21a.75.75 0 0 1-1.085.67L12 18.089l-7.165 3.583A.75.75 0 0 1 3.75 21V5.507c0-1.47 1.073-2.756 2.57-2.93Z" clip-rule="evenodd" />
        </svg>
    </button>
</div>

<script>
    this.$js.bookmark = () => {
        $wire.bookmarked = !$wire.bookmarked

        $wire.bookmarkPost()
    }
</script>
```

ユーザーがハートボタンをクリックすると、以下のシーケンスが発生します。

1. "bookmark" JavaScriptアクションを起動します
2. ハートアイコンは、クライアント側で`$wire.bookmarked`を切り替えることで、すぐに更新されます
3. `bookmarkPost()`メソッドを呼び出し、変更をデータベースへ保存します

これにより、ブックマークの状態が適切に保持されることを保証しつつ、即時に視覚的なフィードバックを提供します。

> [!warning] クラスベースのコンポーネントには@@scriptラッパーが必要です
> 上記の例は素の`<script>`タグを使用しており、単一ファイルおよび複数ファイルのコンポーネントで動作します。クラスベースのコンポーネントを使用している場合は、scriptタグを`@@script`ディレクティブで囲む必要があります。
> ```blade
> @@script
> <script>
>     this.$js.bookmark = () => { /* ... */ }
> </script>
> @@endscript
> ```
> これにより、JavaScriptをコンポーネントに適切にスコープできます。

### Alpineからの呼び出し

`$wire`オブジェクトを使用し、JavaScriptアクションをAlpineから直接呼び出しできます。たとえば、`$wire`オブジェクトを使用して、"bookmark" JavaScriptアクションを呼び出してみましょう。

```blade
<button x-on:click="$wire.$js.bookmark()">Bookmark</button>
```

### PHPからの呼び出し

JavaScriptアクションは、PHPから`js()`メソッドを使用して呼び出すこともできます。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Component;

new class extends Component {
    public $title = '';

    public function save()
    {
        // …

        $this->js('onPostSaved'); // [tl! highlight]
    }
};
```

```blade
<div>
    <!-- … -->

    <button wire:click="save">Save</button>
</div>

<script>
    this.$js.onPostSaved = () => {
        alert('Your post has been saved successfully!')
    }
</script>
```

この例では、`save()`アクションが完了すると、`postSaved` JavaScriptアクションを実行し、アラートダイアログを起動します。

## マジックアクション

Livewireでは、カスタムメソッドを定義しなくても、コンポーネントで一般的なタスクを実行できる一連の「マジック」アクションを用意しています。これらのマジックアクションは、Bladeテンプレートで定義したイベントリスナ内で使用できます。

### `$parent`

`$parent`マジック変数は、子コンポーネントから親コンポーネントのプロパティにアクセスし、親コンポーネントのアクションを呼び出せるようにします。

```blade
<button wire:click="$parent.removePost({{ $post->id }})">Remove</button>
```

上記の例で、親コンポーネントが`removePost()`アクションを持っている場合、子コンポーネントは`$parent.removePost()`を使用して、Bladeテンプレートから直接呼び出し可能です。

### `$set`

`$set`マジックアクションを使用すると、LivewireコンポーネントのプロパティをBlade テンプレートから直接更新できます。`$set`を使用するには、更新するプロパティと新しい値を引数に指定します。

```blade
<button wire:click="$set('query', '')">Reset Search</button>
```

この例では、ボタンをクリックすると、コンポーネント内の `$query`プロパティを`''`へ設定するネットワークリクエストをディスパッチします。

### `$refresh`

`$refresh`アクションは、Livewireコンポーネントの再レンダをトリガーします。これは、プロパティ値を変更せずにコンポーネントのビューを更新する場合に役立ちます。

```blade
<button wire:click="$refresh">Refresh</button>
```

ボタンをクリックすると、コンポーネントが再レンダされ、ビューの最新の変更を確認できます。

### `$toggle`

`$toggle`アクションは、Livewireコンポーネント内の booleanプロパティの値を切り替えるために使用します。

```blade
<button wire:click="$toggle('sortAsc')">
    Sort {{ $sortAsc ? 'Descending' : 'Ascending' }}
</button>
```

この例でボタンをクリックすると、コンポーネント内の`$sortAsc`プロパティが、`true`と`false`の間で切り替わります。

### `$dispatch`

`$dispatch`アクションを使用すると、Livewireイベントをブラウザで直接ディスパッチできます。以下は、クリックすると`post-deleted`イベントをディスパッチするボタンの例です。

```blade
<button type="submit" wire:click="$dispatch('post-deleted')">Delete Post</button>
```

### `$event`

`$event`アクションは、`wire:click`などのイベントリスナ内で使用します。このアクションを使用すると、実際にトリガーしたJavaScriptイベントへアクセスでき、トリガー要素やその他の関連情報を参照できます。

```blade
<input type="text" wire:keydown.enter="search($event.target.value)">
```

上記の入力欄でユーザーが入力中にEnterキーを押すと、その入力内容を`search()`アクションのパラメータとして渡します。

> マジックアクションの詳細については、[JavaScriptリファレンス](/docs/4.x/javascript#the-wire-object-1)を参照してください。

### Alpineからのマジックアクション使用

`$wire`オブジェクトを使用して、Alpineからマジックアクションを呼び出すこともできます。たとえば、`$wire`オブジェクトを使用して、`$refresh`マジックアクションを呼び出します。

```blade
<button x-on:click="$wire.$refresh()">Refresh</button>
```

## 再レンダリングのスキップ

コンポーネントの中には、呼び出してもレンダ済みのBladeテンプレートを変更するような副作用を持たないアクションが存在することがあります。その場合は、アクションメソッドの上に`#[Renderless]`属性を追加することにより、Livewireのライフサイクルの`render`部分をスキップできます。

例を示します。以下の`ShowPost`コンポーネントは、ユーザーがポストの一番下までスクロールしたときに、「表示回数(view count)」をログします。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Attributes\Renderless;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    public function mount(Post $post)
    {
        $this->post = $post;
    }

    #[Renderless] // [tl! highlight]
    public function incrementViewCount()
    {
        $this->post->incrementViewCount();
    }
};
```

```blade
<div>
    <h1>{{ $post->title }}</h1>
    <p>{{ $post->content }}</p>

    <div wire:intersect="incrementViewCount"></div>
</div>
```

上記の例では、要素がビューポートに入ったときに`wire:intersect`を使用してアクションを呼び出しています（通常はユーザーがページの下の方にある要素までスクロールしたかを検出するために使用します）。

ご覧のとおり、ユーザーがポストの一番下までスクロールすると、`incrementViewCount()`を呼び出します。`#[Renderless]`がアクションに追加されているため、表示回数を記録しますが、テンプレートを再レンダせず、ページのどの部分も影響を受けません。

メソッド属性を利用しない場合、またはレンダリングを条件付きでスキップする必要がある場合は、コンポーネントアクションで`skipRender()`メソッドを呼び出してください。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    public function mount(Post $post)
    {
        $this->post = $post;
    }

    public function incrementViewCount()
    {
        $this->post->incrementViewCount();

        $this->skipRender(); // [tl! highlight]
    }
};
```

要素から直接レンダをスキップするには、`.renderless`修飾子を使用することもできます。

```blade
<button type="button" wire:click.renderless="incrementViewCount">
```

## asyncによる並列実行

デフォルトでは、Livewireは同じコンポーネント内のアクションを直列化して、予測可能な状態更新を確保します。1つのアクションが実行中の場合、後続のアクションはキューに入り、完了を待ちます。これにより競合状態を防ぎ、コンポーネントの状態を一貫して保ちますが、待機せずにすぐにアクションを実行したい場合もあります。直列ではなく並列に実行したいときです。

`#[Async]`属性と`wire:click.async`修飾子は、Livewireに通常のリクエストキューをバイパスしてアクションを並行実行するよう指示します。

### async修飾子を使用する

イベントリスナに`.async`修飾子を追加すると、任意のアクションをasyncにできます。

```blade
<button wire:click.async="logActivity">Track Event</button>
```

このボタンをクリックすると、`logActivity`アクションは、他のリクエストが実行中であっても即座に実行されます。後続のリクエストをブロックせず、他のリクエストもこれをブロックしません。

### Async属性を使用する

または、`#[Async]`属性を使用してメソッドをasyncとしてマークできます。これにより、呼び出し元の場所に関係なく、アクションがasyncになります。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Attributes\Async;
use Livewire\Component;

new class extends Component {
    public Post $post;

    #[Async]
    public function logActivity()
    {
        Activity::log('post-viewed', $this->post);
    }

    // …
};
```

```blade
<div wire:intersect="logActivity">
    <!-- … -->
</div>
```

この例では、要素がビューポートに入ると、他の実行中のリクエストをブロックせずに`logActivity()`を非同期で呼び出します。

### 非同期アクションを使用するタイミング

非同期アクションは、結果がページに表示される内容に影響しない、投げっぱなしの操作に便利です。一般的なユースケースには次のものがあります。

- **分析とログ：** ユーザーの行動、ページビュー、インタラクションの追跡
- **バックグラウンド操作：** ジョブのトリガー、通知の送信、外部サービスの更新
- **JavaScriptのみの結果：** 純粋にJavaScriptが消費するデータを`await $wire.getData()`でフェッチする

ユーザーが外部リンクをクリックしたときに追跡する例を次に示します。

```php
<?php

use Livewire\Attributes\Async;
use Livewire\Component;

new class extends Component {
    public $url;

    #[Async]
    public function trackClick()
    {
        Analytics::track('external-link-clicked', [
            'url' => $this->url,
            'user_id' => auth()->id(),
        ]);
    }

    // …
};
```

```blade
<a href="{{ $url }}" target="_blank" wire:click.async="trackClick">
    Visit External Site
</a>
```

追跡は非同期で行うため、ユーザーのクリックがネットワークリクエストによって遅延することはありません。

### 非同期アクションを使用すべきでない場合

> [!warning] 非同期アクションと状態変更を混在させない
> **UIに反映されているコンポーネントの状態を変更する場合は、非同期アクションを絶対に使用しないでください。** 非同期アクションは並行して実行されるため、複数の同時リクエスト間でコンポーネントの状態が異なってしまう、予測できない競合状態が発生する可能性があります。

次の危険な例を考えてみましょう。

```php
// 警告: このスニペットは、やってはいけないことを示しています...

<?php // resources/views/components/⚡counter.blade.php

use Livewire\Attributes\Async;
use Livewire\Component;

new class extends Component {
    public $count = 0;

    #[Async] // これはしないでください
    public function increment()
    {
        $this->count++; // State mutation in an async action
    }

    // …
};
```

ユーザーがインクリメントボタンを素早くクリックすると、複数のasyncリクエストが同時に発火します。各リクエストは同じ初期の`$count`値から開始するため、更新が失われます。5回クリックしても、カウンタが1しか増えない場合があります。

**経験則：** 純粋な副作用のみを実行するアクションにのみasyncを使用してください。つまり、コンポーネントのビューに影響するプロパティを変更しない操作です。

### JavaScript向けのデータをフェッチする

もう1つの有効なユースケースは、コンポーネントのレンダ状態に影響せず、JavaScriptだけが消費するデータをサーバからフェッチすることです。

```php
<?php

use Livewire\Attributes\Async;
use Livewire\Component;

new class extends Component {
    #[Async]
    public function fetchSuggestions($query)
    {
        return Post::where('title', 'like', "%{$query}%")
            ->limit(5)
            ->pluck('title');
    }

    // …
};
```

```blade
<div x-data="{ suggestions: [] }">
    <input
        type="text"
        x-on:input.debounce="suggestions = await $wire.fetchSuggestions($event.target.value)"
    >

    <template x-for="suggestion in suggestions">
        <div x-text="suggestion"></div>
    </template>
</div>
```

suggestionsをAlpineの`suggestions`データにのみ保存し、Livewireのコンポーネント状態には決して保存しないため、非同期でフェッチしても安全です。

## スクロール位置の保持

コンテンツを更新すると、ブラウザが別のスクロール位置にジャンプすることがあります。`.preserve-scroll`修飾子は、更新中に現在のスクロール位置を保持します。

```blade
<button wire:click.preserve-scroll="loadMore">Load More</button>

<select wire:model.live.preserve-scroll="category">...</select>
```

これは、無限スクロール、フィルタ、ページがジャンプしてほしくない動的なコンテンツ更新に便利です。

## セキュリティ上の懸念

Livewireコンポーネントのパブリックメソッドは、それを呼び出す`wire:click`ハンドラを関連付けていなくても、クライアント側から呼び出すことができることに注意してください。このようなシナリオでは、ユーザーはブラウザの開発者ツールからアクションをトリガーすることもできます。

以下に、Livewire コンポーネントで見落としがちな脆弱性の３例を示します。それぞれ、最初に脆弱なコンポーネントを示し、その後に安全なコンポーネントを示します。練習として、解決策を見る前に、最初の例で脆弱性を見つけてみてください。

脆弱性の特定が難しく、自分のアプリケーションを安全に保つ能力について心配になる場合は、これらの脆弱性はすべて、リクエストとコントローラを使用する標準的なWebアプリケーションにも当てはまることを忘れないでください。コンポーネントメソッドをコントローラメソッドのプロキシとして、そのパラメーターをリクエスト入力のプロキシとして使用する場合は、既存のアプリケーションセキュリティの知識をLivewireコードへ適用できるはずです。

### アクションパラメータを常に認可する

コントローラのリクエスト入力と同様に、アクションパラメータは任意のユーザー入力であるため、認可することが不可欠です。

以下は、ユーザーが自分のポストをすべて１つのページで表示できる`ShowPosts`コンポーネントです。ポストの"Delete"ボタンの１つを使用し、好きなポストを削除できます。

以下は、コンポーネントの脆弱なバージョンです。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Auth::user()->posts;
    }

    public function delete($id)
    {
        $post = Post::find($id);

        $post->delete();
    }
};
```

```blade
<div>
    @foreach ($this->posts as $post)
        <div wire:key="{{ $post->id }}">
            <h1>{{ $post->title }}</h1>
            <span>{{ $post->content }}</span>

            <button wire:click="delete({{ $post->id }})">Delete</button>
        </div>
    @endforeach
</div>
```

悪意のあるユーザーは、`delete()`をJavaScriptコンソールから直接呼び出し、アクションに好きなパラメーターを渡すことができることに注意してください。つまり、自分のポストの１つを表示しているユーザーは、所有していないポストのIDを`delete()`へ渡すことで、別のユーザーの投稿を削除できます。

これを防ぐには、削除しようとしているポストをユーザーが所有していることを認可する必要があります。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Auth::user()->posts;
    }

    public function delete($id)
    {
        $post = Post::find($id);

        $this->authorize('delete', $post); // [tl! highlight]

        $post->delete();
    }
};
```

### 常にサーバ側で認可する

標準的な Laravelコントローラと同様に、UIでアクションを呼び出すための手段がない場合でも、Livewireアクションはどのユーザーでも呼び出すことができます。

以下の`BrowsePosts`コンポーネントについて考えてみましょう。ここでは、どのユーザーでもアプリケーション内のすべてのポストを表示できますが、管理者だけがポストを削除できます。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Auth::user()->posts;
    }

    public function deletePost($id)
    {
        $post = Post::find($id);

        $post->delete();
    }
};
```

```blade
<div>
    @foreach ($this->posts as $post)
        <div wire:key="{{ $post->id }}">
            <h1>{{ $post->title }}</h1>
            <span>{{ $post->content }}</span>

            @if (Auth::user()->isAdmin())
                <button wire:click="deletePost({{ $post->id }})">Delete</button>
            @endif
        </div>
    @endforeach
</div>
```

ご覧のとおり、"Delete"ボタンを表示できるのは管理者だけです。ただし、どのユーザーでも、ブラウザの開発者ツールからコンポーネントの`deletePost()`を呼び出せます。

この脆弱性を修正するには、次のようにサーバ上でアクションを認可する必要があります。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Auth::user()->posts;
    }

    public function deletePost($id)
    {
        if (! Auth::user()->isAdmin) { // [tl! highlight:2]
            abort(403);
        }

        $post = Post::find($id);

        $post->delete();
    }
};
```

この変更により、このコンポーネントからポストを削除できるのは管理者のみとなります。

### 危険なメソッドは`protected`か`private`に保つ

Livewireコンポーネント内のすべての`public`メソッドは、クライアントから呼び出し可能です。`wire:click`ハンドラ内で参照していないメソッドも同様です。クライアント側から呼び出せることを意図していないメソッドをユーザーが呼び出すのを防ぐために、それらのメソッドを`protected`または`private`としてマークする必要があります。そうすることにより、機密性の高いメソッドの可視性をコンポーネントのクラスとそのサブクラスに制限し、クライアント側から呼び出せないようにできます。

先ほど説明した`BrowsePosts`の例を考えてみましょう。この例では、ユーザーはアプリケーション内のすべての投稿を閲覧できますが、管理者のみが投稿を削除できます。[サーバ側で常に認可する](/docs/4.x/actions#always-authorize-server-side)セクションでは、サーバ側の認可を追加してアクションを安全にしました。次に、コードを簡潔にするために行うかもしれないように、実際の投稿削除を専用メソッドにリファクタリングしたと想像してください。

```php
// 警告: このスニペットは、やってはいけないことを示しています...
<?php // resources/views/components/post/⚡index.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Auth::user()->posts;
    }

    public function deletePost($id)
    {
        if (! Auth::user()->isAdmin) {
            abort(403);
        }

        $this->delete($id); // [tl! highlight]
    }

    public function delete($postId)  // [tl! highlight:5]
    {
        $post = Post::find($postId);

        $post->delete();
    }
};
```

```blade
<div>
    @foreach ($posts as $post)
        <div wire:key="{{ $post->id }}">
            <h1>{{ $post->title }}</h1>
            <span>{{ $post->content }}</span>

            <button wire:click="deletePost({{ $post->id }})">Delete</button>
        </div>
    @endforeach
</div>
```

ご覧のとおり、ポスト削除ロジックを`delete()`という専用のメソッドへリファクタリングしました。このメソッドをテンプレート内のどこからも参照していませんが、ユーザーがその存在を知っていれば、`public`であるため、ブラウザの開発者ツールから呼び出せます。

これを修正するには、メソッドを`protected`または`private`としてマークします。メソッドを`protected`または`private`としてマークすると、ユーザーがそれを呼び出そうとした場合、Livewireがエラーを投げます。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Computed]
    public function posts()
    {
        return Auth::user()->posts;
    }

    public function deletePost($id)
    {
        if (! Auth::user()->isAdmin) {
            abort(403);
        }

        $this->delete($id);
    }

    protected function delete($postId) // [tl! highlight]
    {
        $post = Post::find($postId);

        $post->delete();
    }
};
```

<!--
## ミドルウェアを適用する

デフォルトでは、Livewireは、初回ページロードのリクエストで適用した認証および認可関連のミドルウェアを、後続のリクエストにも再適用します。

たとえば、`auth`ミドルウェアを割り当てたルート内でコンポーネントをロードし、ユーザーのセッションが切れたとします。ユーザーが別のアクションをトリガーすると、Livewireが`auth`ミドルウェアを再適用し、ユーザーはエラーを受け取ります。

特定のアクションに適用したい特定のミドルウェアがある場合は、`#[Middleware]`属性を使用して適用します。たとえば、投稿を作成するアクションに`LogPostCreation`ミドルウェアを適用します。

```php
<?php

namespace App\Livewire;

use App\Http\Middleware\LogPostCreation;
use Livewire\Component;

class CreatePost extends Component
{
    public $title;

    public $content;

    #[Middleware(LogPostCreation::class)] // [tl! highlight]
    public function save()
    {
        // Create the post...
    }

    // …
}
```

これで、Livewireは`LogPostCreation`ミドルウェアを`createPost`アクションにのみ適用し、ユーザーが新しい投稿を作成したときにのみアクティビティをログに記録します。

-->

## 関連項目

- **[イベント](/docs/4.x/events)** — イベントを使用してコンポーネント間で通信する
- **[フォーム](/docs/4.x/forms)** — アクションでフォーム送信を処理する
- **[ローディング状態](/docs/4.x/loading-states)** — アクションの処理中にフィードバックを表示する
- **[wire:click](/docs/4.x/wire-click)** — ボタンのクリックでアクションをトリガーする
- **[バリデーション](/docs/4.x/validation)** — アクションを処理する前にデータを検証する
