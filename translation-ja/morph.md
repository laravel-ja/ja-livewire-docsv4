
LivewireコンポーネントはブラウザのDOMを、私たちが「モーフィング」と呼ぶインテリジェントな方法で更新します。*morph*という用語は、*replace*のような単語とは対照的です。

コンポーネントを更新するたびに、コンポーネントのHTMLを新しくレンダリングしたHTMLで*置き換える*のではなく、Livewireは現在のHTMLと新しいHTMLを動的に比較し、違いを特定し、変更が必要な箇所のみHTMLをピンポイントで変更します。

これにより、コンポーネント上の既存の、変更されていない要素を保持できるというメリットがあります。たとえば、イベントリスナ、フォーカス状態、およびフォーム入力値はすべて、Livewireの更新間で保持されます。もちろん、モーフィングは、更新のたびに新しいDOMをワイプして再レンダリングするよりも、パフォーマンスが向上します。

## モーフィングの仕組み

LivewireがLivewireリクエスト間でどの要素を更新するかを判断する方法を理解するために、次の単純な`Todos`コンポーネントを考えてみましょう。

```php
class Todos extends Component
{
    public $todo = '';

    public $todos = [
        'first',
        'second',
    ];

    public function add()
    {
        $this->todos[] = $this->todo;
    }
}
```

```blade
<form wire:submit="add">
    <ul>
        @foreach ($todos as $item)
            <li wire:key="{{ $loop->index }}">{{ $item }}</li>
        @endforeach
    </ul>

    <input wire:model="todo">
</form>
```

このコンポーネントの最初のレンダリングでは、次のHTMLを出力します。

```html
<form wire:submit="add">
    <ul>
        <li>first</li>

        <li>second</li>
    </ul>

    <input wire:model="todo">
</form>
```

ここで、入力フィールドに「third」と入力して`[Enter]`キーを押したと想像してください。新しくレンダリングしたHTMLは次のようになります。

```html
<form wire:submit="add">
    <ul>
        <li>first</li>

        <li>second</li>

        <li>third</li> <!-- [tl! add] -->
    </ul>

    <input wire:model="todo">
</form>
```

Livewireがコンポーネントの更新を処理するとき、元のDOMを新しくレンダリングしたHTMLに*モーフィング*します。次の視覚化は、その仕組みを直感的に理解できるようにするはずです。

<div style="padding:56.25% 0 0 0;position:relative;"><iframe src="https://player.vimeo.com/video/844600772?badge=0&amp;autopause=0&amp;player_id=0&amp;app_id=58479" frameborder="0" allow="autoplay; fullscreen; picture-in-picture" allowfullscreen style="position:absolute;top:0;left:0;width:100%;height:100%;" title="morph_basic"></iframe></div><script src="https://player.vimeo.com/api/player.js"></script>

ご覧のとおり、Livewireは両方のHTMLツリーを同時にたどります。両方のツリー内の各要素に遭遇すると、それらを比較して変更・追加・削除がないかを確認し、検出した場合は適切な変更をピンポイントで行います。

## モーフィングの欠点

以下は、モーフィングアルゴリズムがHTMLツリーの変更を正しく識別できず、アプリケーションで問題を引き起こすシナリオです。

### 中間要素の挿入

架空の`CreatePost`コンポーネントの次のLivewire Bladeテンプレートを検討してください。

```blade
<form wire:submit="save">
    <div>
        <input wire:model="title">
    </div>

    @if ($errors->has('title'))
        <div>{{ $errors->first('title') }}</div>
    @endif

    <div>
        <button>Save</button>
    </div>
</form>
```

ユーザーがフォームを送信しようとしたが、検証エラーに遭遇した場合、次の問題が発生します。

<div style="padding:56.25% 0 0 0;position:relative;"><iframe src="https://player.vimeo.com/video/844600840?badge=0&amp;autopause=0&amp;player_id=0&amp;app_id=58479" frameborder="0" allow="autoplay; fullscreen; picture-in-picture" allowfullscreen style="position:absolute;top:0;left:0;width:100%;height:100%;" title="morph_problem"></iframe></div><script src="https://player.vimeo.com/api/player.js"></script>

ご覧のとおり、Livewireがエラーメッセージの新しい`<div>`を検出したとき、既存の`<div>`をその場で変更するか、新しい`<div>`を途中に挿入するかを判断できません。

何が起きているかをより明確に言い直すと、次のようになります。

