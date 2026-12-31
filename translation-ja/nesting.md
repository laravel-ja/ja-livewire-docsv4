
Livewireでは親コンポーネントの中に、さらにLivewireコンポーネントをネストできます。この機能は、アプリケーション全体で共有するLivewireコンポーネント内で動作を再利用したり、カプセル化したりできるため、非常に強力です。

> [!warning] Livewireコンポーネントが必要ない場合もあります。
> テンプレートの一部をネストしたLivewireコンポーネントへ抽出する前に、自問してください。このコンポーネントのコンテンツは「リアルタイム反映」である必要があるか？もしそうでないなら、代わりに単純な[Bladeコンポーネント](https://laravel.com/docs/blade#components)を作成することをお勧めします。コンポーネントがLivewireの動的な性質から恩恵を受ける場合、または直接的なパフォーマンス上の利点がある場合にのみ、Livewireコンポーネントを作成してください。

> [!tip] 分離した更新にはアイランドを検討する
> 子コンポーネントを別途作成するオーバーヘッドなしで、コンポーネントの特定領域の再レンダを分離したい場合は、代わりに[アイランド](/docs/4.x/islands)の使用を検討してください。アイランドを使用すると、プロップ、イベント、子コンポーネントの通信を管理せずに、単一のコンポーネント内で独立して更新できる領域を作成できます。

ネストしたLivewireコンポーネントのパフォーマンス、使用方法の影響、制約の詳細については、[Livewireコンポーネントのネストに関する詳細な技術的検討](/docs/4.x/understanding-nesting)をご覧ください。

## コンポーネントのネスト

親コンポーネント内にLivewireコンポーネントをネストするには、単に親コンポーネントのBladeビューに含めるだけです。以下は、ネストした `todos` コンポーネントを含む `dashboard` 親コンポーネントの例です。

```php
<?php // resources/views/components/⚡dashboard.blade.php

use Livewire\Component;

new class extends Component {
    //
};
?>

<div>
    <h1>Dashboard</h1>

    <livewire:todos /> <!-- [tl! highlight] -->
</div>
```

このページの初回レンダ時、`dashboard` コンポーネントは `<livewire:todos />` に出会い、その場でレンダします。`dashboard` への後続のネットワークリクエストでは、ネストした `todos` コンポーネントはページ上の独自の独立したコンポーネントになったため、レンダをスキップします。ネストとレンダの背後にある技術的概念の詳細については、[ネストしたコンポーネントが独立している](/docs/4.x/understanding-nesting#every-component-is-an-island)理由に関するドキュメントを参照してください。

コンポーネントをレンダするための構文の詳細については、[コンポーネントのレンダ](/docs/4.x/components#rendering-components)に関するドキュメントを参照してください。

## 子へのプロップの受け渡し

親コンポーネントから子コンポーネントへのデータの受け渡しは簡単です。実際、一般的な[Bladeコンポーネント](https://laravel.com/docs/blade#components)でプロップを渡すのとよく似ています。

たとえば、`$todos` のコレクションを `todo-count` という子コンポーネントに渡す `todos` コンポーネントを見てみましょう。

```php
<?php // resources/views/components/⚡todos.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;

new class extends Component {
    #[Computed]
    public function todos()
    {
        return Auth::user()->todos;
    }
};
?>

<div>
    <livewire:todo-count :todos="$this->todos" />

    <!-- … -->
</div>
```

ご覧のとおり、`$this->todos` を `:todos="$this->todos"` という構文で `todo-count` に渡しています。

`$todos`を子コンポーネントへ渡したので、子コンポーネントの`mount()`メソッドでデータを受け取れます。

```php
<?php // resources/views/components/⚡todo-count.blade.php

use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Todo;

new class extends Component {
    public $todos;

    public function mount($todos)
    {
        $this->todos = $todos;
    }

    #[Computed]
    public function count()
    {
        return $this->todos->count();
    }
};
?>

<div>
    Count: {{ $this->count }}
</div>
```

> [!tip] 短縮形として`mount()`を省略する。
> 上記の例の`mount()`メソッドが冗長な定型コードのように感じる場合は、プロパティ名とパラメータ名が一致する場合に限り、省略できます。
> ```php
> public $todos; // [tl! highlight]
> ```

### 静的プロップの受け渡し

前の例では、Livewireの動的なプロップ構文を使用して、子コンポーネントへプロップを渡しました。これは、次のようなPHP式をサポートします。

```blade
<livewire:todo-count :todos="$todos" />
```

しかし、文字列などの単純な静的値をコンポーネントへ渡したい場合があるでしょう。そのような場合は、ステートメントの先頭からコロンを省略します。

```blade
<livewire:todo-count :todos="$todos" label="Todo Count:" />
```

論理値は、キーのみを指定することでコンポーネントへ提供します。たとえば、値が`true`の`$inline`変数をコンポーネントに渡すには、単にコンポーネントタグに`inline`を配置します。

```blade
<livewire:todo-count :todos="$todos" inline />
```

### 短縮された属性構文

PHP変数をコンポーネントへ渡す場合、変数名とプロップ名が同じであることがよくあります。名前を２回書くのを避けられるように、Livewireでは、変数にコロンを付けるだけで済みます。

```blade
<livewire:todo-count :todos="$todos" /> <!-- [tl! remove] -->

<livewire:todo-count :$todos /> <!-- [tl! add] -->
```

## ループ中の子のレンダ

ループ内で子コンポーネントをレンダする場合は、各繰り返しで一意の`key`値を含める必要があります。

コンポーネントキーは、特にコンポーネントが既にレンダ済みの場合や、複数のコンポーネントをページ上で再配置した場合に、Livewireが後続のレンダで各コンポーネントを追跡する方法です。

子コンポーネントに`key`を設定するには、子コンポーネントに`:key`プロップを指定します。

```blade
<div>
    <h1>Todos</h1>

    @foreach ($todos as $todo)
        <livewire:todo-item :$todo :wire:key="$todo->id" />
    @endforeach
</div>
```

ご覧のとおり、各子コンポーネントには、各`$todo`のIDを一意のキーとしてセットしています。これにより、todoを並べ替えても、キーが一意であり、追跡可能であることを保証します。

> [!warning] キーはオプションではありません。
> VueやAlpineのようなフロントエンドフレームワークを使用したことがある場合は、ループ内のネストした要素にキーを追加することに慣れているでしょう。ただし、これらのフレームワークでは、キーは*必須*ではありません。つまり、アイテムはレンダしますが、並べ替えを正しく追跡できない可能性があります。しかしながら、Livewireはキーに大きく依存しており、キーがないと正しく動作しません。

## リアクティブなプロップ

Livewireを初めて使用する開発者は、プロップがデフォルトで「リアクティブ」であると期待します。言い換えれば、親が子コンポーネントに渡すプロップの値を変更すると、子コンポーネントは自動的に更新されると期待しています。しかし、デフォルトでは、Livewireのプロップはリアクティブではありません。

Livewireを使用する場合、[すべてのコンポーネントは独立しています](/docs/4.x/understanding-nesting#every-component-is-an-island)。これは、親で更新をトリガーしてネットワークリクエストをディスパッチすると、子コンポーネントの状態ではなく、親コンポーネントの状態のみを再レンダのためにサーバへ送信することを意味します。この動作の意図は、サーバとクライアントの間でやり取りするデータ量を最小限に抑え、更新を可能な限り高パフォーマンスにすることです。

ただし、プロップをリアクティブにしたい場合、またはリアクティブにする必要がある場合は、`#[Reactive]`属性パラメータを使用して、この動作を簡単に有効にできます。

たとえば、以下は親 `todos` コンポーネントのテンプレートです。その内部では、`todo-count` コンポーネントをレンダし、現在のtodoのリストを渡しています。

```blade
<div>
    <h1>Todos:</h1>

    <livewire:todo-count :$todos />

    <!-- … -->
</div>
```

では、`todo-count` コンポーネントの `$todos` プロップに `#[Reactive]` を追加してみましょう。これを行うと、親コンポーネント内で追加または削除したtodoは、`todo-count` コンポーネント内の更新を自動的にトリガーします。

```php
<?php // resources/views/components/⚡todo-count.blade.php

use Livewire\Attributes\Reactive;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Todo;

new class extends Component {
    #[Reactive] // [tl! highlight]
    public $todos;

    #[Computed]
    public function count()
    {
        return $this->todos->count();
    }
};
?>

<div>
    Count: {{ $this->count }}
</div>
```

リアクティブなプロパティは非常に強力な機能であり、LivewireをVueやReactのようなフロントエンドコンポーネントライブラリに近づけます。ただし、この機能のパフォーマンスへの影響を理解し、特定のシナリオに適合する場合にのみ`#[Reactive]`を追加することが重要です。

> [!tip] アイランドはリアクティブなプロップの必要性をなくすことができます
> 主に更新を分離するために子コンポーネントを作成し、それらを同期させるために `#[Reactive]` を使用している場合は、代わりに[アイランド](/docs/4.x/islands)の使用を検討してください。アイランドは、リアクティブなプロップや子コンポーネント間の通信を必要とせずに、単一のコンポーネント内で分離した再レンダを提供します。

## `wire:model`を使用した子データの結合

親コンポーネントと子コンポーネント間で状態を共有するためのもう１つの強力なパターンは、Livewireの`Modelable`機能を介して、子コンポーネントで直接`wire:model`を使用することです。

この動作は、入力要素を専用のLivewireコンポーネントに抽出しつつ、親コンポーネントでその状態にアクセスする必要がある場合、とても一般的です。

以下は、ユーザーが追加しようとしている現在のtodoを追跡する `$todo` プロパティを含む親 `todos` コンポーネントの例です。

```php
<?php // resources/views/components/⚡todos.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Todo;

new class extends Component {
    public $todo = '';

    public function add()
    {
        Todo::create([
            'content' => $this->pull('todo'),
        ]);
    }

    #[Computed]
    public function todos()
    {
        return Auth::user()->todos;
    }
};
```

`todos` テンプレートでご覧のとおり、`wire:model` を使用して `$todo` プロパティをネストした `todo-input` コンポーネントに直接バインドしています。

```blade
<div>
    <h1>Todos</h1>

    <livewire:todo-input wire:model="todo" /> <!-- [tl! highlight] -->

    <button wire:click="add">Add Todo</button>

    <div>
        @foreach ($this->todos as $todo)
            <livewire:todo-item :$todo :wire:key="$todo->id" />
        @endforeach
    </div>
</div>
```

Livewireは、子コンポーネントの任意のプロパティに追加できる`#[Modelable]`属性を提供しており、これにより親コンポーネントからそのプロパティを*モデル化可能*にします。

以下は、`#[Modelable]`属性を`$value`プロパティの上に追加した`todo-input`コンポーネントです。これにより、親がコンポーネントに`wire:model`を宣言した場合、このプロパティにバインドすべきであることをLivewireに伝えます。

```php
<?php // resources/views/components/⚡todo-input.blade.php

use Livewire\Attributes\Modelable;
use Livewire\Component;

new class extends Component {
    #[Modelable] // [tl! highlight]
    public $value = '';
};
?>

<div>
    <input type="text" wire:model="value" >
</div>
```

これで、親 `todos` コンポーネントは `todo-input` を他の入力要素と同様に扱い、`wire:model` を使用してその値に直接バインドできます。

> [!warning]
> 現在、Livewireは単一の`#[Modelable]`属性のみをサポートしているため、最初に指定した属性のみ結合します。


## スロット

スロットを使用すると、親コンポーネントから子コンポーネントへBladeコンテンツを渡せます。これは、子コンポーネントが自身のコンテンツをレンダしつつ、親が特定の場所にカスタムコンテンツを注入できるようにしたい場合に便利です。

以下は、コメントのリストをレンダする親コンポーネントの例です。各コメントは `Comment` 子コンポーネントがレンダしますが、親はスロットを介して "Remove" ボタンを渡します。

```php
<?php

use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    #[Computed]
    public function comments()
    {
        return $this->post->comments;
    }

    public function removeComment($id)
    {
        $this->post->comments()->find($id)->delete();
    }
};
?>

<div>
    @foreach ($this->comments as $comment)
        <livewire:comment :$comment :wire:key="$comment->id">
            <button wire:click="removeComment({{ $comment->id }})">
                Remove
            </button>
        </livewire:comment>
    @endforeach
</div>
```

コンテンツを `Comment` 子コンポーネントに渡したので、`$slot` 変数を使用してレンダできます。

```php
<?php

use Livewire\Component;
use App\Models\Comment;

new class extends Component {
    public Comment $comment;
};
?>

<div>
    <p>{{ $comment->author }}</p>
    <p>{{ $comment->body }}</p>

    {{ $slot }}
</div>
```

`Comment` コンポーネントが `$slot` をレンダすると、Livewireは親から渡したコンテンツを注入します。

スロットは親コンポーネントのコンテキストで評価されることを理解することが重要です。つまり、スロット内で参照したプロパティやメソッドは、子ではなく親に属します。上記の例では、`removeComment()` メソッドは `Comment` 子ではなく親コンポーネントで呼び出しています。

### 名前付きスロット

デフォルトのスロットに加えて、複数の名前付きスロットを子コンポーネントに渡すこともできます。これは、子コンポーネントの複数の領域にコンテンツを提供したい場合に便利です。

以下は、デフォルトスロットと `actions` という名前のスロットの両方を `Comment` コンポーネントに渡す例です。

```blade
<div>
    @foreach ($this->comments as $comment)
        <livewire:comment :$comment :wire:key="$comment->id">
            <livewire:slot name="actions">
                <button wire:click="removeComment({{ $comment->id }})">
                    Remove
                </button>
            </livewire:slot>

            <span>Posted on {{ $comment->created_at }}</span>
        </livewire:comment>
    @endforeach
</div>
```

名前付きスロットには、`$slots` 変数にスロット名を渡すことで子コンポーネント内からアクセスできます。

```blade
<div>
    <p>{{ $comment->author }}</p>
    <p>{{ $comment->body }}</p>

    <div class="actions">
        {{ $slots['actions'] }}
    </div>

    <div class="metadata">
        {{ $slot }}
    </div>
</div>
```

### スロットが提供されたかを確認する

`$slots` 変数の `has()` メソッドを使用して、親がスロットを提供したかを確認できます。これは、スロットが存在するかどうかに基づいてコンテンツを条件付きでレンダしたい場合に役立ちます。

```blade
<div>
    <p>{{ $comment->author }}</p>
    <p>{{ $comment->body }}</p>

    @if ($slots->has('actions'))
        <div class="actions">
            {{ $slots['actions'] }}
        </div>
    @endif

    {{ $slot }}
</div>
```

## HTML属性の転送

Bladeコンポーネントと同様に、Livewireコンポーネントは `$attributes` 変数を使用して、親から子へHTML属性を転送することをサポートしています。

以下は、親コンポーネントが子コンポーネントに `class` 属性を渡す例です。

```blade
<livewire:comment :$comment class="border-b" />
```

子コンポーネントでは、`$attributes` 変数を使用してこれらの属性を適用できます。

```blade
<div {{ $attributes->class('bg-white rounded-md') }}>
    <p>{{ $comment->author }}</p>
    <p>{{ $comment->body }}</p>
</div>
```

Livewireは、パブリックプロパティ名と一致する属性を自動的にプロップとして渡し、`$attributes` から除外します。`class`、`id`、`data-*` などの残りの属性は `$attributes` を通じて利用できます。

HTML属性としてレンダできる値のみを転送します。配列とオブジェクト（`HtmlString` のような `Htmlable` インスタンスを除く）は、`$attributes` を通して渡すのではなく、黙って破棄します。

## アイランドとネストされたコンポーネント

Livewireアプリケーションを構築するとき、ネストした子コンポーネントを作成すべきか、アイランドを使用すべきかという選択にしばしば直面します。どちらのアプローチも特定の領域への更新を分離できますが、それぞれ異なる目的を果たします。

### アイランドを使用する場合

アイランドは、アーキテクチャの複雑さなしにパフォーマンスの分離を望む場合に理想的です。次の場合にアイランドを使用します。

**オーバーヘッドなしでパフォーマンス最適化が必要な場合**

主な目的が、高価な計算を必要以上に実行しないようにすることである場合、アイランドがより単純な解決策です。

```blade
{{-- Island: Simple performance isolation --}}
@island
    <div>
        Revenue: {{ $this->expensiveRevenue }}
        <button wire:click="$refresh">Refresh</button>
    </div>
@endisland
```

これは子コンポーネントと同じパフォーマンス上の利点を実現しますが、別のコンポーネントファイルを作成したり、プロップを管理したり、イベント通信を設定したりする必要はありません。

**コンテンツを遅延または遅延ロードしたい場合**

アイランドは、高価な操作を初回ページロード後まで遅延させるのに優れています。

```blade
@island(lazy: true)
    <div>{{ $this->slowApiCall }}</div>
@endisland
```

**複数の独立したUI領域がある場合**

独立して更新できる複数の領域があり、それぞれ別のロジックを必要としない場合。

```blade
@island(name: 'stats')
    <div>Stats: {{ $this->stats }}</div>
@endisland

@island(name: 'chart')
    <div>Chart: {{ $this->chartData }}</div>
@endisland
```

**分離した領域が独自のライフサイクルを必要としない場合**

アイランドは親コンポーネントのライフサイクル、状態、メソッドを共有します。これは、その領域が概念的に同じコンポーネントの一部である場合に最適です。

### ネストされたコンポーネントを使用する場合

ネストしたコンポーネントは、真のカプセル化と再利用性が必要な場合に適しています。次の場合にネストしたコンポーネントを使用します。

**再利用可能で自己完結した機能が必要な場合**

コンポーネントが独自のロジックと状態を持ち、複数の場所で使用する場合。

```blade
{{-- この todo-item はアプリケーション全体で再利用可能--}}
<livewire:todo-item :$todo :wire:key="$todo->id" />
```

**別々のライフサイクルフックが必要な場合**

子が独自の `mount()`、`updated()`、またはその他のライフサイクルメソッドを必要とする場合。

```php
public function mount($todo)
{
    $this->authorize('view', $todo);
}

public function updated($property)
{
    // 子要素固有の更新ロジック
}
```

**カプセル化した状態とロジックが必要な場合**

子が分離すべき複雑な状態管理を持っている場合。

```php
// Child component with its own encapsulated state
public $editMode = false;
public $draft = '';

public function startEdit() { /* … */ }
public function saveEdit() { /* … */ }
public function cancelEdit() { /* … */ }
```

**コンポーネントが真に独立している必要がある場合**

ネストしたコンポーネントは真に独立しており、親の更新をまたいで独自の状態を維持します。これは、親の再レンダが子に影響を与えたくない場合に価値があります。

**コンポーネントライブラリを構築している場合**

チームまたは組織向けの再利用可能なコンポーネントを作成する場合、ネストしたコンポーネントは適切なカプセル化の境界を提供します。

### クイック判断ガイド

まだ確信が持てませんか？自問してください。

- **"再利用可能である必要がありますか？"** → ネストしたコンポーネント
- **"独自のライフサイクルメソッドが必要ですか？"** → ネストしたコンポーネント
- **"パフォーマンスを最適化しようとしているだけですか？"** → アイランド
- **"高価なコンテンツのロードを遅延させたいですか？"** → アイランド（`lazy` または `defer` を使用）
- **"1か所でだけ使用しますか？"** → おそらくアイランド
- **"複雑で分離した状態が必要ですか？"** → ネストしたコンポーネント

覚えておいてください: 単純さのためにアイランドから始め、追加のカプセル化が必要になった場合は後でネストしたコンポーネントにリファクタリングできます。

## 子コンポーネントからのイベントのリスニング

親子コンポーネント間の通信におけるもう一つの強力な手法は、Livewireのイベントシステムです。これは、サーバまたはクライアント上でイベントをディスパッチし、他のコンポーネントがそれをインターセプトできるようにするものです。

Livewireのイベントシステムに関する[完全なドキュメント](/docs/4.x/events)では、イベントについてより詳細な情報を提供していますが、以下では親コンポーネントの更新をトリガーするためにイベントを使用する簡単な例を説明します。

todoを表示および削除する機能を持つ `todos` コンポーネントを考えてみましょう。

```php
<?php // resources/views/components/⚡todos.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Todo;

new class extends Component {
    public function remove($todoId)
    {
        $todo = Todo::find($todoId);

        $this->authorize('delete', $todo);

        $todo->delete();
    }

    #[Computed]
    public function todos()
    {
        return Auth::user()->todos;
    }
};
?>

<div>
    @foreach ($this->todos as $todo)
        <livewire:todo-item :$todo :wire:key="$todo->id" />
    @endforeach
</div>
```

子 `todo-item` コンポーネント内から `remove()` を呼び出すには、`#[On]` 属性を使用して `todos` にイベントリスナを追加します。

```php
<?php // resources/views/components/⚡todos.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Attributes\On;
use Livewire\Component;
use App\Models\Todo;

new class extends Component {
    #[On('remove-todo')] // [tl! highlight]
    public function remove($todoId)
    {
        $todo = Todo::find($todoId);

        $this->authorize('delete', $todo);

        $todo->delete();
    }

    #[Computed]
    public function todos()
    {
        return Auth::user()->todos;
    }
};
?>

<div>
    @foreach ($this->todos as $todo)
        <livewire:todo-item :$todo :wire:key="$todo->id" />
    @endforeach
</div>
```

属性をアクションに追加すると、`todo-item` 子コンポーネントから `remove-todo` イベントをディスパッチできます。

```php
<?php // resources/views/components/⚡todo-item.blade.php

use Livewire\Component;
use App\Models\Todo;

new class extends Component {
    public Todo $todo;

    public function remove()
    {
        $this->dispatch('remove-todo', todoId: $this->todo->id); // [tl! highlight]
    }
};
?>

<div>
    <span>{{ $todo->content }}</span>

    <button wire:click="remove">Remove</button>
</div>
```

これで、`todo-item` 内で "Remove" ボタンをクリックすると、親 `todos` コンポーネントが子がディスパッチしたイベントをインターセプトし、todoの削除を実行します。

親でそのtodoを削除すると、リストを再レンダし、`remove-todo`イベントをディスパッチした子をページから削除します。

### クライアント側でディスパッチすることでパフォーマンスを向上させる

上記の例は機能しますが、単一のアクションを実行するために２つのネットワークリクエストが必要です。

1. `todo-item` コンポーネントからの最初のネットワークリクエストは `remove` アクションをトリガーし、`remove-todo` イベントをディスパッチします。
2. 2番目のネットワークリクエストは、`remove-todo` イベントをクライアント側でディスパッチし、`todos` がそれをインターセプトしてその `remove` アクションを呼び出した後に行われます。

`remove-todo` イベントをクライアント側で直接ディスパッチすることで、最初のリクエストを完全に回避できます。以下は、`remove-todo` イベントをディスパッチするときにネットワークリクエストをトリガーしない、更新した `todo-item` コンポーネントです。

```php
<?php // resources/views/components/⚡todo-item.blade.php

use Livewire\Component;
use App\Models\Todo;

new class extends Component {
    public Todo $todo;
};
?>

<div>
    <span>{{ $todo->content }}</span>

    <button wire:click="$dispatch('remove-todo', { todoId: {{ $todo->id }} })">Remove</button>
</div>
```

原則として、可能な限りクライアント側でのディスパッチを優先してください。

> [!tip] アイランドはイベント通信のオーバーヘッドをなくすことができます
> 主にイベントを介して親の更新をトリガーするために子コンポーネントを作成している場合は、代わりに[アイランド](/docs/4.x/islands)の使用を検討してください。アイランドは同じコンポーネントコンテキストを共有しているため、イベントを介した間接的な方法なしで、コンポーネントのメソッドを直接呼び出せます。

## 子から親への直接アクセス

イベント通信は、間接層を追加します。親は子がディスパッチしないイベントをリッスンでき、子は親がインターセプトしないイベントをディスパッチできます。

この間接層は望ましい場合もあります。ただし場合によっては、子コンポーネントから親コンポーネントへ直接アクセスするのが好ましい場合があります。

Livewireでは、Bladeテンプレートに`$parent`マジック変数を提供しており、これで実現できます。これを使用し、子からアクションとプロパティへ直接アクセスできます。`$parent`マジック変数を介し、親の`remove()`アクションを直接呼び出すように書き換えた、上記の`TodoItem`テンプレートを以下に示します。

```blade
<div>
    <span>{{ $todo->content }}</span>

    <button wire:click="$parent.remove({{ $todo->id }})">Remove</button>
</div>
```

イベントと親との直接通信は、親子コンポーネント間でやり取りするためのいくつかの方法の一部です。これらのトレードオフを理解することで、特定のシナリオで使用するパターンについて、より多くの情報に基づいた決定を下すことができます。

## 動的な子コンポーネント

場合によっては、実行時になるまでページにどの子コンポーネントをレンダすべきか分からないことがあります。そのためLivewireでは、`:is`プロップを受け取る`<livewire:dynamic-component ...>`を介し、実行時に子コンポーネントを選択できるようにしています。

```blade
<livewire:dynamic-component :is="$current" />
```

動的な子コンポーネントは、さまざまなシナリオで役立ちますが、以下は動的なコンポーネントを使用してマルチステップフォームで各ステップをレンダする例です。

```php
<?php // resources/views/components/⚡steps.blade.php

use Livewire\Component;

new class extends Component {
    public $current = 'step-one';

    protected $steps = [
        'step-one',
        'step-two',
        'step-three',
    ];

    public function next()
    {
        $currentIndex = array_search($this->current, $this->steps);

        $this->current = $this->steps[$currentIndex + 1];
    }
};
?>

<div>
    <livewire:dynamic-component :is="$current" :wire:key="$current" />

    <button wire:click="next">Next</button>
</div>
```

すると、`steps` コンポーネントの `$current` プロップを "step-one" に設定した場合、Livewireは次のように "step-one" という名前のコンポーネントをレンダします。

```php
<?php // resources/views/components/⚡step-one.blade.php

use Livewire\Component;

new class extends Component {
    //
};
?>

<div>
    Step One Content
</div>
```

好みに応じ、以下の代替構文も使用できます。

```blade
<livewire:is :component="$current" :wire:key="$current" />
```

> [!warning]
> 各子コンポーネントに一意のキーを割り当てることを忘れないでください。Livewireは自動的に`<livewire:dynamic-child />`および`<livewire:is />`のキーを生成しますが、同じキーを*すべて*の子コンポーネントに適用するため、後続のレンダをスキップします。
>
> キーがコンポーネントのレンダにどのように影響するかをより深く理解するには、[子コンポーネントの再レンダの強制](#子コンポーネントの再レンダーの強制)を参照してください。

## 再帰的コンポーネント

ほとんどのアプリケーションではめったに必要ありませんが、Livewireコンポーネントは再帰的にネストします。つまり、親コンポーネントはそれ自体を子としてレンダできます。

自身にサブ質問をアタッチできる `survey-question` コンポーネントを含む調査を想像してみてください。

```php
<?php // resources/views/components/⚡survey-question.blade.php

use Livewire\Attributes\Computed;
use Livewire\Component;
use App\Models\Question;

new class extends Component {
    public Question $question;

    #[Computed]
    public function subQuestions()
    {
        return $this->question->subQuestions;
    }
};
?>

<div>
    Question: {{ $question->content }}

    @foreach ($this->subQuestions as $subQuestion)
        <livewire:survey-question :question="$subQuestion" :wire:key="$subQuestion->id" />
    @endforeach
</div>
```

> [!warning]
> もちろん、再帰的なコンポーネントには、再帰の標準的なルールが当てはまります。最も重要なことは、テンプレートが無限に再帰しないようにするために、テンプレートにロジックを含める必要があるということです。上記の例では、ある`$subQuestion`が、元の質問を自身の`$subQuestion`として含んでいる場合、無限ループが発生します。

## 子コンポーネントの再レンダの強制

Livewireはバックグラウンドで、テンプレート内のネストした各Livewireコンポーネントのキーを生成します。

たとえば、以下に示すネストした`todo-count`コンポーネントについて考えてみましょう。

```blade
<div>
    <livewire:todo-count :$todos />
</div>
```

Livewireは内部的に、以下のようにランダムな文字列キーをコンポーネントに付与します。

```blade
<div>
    <livewire:todo-count :$todos wire:key="lska" />
</div>
```

親コンポーネントがレンダ中に、上記のような子コンポーネントに遭遇すると、親にアタッチした子のリストへキーを保存します。

```php
'children' => ['lska'],
```

Livewireは、子コンポーネントを以前のリクエストで既にレンダしたかを検出するために、後続のレンダで参照としてこのリストを使用します。既にレンダ済みの場合、そのコンポーネントをスキップします。覚えておいてください、[ネストしたコンポーネントは独立しています](/docs/4.x/understanding-nesting#every-component-is-an-island)。ただし、子キーがリストにない場合、つまりまだレンダしていない場合は、Livewireはそのコンポーネントの新しいインスタンスを作成し、その場でレンダします。

こうしたニュアンスはすべて、ほとんどのユーザーが意識する必要のない舞台裏の動作です。ですが、子にキーを設定するという概念は、子のレンダを制御するための強力なツールです。

この知識を利用して、コンポーネントを強制的に再レンダしたい場合は、単にキーを変更するだけです。

以下は、コンポーネントへ渡す`$todos`が変わった場合に、`todo-count`コンポーネントを破棄して再初期化したい場合の例です。

```blade
<div>
    <livewire:todo-count :todos="$todos" :wire:key="$todos->pluck('id')->join('-')" />
</div>
```

上記のように、`$todos`の内容に基づいて動的な`:key`文字列を生成しています。このようにして、`todo-count`コンポーネントは、`$todos`自体が変わるまで、通常どおりにレンダし、存在します。その時点で、Livewireはコンポーネントを完全に最初から再初期化し、古いコンポーネントを破棄します。

## 関連項目

- **[イベント](/docs/4.x/events)** — ネストしたコンポーネント間で通信する
- **[コンポーネント](/docs/4.x/components)** — コンポーネントのレンダと整理について学ぶ
- **[アイランド](/docs/4.x/islands)** — 分離した更新のためのネストの代替
- **[ネストの理解](/docs/4.x/understanding-nesting)** — ネストのパフォーマンスと動作の詳細
- **[Reactive属性](/docs/4.x/attribute-reactive)** — ネストしたコンポーネントでプロップをリアクティブにする
