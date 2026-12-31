プロパティは、Livewireコンポーネント内で状態を保存および管理します。コンポーネントクラスのパブリックプロパティとして定義され、サーバとクライアント側の両方からアクセスおよび変更できます。

## プロパティの初期化

コンポーネントの`mount()`メソッドで、プロパティの初期値を設定できます。

以下の例を考えてみましょう。

```php
<?php // resources/views/components/⚡todos.blade.php

use Livewire\Component;

new class extends Component {
    public $todos = [];

    public $todo = '';

    public function mount()
    {
        $this->todos = ['Buy groceries', 'Walk the dog', 'Write code']; // [tl! highlight]
    }

    // …
};
```

この例では、空の `todos` 配列を定義し、`mount()` メソッドでデフォルトのtodoリストで初期化しました。これにより、コンポーネントが初めてレンダするときに、これらの初期todoをユーザーに表示します。

## 一括代入

`mount()`メソッドで多くのプロパティを初期化すると、冗長に感じることがあります。これに対処するためLivewireは、`fill()`メソッドにより複数のプロパティを一度に割り当てる便利な方法を提供しています。プロパティ名とそれぞれの値の連想配列を渡すことにより、複数のプロパティを同時に設定し、`mount()`内の繰り返しコードを削減できます。

一例を御覧ください。

```php
<?php // resources/views/components/post/⚡edit.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public $post;

    public $title;

    public $description;

    public function mount(Post $post)
    {
        $this->post = $post;

        $this->fill( // [tl! highlight]
            $post->only('title', 'description'), // [tl! highlight]
        ); // [tl! highlight]
    }

    // …
};
```

`$post->only(...)`は、渡した名前に基づき、モデルの属性と値の連想配列を返すため、`$title`および`$description`プロパティは、それぞれ個別に設定しなくても、データベースの`$post`モデルの`title`および`description`の値で初期化されます。

## データバインディング

Livewireは、`wire:model` HTML属性による双方向データバインディングをサポートしています。これにより、コンポーネントのプロパティとHTML入力の間でデータを簡単に同期させ、ユーザーインターフェイスとコンポーネントの状態を同期させることができます。

`wire:model` ディレクティブを使用して、`todos` コンポーネントの `$todo` プロパティを基本的なinput要素にバインドしてみましょう。

```php
<?php // resources/views/components/⚡todos.blade.php

use Livewire\Component;

new class extends Component {
    public $todos = [];

    public $todo = '';

    public function add()
    {
        $this->todos[] = $this->todo;

        $this->todo = '';
    }

    // …
};
```

```blade
<div>
    <input type="text" wire:model="todo" placeholder="Todo..."> <!-- [tl! highlight] -->

    <button wire:click="add">Add Todo</button>

    <ul>
        @foreach ($todos as $todo)
            <li wire:key="{{ $loop->index }}">{{ $todo }}</li>
        @endforeach
    </ul>
</div>
```

上記の例でテキスト入力の値は、"Add Todo"ボタンをクリックすると、サーバ上の`$todo`プロパティと同期します。

これは `wire:model` の表面に触れたにすぎません。データバインディングの詳細については、[フォームのドキュメント](/docs/4.x/forms)を参照してください。

## プロパティのリセット

ユーザーがアクションを実行した後、プロパティを初期状態にリセットする必要がある場合がありえます。このような場合に、単一もしくは複数のプロパティ名を受け入れ、それらの値を初期状態にリセットする、`reset()`メソッドをLivewireは提供しています。

以下の例は、"Add Todo"ボタンをクリックした後に、`$this->reset()`を使用して`todo`フィールドをリセットすることにより、コードの重複を回避しています。

```php
<?php // resources/views/components/⚡todos.blade.php

use Livewire\Component;

new class extends Component {
    public $todos = [];

    public $todo = '';

    public function addTodo()
    {
        $this->todos[] = $this->todo;

        $this->reset('todo'); // [tl! highlight]
    }

    // …
};
```