* Livewireは両方のツリーの最初の`<div>`を検出します。それらは同じなので、続行します。
* Livewireは両方のツリーの2番目の`<div>`を検出し、それらは同じ`<div>`で、片方の内容が変わっただけだと考えます。そのため、エラーメッセージを新しい要素として挿入する代わりに、`<button>`をエラーメッセージに変更します。
* Livewireは、前の要素を誤って変更した後、比較の終わりに追加の要素があることに気付きます。次に、その要素を作成し、前の要素の後に追加します。
* したがって、本来は単に移動するはずだった要素を破棄してから再作成します。

このシナリオは、ほぼすべてのモーフィング関連のバグの根本原因となっています。

これらのバグによる具体的な影響をいくつか示します。
* イベントリスナと要素の状態は、更新間で失われます
* イベントリスナと状態は、誤った要素に配置されます
* Livewireコンポーネント全体は、Livewireコンポーネントも単にDOMツリー内の要素であるため、リセットまたは複製できます
* Alpineコンポーネントと状態は、失われたり、誤って配置されたりする可能性があります

幸いなことに、Livewireはこれらの問題を軽減するために、次のアプローチを講じてきました。

### 内部ルックアヘッド

Livewireには、要素を変更する前に、後続の要素とそのコンテンツをチェックするモーフィングアルゴリズムの追加の手順があります。

これにより、多くの場合、上記のシナリオが発生しなくなります。

以下は、動作中の「ルックアヘッド」アルゴリズムの視覚化です。

<div style="padding:56.25% 0 0 0;position:relative;"><iframe src="https://player.vimeo.com/video/844600800?badge=0&amp;autopause=0&amp;player_id=0&amp;app_id=58479" frameborder="0" allow="autoplay; fullscreen; picture-in-picture" allowfullscreen style="position:absolute;top:0;left:0;width:100%;height:100%;" title="morph_lookahead"></iframe></div><script src="https://player.vimeo.com/api/player.js"></script>

### モーフマーカーの挿入

バックエンドでは、LivewireはBladeテンプレート内の条件を自動的に検出し、LivewireのJavaScriptがモーフィング時にガイドとして使えるHTMLコメントマーカーでそれらをラップします。

以下は、先ほどのBladeテンプレートにLivewireが挿入したマーカーを付けた例です。

```blade
<form wire:submit="save">
    <div>
        <input wire:model="title">
    </div>

    <!--[if BLOCK]><![endif]--> <!-- [tl! highlight] -->
    @if ($errors->has('title'))
        <div>Error: {{ $errors->first('title') }}</div>
    @endif
    <!--[if ENDBLOCK]><![endif]--> <!-- [tl! highlight] -->

    <div>
        <button>Save</button>
    </div>
</form>
```

これらのマーカーをテンプレートに挿入すると、Livewireは変更と追加の違いをより簡単に検出できます。

この機能はLivewireアプリケーションにとって非常に有益ですが、正規表現を介してテンプレートを解析する必要があるため、条件を適切に検出できない場合があります。この機能がアプリケーションにとって役立つよりもむしろ妨げになっている場合は、アプリケーションの`config/livewire.php`ファイルで次の設定を行うことで無効にできます。

```php
'inject_morph_markers' => false,
```

#### 条件のラッピング

上記の2つのソリューションで状況をカバーできない場合、モーフィングの問題を回避する最も信頼性の高い方法は、条件とループを常に存在する専用の要素で囲むことです。

たとえば、以下は上記のBladeテンプレートを、ラップする`<div>`要素で書き換えたものです。

```blade
<form wire:submit="save">
    <div>
        <input wire:model="title">
    </div>

    <div> <!-- [tl! highlight] -->
        @if ($errors->has('title'))
            <div>{{ $errors->first('title') }}</div>
        @endif
    </div> <!-- [tl! highlight] -->

    <div>
        <button>Save</button>
    </div>
</form>
```

条件を常に存在する要素で囲んだため、Livewireは2つの異なるHTMLツリーを適切にモーフィングできます。

#### モーフィングのバイパス

要素のモーフィングを完全にバイパスする必要がある場合は、[wire:replace](/docs/4.x/wire-replace)を使用して、既存の要素をモーフィングしようとする代わりに要素のすべての子要素を置き換えるようLivewireに指示できます。

## 関連情報

- **[ハイドレーション](/docs/4.x/hydration)** — Livewireのリクエストライフサイクルを理解する
- **[コンポーネント](/docs/4.x/components)** — コンポーネントのレンダと更新の仕組み
- **[wire:replace](/docs/4.x/wire-replace)** — 特定の要素のモーフィングをバイパスする
