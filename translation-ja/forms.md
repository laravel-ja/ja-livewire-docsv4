ほとんどのWebアプリケーションでフォームはバックボーンであるため、Livewireはフォームの構築に役立つ多くのユーティリティを提供しています。シンプルな入力要素の処理から、リアルタイムバリデーションやファイルアップロードのような複雑なものまで、Livewireには、開発を楽にし、ユーザーを喜ばせるシンプルでドキュメントが整備されたツールがあります。

それでは、詳しく見ていきましょう。

## フォームの送信

まず、`post.create` コンポーネントの非常にシンプルなフォームを見てみましょう。このフォームには2つのシンプルなテキスト入力と1つの送信ボタンがあり、フォームの状態と送信を管理するバックエンドのコードもあります。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public $title = '';

    public $content = '';

    public function save()
    {
        Post::create(
            $this->only(['title', 'content'])
        );

        session()->flash('status', 'Post successfully updated.');

        return $this->redirect('/posts');
    }
};
?>

<form wire:submit="save">
    <input type="text" wire:model="title">

    <input type="text" wire:model="content">

    <button type="submit">Save</button>
</form>
```

ご覧のとおり、上記のフォームで `wire:model`を使用して、パブリックな`$title`と`$content`プロパティを「結合(bind)」しています。これは、最も一般的に使用される、Livewireの強力な機能の１つです。

`$title`と`$content`の結合に加え、"Save"ボタンをクリックしたときに、`wire:submit`を使用して`submit`イベントをキャプチャし、`save()`アクションを呼び出しています。このアクションは、フォーム入力をデータベースへ永続化します。

データベースに新しい投稿を作成した後、ユーザーを投稿ページにリダイレクトし、新しい投稿を作成したことを示す「フラッシュ」メッセージを表示します。

### バリデーションの追加

不完全、または危険なユーザー入力を保存しないように、ほとんどのフォームは何らかの入力バリデーションを必要とします。

Livewireでは、バリデーションしたいプロパティの上に、`#[Validate]`属性を追加するだけで、フォームのバリデーションを簡単に行えます。

プロパティへ`#[Validate]`属性を添付すると、プロパティの値をサーバ側で更新するたびに、バリデーションルールを適用します。

`post.create` コンポーネントの `$title` と `$content` プロパティに基本的なバリデーションルールを追加しましょう。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Attributes\Validate; // [tl! highlight]
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Validate('required')] // [tl! highlight]
    public $title = '';

    #[Validate('required')] // [tl! highlight]
    public $content = '';

    public function save()
    {
        $this->validate(); // [tl! highlight]

        Post::create(
            $this->only(['title', 'content'])
        );

        return $this->redirect('/posts');
    }
};
```

さらに、Bladeテンプレートを修正して、ページにバリデーションエラーを表示しましょう。

```blade
<form wire:submit="save">
    <input type="text" wire:model="title">
    <div>
        @error('title') <span class="error">{{ $message }}</span> @enderror <!-- [tl! highlight] -->
    </div>

    <input type="text" wire:model="content">
    <div>
        @error('content') <span class="error">{{ $message }}</span> @enderror <!-- [tl! highlight] -->
    </div>

    <button type="submit">Save</button>
</form>
```

これで、ユーザーがフィールドに入力せずにフォームを送信しようとすると、ポストを保存する前にどのフィールドが必要かを示すバリデーションメッセージを表示します。

Livewireにはさらに多くのバリデーション機能があります。詳細については、[バリデーションの専用ドキュメントページ](/docs/4.x/validation)をご覧ください。

### フォームオブジェクトの抽出

大規模なフォームを扱っていて、そのプロパティ、バリデーションロジックなどをすべて別のクラスに抽出したい場合、Livewireはフォームオブジェクトを提供します。

フォームオブジェクトを使用すると、コンポーネント間でフォームロジックを再利用でき、フォーム関連のコードをすべて別のクラスにグループ化することで、コンポーネントクラスをよりクリーンに保てます。

フォームクラスを手作業で作成することも、便利なartisanコマンドを使用することもできます。

```shell
php artisan livewire:form PostForm
```

上記のコマンドは、`app/Livewire/Forms/PostForm.php`ファイルを作成します。

`post.create` コンポーネントを書き換えて、`PostForm` クラスを使用するようにしましょう。

```php
<?php