上記の例で、ユーザーが"Add Todo"をクリックすると、追加したばかりのtodoを保持している入力フィールドがクリアされ、ユーザーは新しいtodoを書き込むことができます。

> [!warning] `reset()`は`mount()`で設定した値に対しては動作しない。
> `reset()`は、`mount()`メソッドを呼び出す前のプロパティの状態にリセットします。`mount()`でプロパティを別の値に初期化していた場合、プロパティを手作業でリセットする必要があります。

## プロパティの取得

もしくは、`pull()`メソッドを使用して、値のリセットと取得を１つの操作で行うこともできます。

上記の同じ例ですが、`pull()`で簡略化しています。

```php
<?php // resources/views/components/⚡todos.blade.php

use Livewire\Component;

new class extends Component {
    public $todos = [];

    public $todo = '';

    public function addTodo()
    {
        $this->todos[] = $this->pull('todo'); // [tl! highlight]
    }

    // …
};
```

上記例では単一の値を取得していますが、`pull()`を使用して、すべてまたは一部のプロパティを（キーと値のペアとして）リセットおよび取得することもできます。

```php
// $this->all()と$this->reset()と同じ
$this->pull();

// $this->only(...)と$this->reset(...)と同じ
$this->pull(['title', 'content']);
```

## サポート済みプロパティの型

Livewireは、サーバリクエスト間でコンポーネントデータを管理する独自のアプローチを取っており、そのため限定したプロパティ型をサポートしています。

Livewireは、コンポーネントの各プロパティをリクエスト間でJSONへシリアル化（または「デハイドレート」）し、次のリクエストではJSONからPHPへ「ハイドレート」します。

この双方向の変換プロセスには特定の制限があり、Livewireが操作できるプロパティの型が制限されています。

### プリミティブ型

Livewireは、文字列、整数などのプリミティブ型をサポートしています。これらの型はJSONとの間で簡単に変換できるため、Livewireコンポーネントのプロパティとして使用するのには理想的です。

Livewireは、次のプリミティブプロパティ型をサポートしています。`Array`、`String`、`Integer`、`Float`、`Boolean`、`Null`。

```php
new class extends Component {
    public array $todos = [];

    public string $todo = '';

    public int $maxTodos = 10;

    public bool $showTodos = false;

    public ?string $todoFilter = null;
};
```

### 一般的なPHP型

プリミティブ型に加え、LivewireはLaravelアプリケーションで使用される一般的なPHPオブジェクト型をサポートしています。ただし、Livewireはこれらの型を、リクエストごとにJSONへ*デハイドレート*し、PHPへ*ハイドレート*することに注意することが重要です。これは、プロパティがクロージャなどのランタイム値を保持しない可能性があることを意味します。また、クラス名などのオブジェクトに関する情報がJavaScriptに公開される可能性があります。

サポートしているPHP型。
| 型 | 完全なクラス名 |
|------|-----------------|
| BackedEnum | `BackedEnum` |
| Collection | `Illuminate\Support\Collection` |
| Eloquent Collection | `Illuminate\Database\Eloquent\Collection` |
| Model | `Illuminate\Database\Eloquent\Model` |
| DateTime | `DateTime` |
| Carbon | `Carbon\Carbon` |
| Stringable | `Illuminate\Support\Stringable` |

