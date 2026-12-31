Livewireは、コンポーネントのライフサイクルの特定の時点でコードを実行できるようにするための、さまざまなライフサイクルフックを提供しています。これらのフックを使用すると、コンポーネントの初期化、プロパティの更新、テンプレートのレンダなど、特定のイベントの前後にアクションを実行できます。

利用可能なすべてのコンポーネントのライフサイクルフックの一覧を以下に示します。

| フックメソッド      | 説明                                                                     |
|------------------|---------------------------------------------------------------------------------|
| `mount()`        | コンポーネントが作成されたときに呼び出される                                              |
| `hydrate()`      | 後続のリクエストの開始時に、コンポーネントが再度ハイドレートされるときに呼び出される |
| `boot()`         | すべてのリクエストの開始時に呼び出される。初回とそれ以降の両方で呼び出される          |
| `updating()`     | コンポーネントのプロパティが更新される前に呼び出される                                     |
| `updated()`      | プロパティが更新された後に呼び出される                                                |
| `rendering()`    | コンポーネントのビューがレンダされる前に呼び出される |
| `rendered()`     | コンポーネントのビューがレンダされた後に呼び出される |
| `dehydrate()`    | すべてのコンポーネントリクエストの最後に呼び出される                                    |
| `exception($e, $stopPropagation)` | 例外が投げられたときに呼び出される                     |                    |

## マウント

標準のPHPクラスでは、コンストラクタ（`__construct()`）は外部パラメータを受け取り、オブジェクトの状態を初期化します。しかし、Livewireでは、`mount()`メソッドを使用してパラメータを受け取り、コンポーネントの状態を初期化します。

Livewireコンポーネントは、後続のネットワークリクエストで*再構築*されるため、`__construct()`を使用しません。これは、コンポーネントを最初に作成するときに一度だけ初期化したいからです。

以下は、`mount()`メソッドを使用して`profile.edit`コンポーネントの`name`と`email`プロパティを初期化する例です。

```php
<?php // resources/views/components/profile/⚡edit.blade.php

use Illuminate\Support\Facades\Auth;
use Livewire\Component;

new class extends Component {
    public $name;

    public $email;

    public function mount()
    {
        $this->name = Auth::user()->name;

        $this->email = Auth::user()->email;
    }

    // …
};
```

前述のように、`mount()`メソッドは、コンポーネントへ渡すデータをメソッドパラメータとして受け取ります。

```php
<?php // resources/views/components/post/⚡edit.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public $title;

    public $content;

    public function mount(Post $post)
    {
        $this->title = $post->title;

        $this->content = $post->content;
    }

    // …
};
```