namespace App\Livewire\Forms;

use Livewire\Attributes\Validate;
use Livewire\Form;

class PostForm extends Form
{
    #[Validate('required|min:5')]
    public $title = '';

    #[Validate('required|min:5')]
    public $content = '';
}
```

```php
<?php // resources/views/components/post/⚡create.blade.php

use App\Livewire\Forms\PostForm;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public PostForm $form; // [tl! highlight]

    public function save()
    {
        $this->validate();

        Post::create(
            $this->form->only(['title', 'content']) // [tl! highlight]
        );

        return $this->redirect('/posts');
    }
};
```

```blade
<form wire:submit="save">
    <input type="text" wire:model="form.title">
    <div>
        @error('form.title') <span class="error">{{ $message }}</span> @enderror
    </div>

    <input type="text" wire:model="form.content">
    <div>
        @error('form.content') <span class="error">{{ $message }}</span> @enderror
    </div>

    <button type="submit">Save</button>
</form>
```

必要に応じて、ポスト作成ロジックをフォームオブジェクトに抽出することもできます。

```php
<?php

namespace App\Livewire\Forms;

use Livewire\Attributes\Validate;
use App\Models\Post;
use Livewire\Form;

class PostForm extends Form
{
    #[Validate('required|min:5')]
    public $title = '';

    #[Validate('required|min:5')]
    public $content = '';

    public function store() // [tl! highlight:5]
    {
        $this->validate();

        Post::create($this->only(['title', 'content']));
    }
}
```

これで、コンポーネントから`$this->form->store()`を呼び出せます。

```php
<?php // resources/views/components/post/⚡create.blade.php

use App\Livewire\Forms\PostForm;
use Livewire\Component;

new class extends Component {
    public PostForm $form;

    public function save()
    {
        $this->form->store(); // [tl! highlight]

        return $this->redirect('/posts');
    }

    // …
};
```

このフォームオブジェクトを、作成フォームと更新フォームの両方で使用したい場合は、両方のユースケースに対応できるよう簡単に調整できます。

同じフォームオブジェクトを `post.edit` コンポーネントで使用し、初期データを設定する場合の例を次に示します。

```php
<?php // resources/views/components/post/⚡edit.blade.php

use App\Livewire\Forms\PostForm;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public PostForm $form;

    public function mount(Post $post)
    {
        $this->form->setPost($post);
    }

    public function save()
    {
        $this->form->update();

        return $this->redirect('/posts');
    }
};
```

```php
<?php

namespace App\Livewire\Forms;

use Livewire\Attributes\Validate;
use Livewire\Form;
use App\Models\Post;

class PostForm extends Form
{
    public ?Post $post;

    #[Validate('required|min:5')]
    public $title = '';

    #[Validate('required|min:5')]
    public $content = '';

    public function setPost(Post $post)
    {
        $this->post = $post;

        $this->title = $post->title;

        $this->content = $post->content;
    }

    public function store()
    {
        $this->validate();

        Post::create($this->only(['title', 'content']));
    }

    public function update()
    {
        $this->validate();

        $this->post->update(
            $this->only(['title', 'content'])
        );
    }
}
```

ご覧のとおり、`setPost()`メソッドを`PostForm`オブジェクトに追加しました。これは、必要に応じて既存データでフォームを埋められるようにするとともに、後で使用できるようフォームオブジェクトにポストを保持するためです。また、既存のポストを更新するための`update()`メソッドも追加しました。

フォームオブジェクトはLivewireで必須ではありませんが、コンポーネントを反復的な定型コードから解放するための優れた抽象化を提供します。

### フォームフィールドのリセット

フォームオブジェクトを使用している場合、送信後にフォームをリセットしたい場合があります。これは、`reset()`メソッドを呼び出すことで実行します。

```php
<?php