> [!warning] Eloquentコレクションとモデル。
> EloquentコレクションとモデルをLivewireプロパティに保存する場合、次の制限に注意してください。
>
> - **クエリ制約は保持されない**: Livewireは、`select(...)` などの追加のクエリ制約を、後続のリクエストで再適用しません。詳細は[Eloquentの制約はリクエスト間で保持されない](#eloquent-constraints-arent-preserved-between-requests)を参照してください。
> - **パフォーマンスへの影響**: 大きなEloquentコレクションをプロパティとして保存すると、コンポーネントがハイドレートするたびにLivewireがデータベースクエリを再実行する必要があるため、パフォーマンスの問題を引き起こす可能性があります。高価なクエリには、テンプレートで実際にデータにアクセスしたときにのみ実行される[算出プロパティ](/docs/4.x/computed-properties)の使用を検討してください。

これらのさまざまな型をプロパティとして設定する簡単な例を次に示します。

```php
public function mount()
{
    $this->todos = collect([]); // コレクション

    $this->todos = Todos::all(); // Eloquentコレクション

    $this->todo = Todos::first(); // モデル

    $this->date = new DateTime('now'); // DateTime

    $this->date = new Carbon('now'); // Carbon

    $this->todo = str(''); // Stringable
}
```

### カスタム型のサポート

Livewireは、以下の２つの強力なメカニズムを介して、アプリケーションでのカスタム型をサポートしています。

* Wireables
* シンセサイザ

Wireablesはシンプルで、ほとんどのアプリケーションで使いやすいため、以下で詳しく見ていきます。より柔軟性を必要とする上級ユーザーやパッケージ作者の場合は、[シンセサイザが最適です](/docs/4.x/synthesizers)。

#### Wireables

Wireablesは、`Wireable`インターフェイスを実装するアプリケーション内の任意のクラスです。

たとえば、顧客に関する主要なデータを含む`Customer`オブジェクトがアプリケーションにあるとしましょう。

```php
class Customer
{
    protected $name;
    protected $age;

    public function __construct($name, $age)
    {
        $this->name = $name;
        $this->age = $age;
    }
}
```

このクラスのインスタンスをLivewireコンポーネントのプロパティに設定しようとすると、`Customer`プロパティ型がサポートされていないことを示すエラーが発生します。

```php
new class extends Component {
    public Customer $customer;

    public function mount()
    {
        $this->customer = new Customer('Caleb', 29);
    }
};
```

しかし、`Wireable`インターフェイスを実装し、クラスに`toLivewire()`と`fromLivewire()`メソッドを追加することにより、これを解決できます。これらのメソッドは、この型のプロパティをJSONへ変換する方法、およびJSONから元に戻す方法をLivewireへ指示します。

```php
use Livewire\Wireable;

class Customer implements Wireable
{
    protected $name;
    protected $age;

    public function __construct($name, $age)
    {
        $this->name = $name;
        $this->age = $age;
    }

    public function toLivewire()
    {
        return [
            'name' => $this->name,
            'age' => $this->age,
        ];
    }

    public static function fromLivewire($value)
    {
        $name = $value['name'];
        $age = $value['age'];

        return new static($name, $age);
    }
}
```

これで、Livewireコンポーネントに`Customer`オブジェクトを自由に設定できるようになり、LivewireはこれらのオブジェクトをJSONへ変換してPHPに戻す方法を理解するようになります。

前述のように、よりグローバルかつ強力な方法で型をサポートしたい場合、Livewireはさまざまなプロパティ型を処理するための高度な内部メカニズムであるシンセサイザを提供しています。[シンセサイザの詳細はこちら](/docs/4.x/synthesizers)。

## JavaScript からのプロパティへのアクセス

Livewireプロパティは、JavaScriptを使い、ブラウザでも利用できるため、[AlpineJS](https://alpinejs.dev/)からJavaScript表現へアクセスして操作可能です。

Alpineは、Livewireに付属する軽量なJavaScriptライブラリです。Alpineを使用すると、サーバへの完全なラウンドトリップを行わずに、Livewireコンポーネント内に軽量なインタラクションを構築できます。

内部的には、LivewireのフロントエンドはAlpineの上に構築されています。実際、すべてのLivewireコンポーネントは、裏ではAlpineコンポーネントです。これは、Livewireコンポーネント内でAlpineを自由に使用できることを意味します。

このページの残りの部分では、Alpineに関する基本的な知識があることを前提としています。Alpineに慣れていない場合は、[Alpineドキュメント](https://alpinejs.dev/docs)をご覧ください。

### プロパティへのアクセス

Livewireは、`$wire`マジックオブジェクトをAlpineへ公開しています。Livewireコンポーネント内の任意のAlpine式から`$wire`オブジェクトへアクセスできます。

`$wire`オブジェクトは、LivewireコンポーネントのJavaScriptバージョンのように扱えます。PHPバージョンのコンポーネントと同じプロパティとメソッドをすべて含んでいますが、テンプレート中で特定の機能を実行するための専用メソッドもいくつか用意しています。

たとえば、`$wire`を使用して、`todo`入力フィールドの文字数をリアルタイムに表示できます。

```blade
<div>
    <input type="text" wire:model="todo">

    Todo character length: <h2 x-text="$wire.todo.length"></h2>
</div>
```

ユーザーがフィールドに入力すると、現在記述中のtodoの文字数を表示し、ページ上でリアルタイムに更新します。これらはすべて、サーバにネットワークリクエストを送信せずに行われます。

### プロパティの操作

同様に、`$wire`を使用し、JavaScriptでLivewireコンポーネントのプロパティを操作できます。

たとえば、`todos` コンポーネントに "Clear" ボタンを追加して、JavaScriptのみで入力フィールドをリセットできるようにしてみましょう。

```blade
<div>
    <input type="text" wire:model="todo">

    <button x-on:click="$wire.todo = ''">Clear</button>
</div>
```

ユーザーが「クリア」をクリックすると、入力フィールドを空の文字列にリセットします。サーバへネットワークリクエストを送信しません。

後続のリクエストでは、`$todo`のサーバ側の値を更新し、同期します。

必要に応じて、クライアント側でプロパティを設定するため、より明示的な`.set()`メソッドを使用することもできます。ただし、`.set()`を使用すると、デフォルトでネットワークリクエストをすぐにトリガーし、状態をサーバと同期することに注意する必要があります。この動作が望ましい場合、これは優れたAPIです。

```blade
<button x-on:click="$wire.set('todo', '')">Clear</button>
```

サーバへネットワークリクエストを送信せずにプロパティを更新するために、３番目のboolパラメータを渡せます。これにより、ネットワークリクエストが延期され、後続のリクエストで状態をサーバ側で同期します。
```blade
<button x-on:click="$wire.set('todo', '', false)">Clear</button>
```

## セキュリティに関する考慮

Livewireプロパティは強力な機能ですが、使用する前に注意すべきセキュリティに関する考慮事項がいくつかあります。

簡単に言うと、常にパブリックプロパティを、従来のエンドポイントからのリクエスト入力であるかのように、ユーザー入力として扱います。これを踏まえ、コントローラでリクエスト入力を処理する場合と同様に、プロパティをデータベースに永続化する前に、バリデートおよび認可が不可欠です。

### プロパティの値を信頼しない

プロパティの認可とバリデーションを怠ることがアプリケーションにどのようにセキュリティホールをもたらすかを示すため、次の `post.edit` コンポーネントは攻撃に対して脆弱です。

```php
<?php // resources/views/components/post/⚡edit.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public $id;
    public $title;
    public $content;

    public function mount(Post $post)
    {
        $this->id = $post->id;
        $this->title = $post->title;
        $this->content = $post->content;
    }

    public function update()
    {
        $post = Post::findOrFail($this->id);

        $post->update([
            'title' => $this->title,
            'content' => $this->content,
        ]);

        session()->flash('message', 'Post updated successfully!');
    }
};
```

```blade
<form wire:submit="update">
    <input type="text" wire:model="title">
    <input type="text" wire:model="content">

    <button type="submit">Update</button>
</form>
```

一見すると、このコンポーネントは全く問題ないように見えるかもしれません。しかし、攻撃者がこのコンポーネントを使用し、アプリケーションで不正なことを行うことができる方法を見ていきましょう。

投稿の`id`をコンポーネントのパブリックプロパティとして保存しているため、`title`や`content`プロパティと同様に、クライアント側で操作できます。

`wire:model="id"`を使用して入力を記述しなかったことは問題ではありません。悪意のあるユーザーは、ブラウザの開発者ツールを使用して、ビューを次のように簡単に変更できます。

```blade
<form wire:submit="update">
    <input type="text" wire:model="id"> <!-- [tl! highlight] -->
    <input type="text" wire:model="title">
    <input type="text" wire:model="content">

    <button type="submit">Update</button>
</form>
```

これで、悪意のあるユーザーは、`id`入力の値を別のPostモデルのIDに更新できます。フォームを送信し、`update()`を呼び出すと、`Post::findOrFail()`は所有者がユーザーではない投稿を返し、その投稿を更新します。

この種の攻撃を防ぐために、次のいずれかまたは両方の戦略を使用できます。

* 入力を認可する
* プロパティの更新を禁止する

#### 入力を認可する

`$id`は`wire:model`などを使ってクライアント側で操作できるため、コントローラの場合と同様に、[Laravelの認可](https://laravel.com/docs/authorization)を使用して、現在のユーザーが投稿を更新できることを確認できます。

```php
public function update()
{
    $post = Post::findOrFail($this->id);

    $this->authorize('update', $post); // [tl! highlight]

    $post->update(...);
}
```

悪意のあるユーザーが`$id`プロパティを変更した場合、追加した認可がそれを検出し、エラーをスローします。

#### プロパティのロック

Livewireでは、クライアント側でプロパティを変更できないようにするために、プロパティを「ロック」することも可能です。`#[Locked]`属性を使用して、クライアント側の操作からプロパティを「ロック」できます。

```php
use Livewire\Attributes\Locked;
use Livewire\Component;

new class extends Component {
    #[Locked] // [tl! highlight]
    public $id;

    // …
};
```

これで、ユーザーがフロントエンドで`$id`を変更しようとすると、Livewireがエラーをスローします。

`#[Locked]`を使用すると、このプロパティがコンポーネントのクラス外のどこからも操作されていないと想定できます。

プロパティのロックの詳細については、[Locked属性のドキュメント](/docs/4.x/attribute-locked)を参照してください。

#### Eloquentモデルとロック

Eloquentモデルを、Livewire コンポーネントのプロパティに割り当てると、Livewireは自動的にプロパティをロックし、IDが変更されないようにして、これらの種類の攻撃から安全を確保します。

```php
<?php // resources/views/components/post/⚡edit.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post; // [tl! highlight]
    public $title;
    public $content;

    public function mount(Post $post)
    {
        $this->post = $post;
        $this->title = $post->title;
        $this->content = $post->content;
    }

    public function update()
    {
        $this->post->update([
            'title' => $this->title,
            'content' => $this->content,
        ]);

        session()->flash('message', 'Post updated successfully!');
    }
};
```

### プロパティはシステム情報をブラウザへ公開する

もう1つ覚えておくべき重要なことは、Livewireはプロパティをブラウザへ送信する前に、シリアル化または「デハイドレート」することです。これはそれらの値をネットワーク経由で送信し、JavaScriptで理解できる形式に変換することを意味します。この形式は、プロパティの名前やクラス名など、アプリケーションに関する情報をブラウザへ公開する可能性があります。

たとえば、`$post`という名前のパブリックプロパティを定義するLivewireコンポーネントがあるとします。このプロパティには、データベースからの`Post`モデルのインスタンスが含まれています。この場合、ネットワーク経由で送信するこのプロパティのデハイドレート済みの値は、以下のようになります。

```json
{
    "type": "model",
    "class": "App\Models\Post",
    "key": 1,
    "relationships": []
}
```

ご覧のとおり、`$post`プロパティのデハイドレート済みの値は、モデルのクラス名（`App\Models\Post`）、ID、および事前にロードしたリレーションを含んでいます。

モデルのクラス名を公開したくない場合は、サービスプロバイダでLaravelの"morphMap"機能を使用して、モデルクラス名にエイリアスを割り当てることができます。

```php
<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use Illuminate\Database\Eloquent\Relations\Relation;

class AppServiceProvider extends ServiceProvider
{
    public function boot()
    {
        Relation::morphMap([
            'post' => 'App\Models\Post',
        ]);
    }
}
```

これでEloquentモデルを「デハイドレート」（シリアル化）しても、元のクラス名を公開せず、"post"エイリアスのみ公開します。

```json
{
    "type": "model",
    "class": "App\Models\Post", // [tl! remove]
    "class": "post", // [tl! add]
    "key": 1,
    "relationships": []
}
```

### Eloquentの制約はリクエスト間で保持されない

通常、Livewireはリクエスト間でサーバ側のプロパティを保持および再作成できます。ただし、リクエスト間で値を保持することが不可能なシナリオがいくつかあります。

たとえば、EloquentコレクションをLivewireプロパティとして保存する場合、`select(...)`のような追加のクエリ制約は、後続のリクエストで再適用されません。

これを示すために、`Todos` Eloquentコレクションに `select()` 制約を適用した次の `show-todos` コンポーネントを考えてみましょう。

```php
<?php // resources/views/components/⚡show-todos.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Component;

new class extends Component {
    public $todos;

    public function mount()
    {
        $this->todos = Auth::user()
            ->todos()
            ->select(['title', 'content']) // [tl! highlight]
            ->get();
    }
};
```

このコンポーネントを最初にロードすると、`$todos`プロパティにはユーザーのtodosのEloquentコレクションが設定されます。ただし、データベースの各行の`title`および`content`フィールドのみをクエリし、各モデルにロードします。

LivewireがこのプロパティのJSONを後続のリクエストでPHPに*ハイドレート*すると、そのselect制約は失われます。

Eloquentクエリの整合性を確保するために、プロパティの代わりに[算出プロパティ](/docs/4.x/computed-properties)を使用することをお勧めします。

算出プロパティは、コンポーネント内で`#[Computed]`属性でマークしたメソッドです。コンポーネントの状態の一部として保存されず、その場で評価する動的プロパティとしてアクセスできます。

算出プロパティを使用して、書き直した上記の例を以下に示します。

```php
<?php // resources/views/components/⚡show-todos.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;

new class extends Component {
    #[Computed] // [tl! highlight]
    public function todos()
    {
        return Auth::user()
            ->todos()
            ->select(['title', 'content'])
            ->get();
    }
};
```

Bladeビューからこれらの*todos*にアクセスする方法を次に示します。

```blade
<ul>
    @foreach ($this->todos as $todo)
        <li wire:key="{{ $loop->index }}">{{ $todo }}</li>
    @endforeach
</ul>
```

ビュー内では、`$this->todos`のように、`$this`オブジェクトの算出プロパティにのみアクセスできます。

クラス内からも`$todos`にアクセスできます。たとえば、`markAllAsComplete()`アクションがある場合。

```php
<?php // resources/views/components/⚡show-todos.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Computed;
use Livewire\Component;

new class extends Component {
    #[Computed]
    public function todos()
    {
        return Auth::user()
            ->todos()
            ->select(['title', 'content'])
            ->get();
    }

    public function markAllComplete() // [tl! highlight:3]
    {
        $this->todos->each->complete();
    }
};
```

必要な場所でメソッドとして直接`$this->todos()`を呼び出せばよいのではないか、そもそもなぜ`#[Computed]`を使用するのか、疑問に思うかもしれません。

その理由は、算出プロパティにはパフォーマンス上の利点があるためです。算出プロパティは、1回のリクエスト中に最初に使用した後、自動的にキャッシュします。つまり、コンポーネント内で `$this->todos` に自由にアクセスでき、実際のメソッドは1回だけ呼び出されるため、同じリクエスト内で高価なクエリを複数回実行することはありません。

詳細については、[算出プロパティのドキュメント](/docs/4.x/computed-properties)を参照してください。

## 関連項目

- **[フォーム](/docs/4.x/forms)** — wire:modelでプロパティをフォーム入力にバインドする
- **[算出プロパティ](/docs/4.x/computed-properties)** — 自動キャッシュで派生値を生成する
- **[バリデーション](/docs/4.x/validation)** — 永続化する前にプロパティ値を検証する
- **[Locked属性](/docs/4.x/attribute-locked)** — クライアント側でのプロパティ操作を防ぐ
- **[Alpine](/docs/4.x/alpine)** — JavaScriptからプロパティにアクセスして操作する