> [!tip] すべてのフックメソッドで依存注入を使用できます。
> Livewireでは、ライフサイクルフックのメソッドパラメータに型ヒントを付けることで、[Laravelのサービスコンテナ](https://laravel.com/docs/container#automatic-injection)により依存関係を解決できます。

`mount()`メソッドは、Livewireの使用において重要な部分です。以下のドキュメントでは、一般的なタスクを実行するために`mount()`メソッドを使用する例をさらに示しています。

* [プロパティの初期化](/docs/4.x/properties#initializing-properties)
* [親コンポーネントからのデータの受け取り](/docs/4.x/nesting#passing-props-to-children)
* [ルートパラメータへのアクセス](/docs/4.x/pages#accessing-route-parameters)

## ブート

`mount()`は非常に役立ちますが、コンポーネントのライフサイクルごとに１回しか実行されません。特定のコンポーネントに対し、サーバへのすべてのリクエストの開始時にロジックを実行したい場合もあります。

こうした場合、Livewireは、コンポーネントクラスを起動するたび（初期化時と後続のリクエストの両方で）実行するコンポーネントのセットアップコードを記述できる`boot()`メソッドを提供しています。

`boot()`メソッドは、リクエスト間で永続化しないprotectedプロパティの初期化などに役立ちます。以下は、protectedプロパティをEloquentモデルとして初期化する例です。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Attributes\Locked;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Locked]
    public $postId = 1;

    protected Post $post;

    public function boot() // [tl! highlight:3]
    {
        $this->post = Post::find($this->postId);
    }

    // …
};
```

この手法を使用することで、Livewireコンポーネント内のプロパティの初期化を完全に制御できます。

> [!tip] ほとんどの場合、算出プロパティを代わりに使用できます。
> 上記の手法は強力ですが、このユースケースを解決するには[Livewireの算出プロパティ](/docs/4.x/computed-properties)を使用する方が良いことがよくあります。

> [!warning] 常に機密性の高い公開プロパティをロックしてください。
> 上記のように、`#[Locked]`属性を`$postId`プロパティで使用しています。上記のようなシナリオで、クライアント側のユーザーが`$postId`プロパティを改竄できないようにする必要がある場合、プロパティを使用する前にプロパティの値を認可するか、`#[Locked]`をプロパティに追加して、プロパティが変更されないようにすることが重要です。
>
> 詳細については、[Locked属性のドキュメント](/docs/4.x/attribute-locked)を参照してください。


## 更新

クライアント側のユーザーは、さまざまな方法で公開プロパティを更新できます。最も一般的なのは、`wire:model`を使用して入力を変更することです。

Livewireは、公開プロパティの更新をインターセプトするための便利なフックを提供しています。これにより、値を設定する前に値をバリデーションまたは認可したり、プロパティが特定の形式で設定されていることを確認したりできます。

以下は、`updating`を使用して`$postId`プロパティの変更を防ぐ例です。

なお、この特定の例では、実際のアプリケーションでは上記の例のように[`#[Locked]`属性](/docs/4.x/attribute-locked)を使用する必要があります。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Exception;
use Livewire\Component;

new class extends Component {
    public $postId = 1;

    public function updating($property, $value)
    {
        // $property: 更新中のカレントプロパティの名前
        // $value: プロパティへ設定しようとしている値

        if ($property === 'postId') {
            throw new Exception;
        }
    }

    // …
};
```

上記の`updating()`メソッドは、プロパティを更新する前に実行され、無効な入力をキャッチしてプロパティの更新を防ぐことができます。以下は、`updated()`を使用してプロパティの値が一貫性を保つようにする例です。

```php
<?php // resources/views/components/user/⚡create.blade.php

use Livewire\Component;

new class extends Component {
    public $username = '';

    public $email = '';

    public function updated($property)
    {
        // $property: 更新したカレントプロパティの名前

        if ($property === 'username') {
            $this->username = strtolower($this->username);
        }
    }

    // …
};
```

これで、クライアント側で`$username`プロパティを更新するたびに、値が常に小文字になることを保証します。

更新時フックを使用するときは、多くの場合、特定のプロパティを対象とするため、Livewireでは、メソッド名の一部としてプロパティ名を直接指定できるようにしています。以下は上記と同じ例ですが、この手法を利用して書き直したものです。

```php
<?php // resources/views/components/user/⚡create.blade.php

use Livewire\Component;

new class extends Component {
    public $username = '';

    public $email = '';

    public function updatedUsername()
    {
        $this->username = strtolower($this->username);
    }

    // …
};
```

もちろん、この手法は`updating`フックにも適用できます。

### 配列

配列プロパティでは、変更する要素を指定するための追加の`$key`引数をこれらの関数へ渡します。

特定のキーではなく配列自体を更新する場合、`$key`引数はnullになることに注意してください。

```php
<?php // resources/views/components/preferences/⚡edit.blade.php

use Livewire\Component;

new class extends Component {
    public $preferences = [];

    public function updatedPreferences($value, $key)
    {
        // $value = 'dark'
        // $key   = 'theme'
    }

    // …
};
```

## ハイドレートとデハイドレート

HydrateとDehydrateは、あまり知られておらず、あまり利用されないフックです。ただし、特定のシナリオでは強力な効果を発揮します。

「dehydrate」および「hydrate」という用語は、Livewire コンポーネントをクライアント側のためにJSONへシリアル化し、その後のリクエストでPHPオブジェクトへ逆シリアル化することを指します。

Livewireのコードベースとドキュメント全体で、このプロセスを指すために「hydrate」および「dehydrate」という用語をよく使用します。これらの用語の詳細については、[ハイドレートに関するドキュメント](/docs/4.x/hydration)を参照してください。

`mount()`、`hydrate()`、および `dehydrate()`をすべて組み合わせて使用し、Eloquentモデルの代わりにカスタム[データ転送オブジェクト（DTO）](https://en.wikipedia.org/wiki/Data_transfer_object)を使用して、コンポーネントで投稿データを保存することをサポートする例を見てみましょう。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Component;

new class extends Component {
    public $post;

    public function mount($title, $content)
    {
        // 最初の初期リクエストの開始時に実行される

        $this->post = new PostDto([
            'title' => $title,
            'content' => $content,
        ]);
    }

    public function hydrate()
    {
        // すべての「後続」リクエストの開始時に実行される
        // これは、最初のリクエストでは実行されない（"mount"が実行される）

        $this->post = new PostDto($this->post);
    }

    public function dehydrate()
    {
        // すべてのリクエストの最後に実行される

        $this->post = $this->post->toArray();
    }

    // …
};
```

これで、アクションやコンポーネント内の他の場所から、プリミティブデータの代わりに、`PostDto`オブジェクトへアクセスできます。

上記の例は、主に`hydrate()`および`dehydrate()`フックの機能と性質を示しています。ただし、代わりに[Wireablesもしくはシンセサイザ](/docs/4.x/properties#supporting-custom-types)を使用して、これを行うことをお勧めします。

## レンダ

コンポーネントのBladeビューのレンダプロセスへフックしたい場合は、`rendering()`および`rendered()`フックを使用できます。

```php
<?php // resources/views/components/post/⚡index.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public function render()
    {
        return $this->view([
            'post' => Post::all(),
        ]);
    }

    public function rendering($view, $data)
    {
        // 指定したビューがレンダーされる前に実行する
        //
        // $view: レンダリングしようとしているビュー
        // $data: ビューへ提供するデータ
    }

    public function rendered($view, $html)
    {
        // 提供されたビューがレンダーされた後に実行する
        //
        // $view: レンダーしたビュー
        // $html: 最終的にレンダーしたHTML
    }

    // …
};
```

## 例外

エラーをインターセプトして捕捉することが役立つ場合があります。たとえば、エラーメッセージをカスタマイズしたり、特定の種類の例外を無視したりする場合などです。`exception()`フックを使用すると、これを行うことができます。`$error`に対してチェックを実行し、`$stopPropagation`パラメータを使用して問題を捕捉できます。
コードのそれ以上の実行を停止したい場合（早期リターン）に強力なパターンを実現することもでき、`validate()`のような内部メソッドはこの仕組みで動作しています。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Component;

new class extends Component {
    public function mount() // [tl! highlight:3]
    {
        $this->post = Post::find($this->postId);
    }

    public function exception($e, $stopPropagation) {
        if ($e instanceof NotFoundException) {
            $this->notify('Post is not found');
            $stopPropagation();
        }
    }

    // …
};
```

## トレイト内でのフックの使用

トレイトは、コンポーネント間でコードを再利用したり、単一のコンポーネントから専用のファイルにコードを抽出したりするのに役立つ方法です。

ライフサイクルのフックメソッドを宣言するときに、複数のトレイトが互いに競合するのを避けるために、Livewireは、フックメソッドに現在のトレイトの*キャメルケース*名をプレフィックスとして付けることをサポートしています。

これにより、複数のトレイトが同じライフサイクルフックを使用でき、競合するメソッド定義を回避できます。

以下は、`HasPostForm`という名前のトレイトを使用するコンポーネントの例です。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Component;

new class extends Component {
    use HasPostForm;

    // …
};
```

以下は、使用可能なすべてのプレフィックス付きフックを含む実際の`HasPostForm`トレイトです。

```php
trait HasPostForm
{
    public $title = '';

    public $content = '';

    public function mountHasPostForm()
    {
        // …
    }

    public function hydrateHasPostForm()
    {
        // …
    }

    public function bootHasPostForm()
    {
        // …
    }

    public function updatingHasPostForm()
    {
        // …
    }

    public function updatedHasPostForm()
    {
        // …
    }

    public function renderingHasPostForm()
    {
        // …
    }

    public function renderedHasPostForm()
    {
        // …
    }

    public function dehydrateHasPostForm()
    {
        // …
    }

    // …
}
```

## フォームオブジェクト内でフックを使う

Livewireのフォームオブジェクトはプロパティ更新フックをサポートしています。これらのフックは[コンポーネントの更新フック](#update)と同様に動作し、フォームオブジェクト内のプロパティが変更されたときにアクションを実行できます。

以下は、`PostForm`フォームオブジェクトを使用するコンポーネントの例です。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Component;

new class extends Component {
    public PostForm $form;

    // …
};
```

すべての利用可能なフックを含む`PostForm`フォームオブジェクトは次のとおりです。

```php
namespace App\Livewire\Forms;

use Livewire\Attributes\Validate;
use Livewire\Form;

class PostForm extends Form
{
    public $title = '';

    public $tags = [];

    public function updating($property, $value)
    {
        // …
    }

    public function updated($property, $value)
    {
        // …
    }

    public function updatingTitle($value)
    {
        // …
    }

    public function updatedTitle($value)
    {
        // …
    }

    public function updatingTags($value, $key)
    {
        // …
    }

    public function updatedTags($value, $key)
    {
        // …
    }

    // …
}
```

## 関連項目

- **[プロパティ](/docs/4.x/properties)** — mount()とboot()でプロパティを初期化する
- **[コンポーネント](/docs/4.x/components)** — コンポーネント作成時にフックが実行されるタイミングを理解する
- **[ページ](/docs/4.x/pages)** — mount()を使用してルートパラメータを受け取る
- **[ハイドレーション](/docs/4.x/hydration)** — hydrate()フックとdehydrate()フックを理解する