namespace App\Livewire\Forms;

use Livewire\Attributes\Validate;
use App\Models\Post;
use Livewire\Form;

class PostForm extends Form
{
    #[Validate('required|min:5')]
    public $title = '';

    #[Validate('required|min:5')]
    public $content = '';

    // …

    public function store()
    {
        $this->validate();

        Post::create($this->only(['title', 'content']));

        $this->reset(); // [tl! highlight]
    }
}
```

`reset()`メソッドにプロパティ名を渡すことで、特定のプロパティをリセットすることもできます。

```php
$this->reset('title');

// または、一度に複数を...

$this->reset(['title', 'content']);
```

`reset()` は各プロパティをフォームクラスで宣言した状態に戻します。型付きプロパティにデフォルト値がない場合、リセット後は未初期化になります。リセット直後に読み取りやレンダが必要なフィールドには、デフォルト値を設定してください。

```php
public string $title = '';

public ?string $subtitle = null;
```

または、`reset()` を呼び出した後、読み取る前にプロパティを代入してください。

### フォームフィールドの取得

あるいは、`pull()`メソッドを使用して、フォームのプロパティを取得し、同時にリセットできます。

```php
<?php

namespace App\Livewire\Forms;

use Livewire\Attributes\Validate;
use App\Models\Post;
use Livewire\Form;

class PostForm extends Form
{
    #[Validate('required|min:5')]
    public $title = '';

    #[Validate('required|min:5')]
    public $content = '';

    // …

    public function store()
    {
        $this->validate();

        Post::create(
            $this->pull() // [tl! highlight]
        );
    }
}
```

`pull()`メソッドにプロパティ名を渡し、特定のプロパティを取得することもできます。

```php
// リセットする前に値を返す
$this->pull('title');

 // リセットする前にプロパティのキーと値の配列を返す
$this->pull(['title', 'content']);
```

### Ruleオブジェクトの使用

Laravelの`Rule`オブジェクトが必要な、より高度なバリデーションのシナリオがある場合は、代わりに`rules()`メソッドを定義して、次のようにバリデーションルールを宣言できます。

```php
<?php

namespace App\Livewire\Forms;

use Illuminate\Validation\Rule;
use App\Models\Post;
use Livewire\Form;

class PostForm extends Form
{
    public ?Post $post;

    public $title = '';

    public $content = '';

    protected function rules()
    {
        return [
            'title' => [
                'required',
                Rule::unique('posts')->ignore($this->post), // [tl! highlight]
            ],
            'content' => 'required|min:5',
        ];
    }

    // …

    public function update()
    {
        $this->validate();

        $this->post->update($this->only(['title', 'content']));

        $this->reset();
    }
}
```

`#[Validate]`の代わりに`rules()`メソッドを使用する場合、Livewireは、プロパティを更新するたびにではなく、`$this->validate()`を呼び出すときにのみバリデーションルールを実行します。

リアルタイムバリデーションなど、Livewireにリクエストごとに特定のフィールドを検証させたいその他のシナリオの場合は、次のようにルールを指定せずに`#[Validate]`を使用できます。

```php
<?php

namespace App\Livewire\Forms;

use Livewire\Attributes\Validate;
use Illuminate\Validation\Rule;
use App\Models\Post;
use Livewire\Form;

class PostForm extends Form
{
    public ?Post $post;

    #[Validate] // [tl! highlight]
    public $title = '';

    public $content = '';

    protected function rules()
    {
        return [
            'title' => [
                'required',
                Rule::unique('posts')->ignore($this->post),
            ],
            'content' => 'required|min:5',
        ];
    }

    // …

    public function update()
    {
        $this->validate();

        $this->post->update($this->only(['title', 'content']));

        $this->reset();
    }
}
```

