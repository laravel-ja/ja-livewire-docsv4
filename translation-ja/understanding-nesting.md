
他の多くのコンポーネントベースのフレームワークと同様に、Livewireコンポーネントはネスト可能です。つまり、1つのコンポーネントがその中に複数のコンポーネントをレンダリングできます。

ただし、Livewireはネストシステムを他のフレームワークとは異なる方法で構築しているため、注意しておくべきいくつかの影響と制約があります。

> [!tip] まずハイドレートを理解する
> Livewireのネストシステムについて詳しく学ぶ前に、Livewireがコンポーネントをどのようにハイドレートするかを完全に理解することが役立ちます。詳細については、[ハイドレーションのドキュメント](/docs/4.x/hydration)を参照してください。

## すべてのコンポーネントはアイランドである {#every-component-is-an-island}

Livewireでは、ページ上のすべてのコンポーネントがその状態を追跡し、他のコンポーネントとは独立して更新を行います。

たとえば、次の`Posts`とネストした`ShowPost`コンポーネントを考えてみましょう。

```php
<?php

namespace App\Livewire;

use Illuminate\Support\Facades\Auth;
use Livewire\Component;

class Posts extends Component
{
    public $postLimit = 2;

    public function render()
    {
        return view('livewire.posts', [
            'posts' => Auth::user()->posts()
                ->limit($this->postLimit)->get(),
        ]);
    }
}
```

```blade
<div>
    Post Limit: <input type="number" wire:model.live="postLimit">

    @foreach ($posts as $post)
        <livewire:show-post :$post :wire:key="$post->id">
    @endforeach
</div>
```

```php
<?php

namespace App\Livewire;

use Illuminate\Support\Facades\Auth;
use Livewire\Component;
use App\Models\Post;

class ShowPost extends Component
{
    public Post $post;

    public function render()
    {
        return view('livewire.show-post');
    }
}
```

```blade
<div>
    <h1>{{ $post->title }}</h1>

    <p>{{ $post->content }}</p>

    <button wire:click="$refresh">Refresh post</button>
</div>
```

初期ページロード時のコンポーネントツリー全体のHTMLは次のようになります。

```html
<div wire:id="123" wire:snapshot="...">
    Post Limit: <input type="number" wire:model.live="postLimit">

    <div wire:id="456" wire:snapshot="...">
        <h1>The first post</h1>

        <p>Post content</p>

        <button wire:click="$refresh">Refresh post</button>
    </div>

    <div wire:id="789" wire:snapshot="...">
        <h1>The second post</h1>

        <p>Post content</p>

        <button wire:click="$refresh">Refresh post</button>
    </div>
</div>
```

親コンポーネントには、レンダリング済みのテンプレートと、その中にネストしたすべてのコンポーネントのレンダリング済みのテンプレートが含まれていることに注意してください。

各コンポーネントは独立しているため、それぞれが独自のIDとスナップショット（`wire:id`と`wire:snapshot`）をHTMLに埋め込んでおり、LivewireのJavaScriptコアが抽出して追跡できるようになっています。

いくつかの異なる更新シナリオを検討して、Livewireが異なるレベルのネストをどのように処理するかを確認しましょう。

### 子の更新

子`show-post`コンポーネントのいずれかで「Refresh post」ボタンをクリックすると、次のものをサーバに送信します。

```js
{
    memo: { name: 'show-post', id: '456' },

    state: { ... },
}
```

サーバが返送するHTMLは次のとおりです。

```html
<div wire:id="456">
    <h1>The first post</h1>

    <p>Post content</p>

    <button wire:click="$refresh">Refresh post</button>
</div>
```

ここで重要なことは、子コンポーネントで更新をトリガーした場合、そのコンポーネントのデータのみをサーバに送信し、そのコンポーネントのみを再レンダリングすることです。

次に、あまり直感的ではないシナリオとして、親コンポーネントの更新を見てみましょう。

### 親の更新

確認のため、親`Posts`コンポーネントのBladeテンプレートを次に示します。

```blade
<div>
    Post Limit: <input type="number" wire:model.live="postLimit">

    @foreach ($posts as $post)
        <livewire:show-post :$post :wire:key="$post->id">
    @endforeach
</div>
```

ユーザーが「Post Limit」の値を`2`から`1`に変更すると、親でのみ更新が発生します。

リクエストペイロードの例を次に示します。

```js
{
    updates: { postLimit: 1 },

    snapshot: {
        memo: { name: 'posts', id: '123' },

        state: { postLimit: 2, ... },
    },
}
```

ご覧のとおり、親`Posts`コンポーネントのスナップショットのみをサーバに送信します。

重要な質問は、「親コンポーネントが再レンダリングし、子`show-post`コンポーネントに遭遇したときに何が起こるのか？リクエストペイロードにスナップショットを含めていない場合、どのように子を再レンダリングするのか？」ということです。

答えは「再レンダリングしない」です。

Livewireが`Posts`コンポーネントをレンダリングすると、遭遇したすべての子コンポーネントのプレースホルダーをレンダリングします。

上記の更新後の`Posts`コンポーネントのレンダリング済みのHTMLの例を次に示します。

```html
<div wire:id="123">
    Post Limit: <input type="number" wire:model.live="postLimit">

    <div wire:id="456"></div>
</div>
```

`postLimit`を`1`に更新したため、1つの子のみがレンダリングされていることがわかります。ただし、完全な子コンポーネントの代わりに、一致する`wire:id`属性を持つ空の`<div></div>`のみがあることにも気づくでしょう。

フロントエンドがこのHTMLを受信すると、Livewireはこのコンポーネントの古いHTMLをこの新しいHTMLにモーフしますが、子コンポーネントのプレースホルダーは適切にスキップします。

その結果、モーフィング後、親`Posts`コンポーネントの最終的なDOMコンテンツは次のようになります。

```html
<div wire:id="123">
    Post Limit: <input type="number" wire:model.live="postLimit">

    <div wire:id="456">
        <h1>The first post</h1>

        <p>Post content</p>

        <button wire:click="$refresh">Refresh post</button>
    </div>
</div>
```

## パフォーマンスへの影響

Livewireの独立したコンポーネントアーキテクチャは、アプリケーションにプラスとマイナスの両方の影響を与える可能性があります。

このアーキテクチャの利点は、アプリケーションの負荷の高い部分を分離できることです。たとえば、遅いデータベースクエリを独自の独立したコンポーネントに隔離でき、そのパフォーマンスのオーバーヘッドはページの残りの部分に影響を与えません。

ただし、このアプローチの最大の欠点は、コンポーネントが完全に分離しているため、コンポーネント間の通信/依存関係がより困難になることです。

たとえば、上記の親 `Posts` コンポーネントからネストした `ShowPost` コンポーネントにプロパティを渡した場合、それは「リアクティブ」ではありません。各コンポーネントは独立しているため、`ShowPost` に渡しているプロパティの値を親コンポーネントへのリクエストが変更しても、`ShowPost` 内で更新されません。

Livewireはこれらのハードルの多くを克服し、[リアクティブプロパティ](/docs/4.x/nesting#reactive-props)、[Modelableコンポーネント](/docs/4.x/nesting#binding-to-child-data-using-wiremodel)、[`$parent` オブジェクト](/docs/4.x/nesting#directly-accessing-the-parent-from-the-child)など、このようなシナリオ向けの専用APIを提供しています。

ネストしたLivewireコンポーネントの動作方法に関するこの知識があれば、アプリケーション内でコンポーネントをいつ、どのようにネストするかについて、より適切な判断を行えるようになります。