これで、フォームを送信する前に `$title` プロパティを更新すると（[`wire:model.live.blur`](/docs/4.x/wire-model#updating-on-blur-event) を使用する場合など）、`$title` のバリデーションを実行します。

### ローディングインジケーターの表示

デフォルトでLivewireは、フォームの送信中に送信ボタンを自動的に無効にし、入力を`readonly`としてマークし、最初の送信を処理している間、ユーザーがフォームを再度送信するのを防ぎます。

ただし、アプリケーションのUIに追加の工夫がないと、ユーザーがこの「ローディング」状態を検出するのは難しくなります。

`wire:loading`を介して「保存」ボタンに小さなローディングスピナーを追加して、フォームを送信していることをユーザーが理解できるようにする例を次に示します。

```blade
<button type="submit">
    Save

    <div wire:loading>
        <svg>...</svg> <!-- SVGローディングスピナー -->
    </div>
</button>
```

または、TailwindとLivewireの自動 `data-loading` 属性を使用して、マークアップをすっきりさせることもできます。

```blade
<button type="submit">
    <span class="in-data-loading:hidden">Save</span>
    <span class="not-in-data-loading:hidden">
        <svg>...</svg> <!-- SVGローディングスピナー -->
    </span>
</button>
```

[ローディング状態の詳細はこちら →](/docs/4.x/loading-states)

## ライブ更新フィールド

デフォルトでは、Livewireはフォームを送信するとき（または他の[アクション](/docs/4.x/actions)を呼び出すとき）にのみネットワークリクエストを送信し、フォームの入力中は送信しません。

たとえば、`post.create` コンポーネントを見てください。ユーザーが入力するときに「title」入力フィールドがバックエンドの `$title` プロパティと同期していることを確認したい場合は、次のように `wire:model` に `.live` 修飾子を追加します。

```blade
<input type="text" wire:model.live="title">
```

これで、ユーザーがこのフィールドに入力すると、`$title`を更新するためにネットワークリクエストをサーバに送信します。これは、ユーザーが検索ボックスに入力するときにデータセットをフィルタリングするリアルタイム検索などに役立ちます。

## *blur*時にのみフィールドを更新する

ほとんどの場合、リアルタイムのフォームフィールドの更新には`wire:model.live`で問題ありません。ただし、テキスト入力ではネットワークリソースを過剰に消費する可能性があります。

ユーザーがタイプしたときにネットワークリクエストを送信する代わりに、ユーザーがテキスト入力から「タブ」で移動したとき（入力を「ぼかす（blur）」とも呼びます）にのみリクエストを送信したい場合は、代わりに`.blur`修飾子を使用します。

```blade
<input type="text" wire:model.live.blur="title" >
```

これで、サーバ上のコンポーネントクラスを、ユーザーがタブを押すか、テキスト入力からクリックで離れるまで更新しません。

## リアルタイムバリデーション

ユーザーがフォームに入力している最中にバリデーションエラーを表示したい場合があります。この方法なら、フォーム全体の入力が完了するのを待たずに、問題があることを早期に警告できます。

Livewireは、これらを自動的に処理します。`wire:model`で`.live`または`.blur`を使用することにより、Livewireはユーザーがフォームに入力するときにネットワークリクエストを送信します。これらの各ネットワークリクエストは、各プロパティを更新する前に、適切なバリデーションルールを実行します。バリデーションが失敗した場合、サーバ上でプロパティを更新せず、ユーザーにバリデーションメッセージを表示します。

```blade
<input type="text" wire:model.live.blur="title">

<div>
    @error('title') <span class="error">{{ $message }}</span> @enderror
</div>
```

```php
#[Validate('required|min:5')]
public $title = '';
```

これで、ユーザーが"title"入力欄に３文字だけ入力し、フォームの次の入力欄をクリックした場合、そのフィールドには最低５文字が必要であることを示すバリデーションメッセージを表示します。

詳細については、[バリデーションのドキュメントページ](/docs/4.x/validation)をご覧ください。

## リアルタイムフォームの保存

ユーザーが「送信」をクリックするまで待たずに、フォームを埋めているときに自動保存する場合は、Livewireの`updated()`フックを使用してこれを行えます。

```php
<?php // resources/views/components/post/⚡edit.blade.php

use Livewire\Attributes\Validate;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public Post $post;

    #[Validate('required')]
    public $title = '';

    #[Validate('required')]
    public $content = '';

    public function mount(Post $post)
    {
        $this->post = $post;
        $this->title = $post->title;
        $this->content = $post->content;
    }

    public function updated($name, $value) // [tl! highlight:5]
    {
        $this->post->update([
            $name => $value,
        ]);
    }
};
?>

<form wire:submit>
    <input type="text" wire:model.live.blur="title">
    <div>
        @error('title') <span class="error">{{ $message }}</span> @enderror
    </div>

    <input type="text" wire:model.live.blur="content">
    <div>
        @error('content') <span class="error">{{ $message }}</span> @enderror
    </div>
</form>
```

上記の例では、ユーザーがフィールドの入力を終えると（クリックまたはタブで次のフィールドへ移動すると）、ネットワークリクエストを送信し、コンポーネント上のそのプロパティを更新します。クラス上でプロパティを更新するとすぐに、その特定のプロパティ名と新しい値に対して`updated()`フックを呼び出します。

このフックを使用して、データベース内のその特定のフィールドのみ更新できます。

さらに、そうしたプロパティに`#[Validate]`属性がアタッチされているため、プロパティを更新して`updated()`フックを呼び出す前に、バリデーションルールを実行します。

「updated」ライフサイクルフックやその他のフックの詳細については、[ライフサイクルフックのドキュメント](/docs/4.x/lifecycle-hooks)をご覧ください。

## ダーティインジケーターの表示

上記で説明したリアルタイム保存のシナリオでは、フィールドをまだデータベースへ永続化していないことをユーザーへ示すと役立つ場合があります。

たとえば、ユーザーが `post.edit` ページにアクセスし、テキスト入力で投稿のタイトルを変更し始めた場合、特にフォームの下部に「Save」ボタンがない場合は、タイトルを実際にデータベースで更新しているタイミングがわかりにくいかもしれません。

Livewireは、入力値がサーバ側のコンポーネントと異なる場合に、要素を切り替えたり、クラスを変更したりできる`wire:dirty`ディレクティブを提供しています。

```blade
<input type="text" wire:model.live.blur="title" wire:dirty.class="border-yellow">
```

上記の例では、ユーザーが入力フィールドに入力すると、フィールドの周りに黄色の境界線が表示されます。ユーザーがタブで移動すると、ネットワークリクエストを送信し、境界線が消えます。これは、入力を永続化し、「ダーティ（dirty）」ではなくなったことを示します。

要素全体の表示を切り替えたいときは、`wire:dirty`を`wire:target`と組み合わせて使用​​することで実現できます。`wire:target`は、「ダーティ」状態を監視するデータの部分を指定するために使用します。この場合、"title"フィールドです。

```blade
<input type="text" wire:model="title">

<div wire:dirty wire:target="title">未保存…</div>
```

## 入力のデバウンス

テキスト入力で`.live`を使用する場合に、ネットワークリクエストを送信する頻度をより細かく制御したい場合があります。デフォルトでは、入力に"250ms"のデバウンスを適用します。ただし、`.debounce`修飾子を使用して、これをカスタマイズできます。

```blade
<input type="text" wire:model.live.debounce.150ms="title" >
```

フィールドに`.debounce.150ms`を追加したため、このフィールドの入力更新を処理する際に、より短い"150ms"のデバウンスを使用します。言い換えれば、ユーザーが入力すると、ユーザーが少なくとも150ミリ秒間入力を停止した場合にのみ、ネットワークリクエストを送信します。

## 入力のスロットリング

前述のように、フィールドに入力デバウンスを適用すると、ユーザーが一定時間入力を停止するまでネットワークリクエストを送信しません。これは、ユーザーが長いメッセージをタイプし続けると、ユーザーが完了するまでネットワークリクエストを送信しないことを意味します。

場合によっては、これは望ましい動作ではなく、ユーザーが入力を終えたときや中断したときではなく、入力している最中にリクエストを送信したいこともあります。

このような場合は、代わりに`.throttle`を使用して、ネットワークリクエストを送信する時間間隔を指定できます。

```blade
<input type="text" wire:model.live.throttle.150ms="title" >
```

上記の例では、ユーザーが"title"フィールドへ継続的に入力していると、ユーザーが完了するまで150ミリ秒ごとにネットワークリクエストを送信します。

## 入力フィールドを Blade コンポーネントに抽出する

これまで見てきた `post.create` のような小さなコンポーネントでも、バリデーションメッセージやラベルなど、フォームフィールドの定型的なコードを多く重複してしまいます。

このような反復的なUI要素をアプリケーション全体で共有する専用の[Bladeコンポーネント](https://laravel.com/docs/blade#components)へ抽出すると便利でしょう。

たとえば、以下は `post.create` コンポーネントの元のBladeテンプレートです。次の2つのテキスト入力を専用のBladeコンポーネントに抽出します。

```blade
<form wire:submit="save">
    <input type="text" wire:model="title"> <!-- [tl! highlight:3] -->
    <div>
        @error('title') <span class="error">{{ $message }}</span> @enderror
    </div>

    <input type="text" wire:model="content"> <!-- [tl! highlight:3] -->
    <div>
        @error('content') <span class="error">{{ $message }}</span> @enderror
    </div>

    <button type="submit">Save</button>
</form>
```

`<x-input-text>`という名前の、再利用可能なBladeコンポーネントを抽出した後、テンプレートは次のようになります。

```blade
<form wire:submit="save">
    <x-input-text name="title" wire:model="title" /> <!-- [tl! highlight] -->

    <x-input-text name="content" wire:model="content" /> <!-- [tl! highlight] -->

    <button type="submit">Save</button>
</form>
```

次に、`x-input-text` コンポーネントのソースを以下に示します。

```blade
<!-- resources/views/components/input-text.blade.php -->

@props(['name'])

<input type="text" name="{{ $name }}" {{ $attributes }}>

<div>
    @error($name) <span class="error">{{ $message }}</span> @enderror
</div>
```

ご覧のとおり、反復的なHTMLを取り出し、専用のBladeコンポーネント内に配置しました。

Bladeコンポーネントの大部分は、元のコンポーネントから抽出したHTMLだけで構成されています。ただし、以下の２つを追加しました。

* `@props` ディレクティブ
* 入力に対する`{{ $attributes }}`ステートメント

これらの追加について説明しましょう。

`@props(['name'])`を使用して`name`を「プロパティ」として指定することにより、Blade に次のように指示しています。このコンポーネントに"name"という属性を設定した場合は、その値を取得して、このコンポーネント内で`$name`として利用できるようにします。

明示的な目的を持たない他の属性には、`{{ $attributes }}`ステートメントを使用しました。これは「属性転送」、つまり、Bladeコンポーネントで記述したすべてのHTML属性を取得し、コンポーネント内の要素に転送するために使用します。

これにより、`wire:model="title"`や、その他の`disabled`、`class="..."`、`required`などの追加属性を、実際の`<input>`要素へ確実に転送するようになります。

### カスタム フォーム コントロール

前の例では、ネイティブHTML入力要素であるかのように使用できる再利用可能なBladeコンポーネントへ入力要素を「ラップ」しました。

このパターンは非常に便利です。ただし、(基になるネイティブ入力要素なしで)入力コンポーネント全体を最初から作成したい場合でも、`wire:model`を使用してその値をLivewireプロパティに結合できるようにしたい場合もあるでしょう。

たとえば、Alpineで記述した単純な「カウンター」入力である`<x-input-counter />`コンポーネントを作成すると想像してください。

Bladeコンポーネントを作成する前に、参照として、単純な純粋なAlpineの「カウンター」コンポーネントを見てみましょう。

```blade
<div x-data="{ count: 0 }">
    <button x-on:click="count--">-</button>

    <span x-text="count"></span>

    <button x-on:click="count++">+</button>
</div>
```

ご覧のとおり、上記のコンポーネントは、その数値を増減させる2つのボタンとともに数値を表示します。

ここで、このコンポーネントを`<x-input-counter />`という Blade コンポーネントに抽出し、次のようにコンポーネント内で使用したいと想像してください。

```blade
<x-input-counter wire:model="quantity" />
```

このコンポーネントの作成はとても簡単です。カウンターのHTMLを取得し、`resources/views/components/input-counter.blade.php`のようなBladeコンポーネントテンプレート内に配置します。

ただし、`wire:model="quantity"`で動作させ、LivewireコンポーネントからAlpineコンポーネント内の"count"へデータを簡単に結合できるようにするには、もう1つ手順が必要です。

以下のコンポーネントのソースをご覧ください。

```blade
<!-- resources/view/components/input-counter.blade.php -->

<div x-data="{ count: 0 }" x-modelable="count" {{ $attributes}}>
    <button x-on:click="count--">-</button>

    <span x-text="count"></span>

    <button x-on:click="count++">+</button>
</div>
```

ご覧のとおり、このHTMLに関する唯一の異なる点は、`x-modelable="count"`と`{{ $attributes }}`です。

`x-modelable`は、特定のデータを外部からバインドできるようにするためのAlpineのユーティリティです。[Alpineのドキュメントに、このディレクティブに関する詳細情報があります。](https://alpinejs.dev/directives/modelable)

`{{ $attributes }}`は前述したように、外部からBladeコンポーネントへ渡した属性を転送します。この場合、`wire:model`ディレクティブを転送します。

`{{ $attributes }}`のため、HTMLをブラウザへレンダすると、`wire:model="quantity"`を、以下のようにAlpineコンポーネントのルート`<div>`上の`x-modelable="count"`とともにレンダします。

```blade
<div x-data="{ count: 0 }" x-modelable="count" wire:model="quantity">
```

`x-modelable="count"`は、`x-model`または`wire:model`ステートメントを探し、"count"を結合先のデータとして使用するようにAlpineへ指示します。

`x-modelable`は`wire:model`と`x-model`の両方で動作するため、このBladeコンポーネントをLivewireとAlpineのどちらのコンテキストでも同じように使用できます。このBladeコンポーネントを純粋なAlpineコンテキストで使用する例を次に示します。

```blade
<x-input-counter x-model="quantity" />
```

アプリケーションでカスタム入力要素を作成することは非常に強力ですが、LivewireとAlpineが提供するユーティリティと、それらが相互にどのように連携するかをより深く理解する必要があります。

## 関連項目

- **[バリデーション](/docs/4.x/validation)** — リアルタイムのフィードバックでフォーム入力を検証する
- **[wire:model](/docs/4.x/wire-model)** — フォーム入力をコンポーネントプロパティにバインドする
- **[ファイルアップロード](/docs/4.x/uploads)** — フォームでのファイルアップロードを処理する
- **[アクション](/docs/4.x/actions)** — アクションでフォーム送信を処理する
- **[ローディング状態](/docs/4.x/loading-states)** — フォーム送信中のローディングインジケーターを表示する
