Livewire は、ユーザーの入力を検証し、フィードバックを提供するプロセスを可能な限り快適にすることを目指しています。Laravel のバリデーション機能を基盤とすることで、Livewire は既存の知識を活用しつつ、リアルタイムバリデーションのような堅牢な追加機能も提供します。

以下は、Livewire での最も基本的なバリデーションワークフローを示す `CreatePost` コンポーネントの例です。

```php
<?php

namespace App\Livewire;

use Livewire\Component;
use App\Models\Post;

class CreatePost extends Component
{
	public $title = '';

    public $content = '';

    public function save()
    {
        $validated = $this->validate([ // [tl! highlight:3]
			'title' => 'required|min:3',
			'content' => 'required|min:3',
        ]);

		Post::create($validated);

		return redirect()->to('/posts');
    }

    public function render()
    {
        return view('livewire.create-post');
    }
}
```

```blade
<form wire:submit="save">
	<input type="text" wire:model="title">
    <div>@error('title') {{ $message }} @enderror</div>

	<textarea wire:model="content"></textarea>
    <div>@error('content') {{ $message }} @enderror</div>

	<button type="submit">Save</button>
</form>
```

ご覧のとおり、Livewire はコンポーネントのプロパティを検証するために呼び出すことができる `validate()` メソッドを提供します。このメソッドは検証済みのデータセットを返すので、そのデータをデータベースに安全に挿入できます。

フロントエンドでは、Laravel の既存の Blade ディレクティブを使用して、検証メッセージをユーザーに表示できます。

詳細については、[Blade でのバリデーションエラーのレンダリングに関する Laravel のドキュメント](https://laravel.com/docs/blade#validation-errors)を参照してください。

## Validate 属性

コンポーネントの検証ルールをプロパティの隣に直接記述したい場合は、Livewire の `#[Validate]` 属性を使用できます。

`#[Validate]` を使用して検証ルールをプロパティに関連付けることにより、Livewire は各更新の前にプロパティの検証ルールを自動的に実行します。ただし、更新していないプロパティも検証するために、データベースにデータを永続化する前に、`$this->validate()` を実行する必要があります。

```php
use Livewire\Attributes\Validate;
use Livewire\Component;
use App\Models\Post;

class CreatePost extends Component
{
    #[Validate('required|min:3')] // [tl! highlight]
	public $title = '';

    #[Validate('required|min:3')] // [tl! highlight]
    public $content = '';

    public function save()
    {
        $this->validate();

		Post::create([
            'title' => $this->title,
            'content' => $this->content,
		]);

		return redirect()->to('/posts');
    }

    // …
}
```

> [!info] Validate 属性は Rule オブジェクトをサポートしていません
> PHP 属性は、プレーンな文字列や配列などの特定の構文に制限されています。Laravel の Rule オブジェクト (`Rule::exists(...)`) のようなランタイム構文を使用したい場合は、代わりにコンポーネントで [`rules()` メソッドを定義](#defining-a-rules-method) してください。
>
> 詳細については、[Livewire での Laravel Rule オブジェクトの使用](#using-laravel-rule-objects)に関するドキュメントを参照してください。

プロパティを検証するタイミングをより細かく制御したい場合は、`#[Validate]` 属性に `onUpdate: false` パラメータを渡すことができます。これにより、自動検証が無効になり、代わりに `$this->validate()` メソッドを使用してプロパティを手作業で検証することを想定します。

```php
use Livewire\Attributes\Validate;
use Livewire\Component;
use App\Models\Post;

class CreatePost extends Component
{
    #[Validate('required|min:3', onUpdate: false)]
	public $title = '';

    #[Validate('required|min:3', onUpdate: false)]
    public $content = '';

    public function save()
    {
        $validated = $this->validate();

		Post::create($validated);

		return redirect()->to('/posts');
    }

    // …
}
```

### カスタム属性名

Laravel が検証メッセージに挿入する属性名をカスタマイズしたい場合は、`as: ` パラメータを使用します。

```php
use Livewire\Attributes\Validate;

#[Validate('required', as: 'date of birth')]
public $dob;
```

上記のコードスニペットで検証が失敗した場合、Laravel は検証メッセージのフィールド名として "dob" の代わりに "date of birth" を使用します。Laravel が生成するメッセージは "The date of birth field is required" になり、"The dob field is required" にはなりません。

### カスタム検証メッセージ

Laravel の検証メッセージをバイパスして、独自のメッセージに置き換えるには、`#[Validate]` 属性で `message: ` パラメータを使用します。

```php
use Livewire\Attributes\Validate;

#[Validate('required', message: 'Please provide a post title')]
public $title;
```

これで、このプロパティの検証が失敗すると、メッセージは "The title field is required" ではなく "Please provide a post title" になります。

異なるルールに異なるメッセージを追加したい場合は、複数の `#[Validate]` 属性を簡単に指定できます。

```php
#[Validate('required', message: 'Please provide a post title')]
#[Validate('min:3', message: 'This title is too short')]
public $title;
```

### ローカライゼーションのオプトアウト

デフォルトでは、Livewire はルールメッセージと属性を、Laravel の翻訳ヘルパ `trans()` を使用してローカライズします。

`#[Validate]` 属性に `translate: false` パラメータを渡すことで、ローカライゼーションをオプトアウトできます。

```php
#[Validate('required', message: 'Please provide a post title', translate: false)]
public $title;
```

### カスタムキー

`#[Validate]` 属性を使用してプロパティに直接検証ルールを適用する場合、Livewire は検証キーがプロパティ自体の名前であると想定します。ただし、検証キーをカスタマイズしたい場合があります。

たとえば、配列プロパティとその子に対して個別の検証ルールを指定したい場合があります。この場合、検証ルールを `#[Validate]` 属性の最初の引数として渡す代わりに、キーと値のペアの配列を渡すことができます。

```php
#[Validate([
    'todos' => 'required',
    'todos.*' => [
        'required',
        'min:3',
        new Uppercase,
    ],
])]
public $todos = [];
```

これで、ユーザーが `$todos` を更新するか、`validate()` メソッドを呼び出すと、これらの検証ルールを両方とも適用します。

## フォームオブジェクト

Livewire コンポーネントにプロパティと検証ルールを追加するにつれて、過密に感じ始めることがあります。この問題を軽減し、コードの再利用に役立つ抽象化を提供するために、Livewire の *フォームオブジェクト* を使用して、プロパティと検証ルールを保存できます。

以下は同じ `CreatePost` の例ですが、プロパティとルールを `PostForm` という専用のフォームオブジェクトに抽出しています。

```php
<?php

namespace App\Livewire\Forms;

use Livewire\Attributes\Validate;
use Livewire\Form;

class PostForm extends Form
{
    #[Validate('required|min:3')]
	public $title = '';

    #[Validate('required|min:3')]
    public $content = '';
}
```

上記の `PostForm` は、`CreatePost` コンポーネントのプロパティとして定義できるようになりました。

```php
<?php

namespace App\Livewire;

use App\Livewire\Forms\PostForm;
use Livewire\Component;
use App\Models\Post;

class CreatePost extends Component
{
    public PostForm $form;

    public function save()
    {
		Post::create(
    		$this->form->all()
    	);

		return redirect()->to('/posts');
    }

    // …
}
```

ご覧のとおり、各プロパティを個別にリストする代わりに、フォームオブジェクトの `->all()` メソッドを使用してすべてのプロパティ値を取得できます。

また、テンプレートでプロパティ名を参照する場合は、各インスタンスの前に `form.` を付ける必要があります。

```blade
<form wire:submit="save">
	<input type="text" wire:model="form.title">
    <div>@error('form.title') {{ $message }} @enderror</div>

	<textarea wire:model="form.content"></textarea>
    <div>@error('form.content') {{ $message }} @enderror</div>

	<button type="submit">Save</button>
</form>
```

フォームオブジェクトを使用する場合、Livewire は `#[Validate]` 属性の検証を、プロパティが更新されるたびに実行します。ただし、属性で `onUpdate: false` を指定してこの動作を無効にした場合は、`$this->form->validate()` を使用してフォームオブジェクトの検証を手作業で実行できます。

```php
public function save()
{
    Post::create(
        $this->form->validate()
    );

    return redirect()->to('/posts');
}
```

フォームオブジェクトは、多くの大規模なデータセットに役立つ抽象化であり、それをさらに強力にするさまざまな追加機能を備えています。詳細については、包括的な[フォームオブジェクトのドキュメント](/docs/4.x/forms#extracting-a-form-object)をご覧ください。

## リアルタイムバリデーション

リアルタイムバリデーションとは、フォームの送信を待つ代わりに、ユーザーがフォームに入力する際に入力を検証することを指す用語です。

Livewire プロパティで直接 `#[Validate]` 属性を使用すると、ネットワークリクエストを送信してサーバ上のプロパティの値を更新するたびに、指定された検証ルールを適用します。

これは、特定の入力でユーザーにリアルタイムバリデーションエクスペリエンスを提供するために、追加のバックエンド作業は必要ないことを意味します。必要なのは、`wire:model.live` または `wire:model.live.blur` を使用して、フィールドに入力したときにネットワークリクエストをトリガーするように Livewire に指示することだけです。

以下の例では、テキスト入力に `wire:model.live.blur` を追加しています。これで、ユーザーがフィールドに入力し、その後タブ移動やクリックでフィールドから離れると、更新された値でネットワークリクエストをトリガーし、検証ルールを実行します。

```blade
<form wire:submit="save">
    <input type="text" wire:model.live.blur="title">

    <!-- -->
</form>
```

`#[Validate]` 属性の代わりに `rules()` メソッドを使用してプロパティの検証ルールを宣言する場合でも、パラメータなしで #[Validate] 属性を含めることで、リアルタイムバリデーションの動作を維持できます。

```php
use Livewire\Attributes\Validate;
use Livewire\Component;
use App\Models\Post;

class CreatePost extends Component
{
    #[Validate] // [tl! highlight]
	public $title = '';

    public $content = '';

    protected function rules()
    {
        return [
            'title' => 'required|min:5',
            'content' => 'required|min:5',
        ];
    }

    public function save()
    {
        $validated = $this->validate();

		Post::create($validated);

		return redirect()->to('/posts');
    }
```

上記の例では、`#[Validate]` が空であっても、プロパティを更新するたびに `rules()` が提供するフィールドのバリデーションを実行するよう Livewire に指示します。

## エラーメッセージのカスタマイズ

Laravelは、初期設定で、`$title`プロパティに`required`ルールが設定されている場合、「The title field is required.（タイトルフィールドは必須です）」のような適切なバリデーションメッセージを提供します。

ただし、アプリケーションやユーザーに合わせて、これらのエラーメッセージの言語をカスタマイズする必要がある場合があります。

### カスタム属性名

検証するプロパティの名前が、ユーザーに表示するのに適していない場合があります。たとえば、アプリに「生年月日」を表す`dob`という名前のデータベースフィールドがある場合、「The dob field is required（dobフィールドは必須です）」ではなく、「The date of birth field is required（生年月日フィールドは必須です）」とユーザーに表示したい場合があります。

Livewireでは、`as:`パラメータを使用して、プロパティの代替名を指定できます。

```php
use Livewire\Attributes\Validate;

#[Validate('required', as: 'date of birth')]
public $dob = '';
```

これで、`required`バリデーションルールが失敗した場合、エラーメッセージは「The dob field is required.（dobフィールドは必須です）」ではなく、「The date of birth field is required.（生年月日フィールドは必須です）」と表示されます。

### カスタムメッセージ

プロパティ名のカスタマイズだけでは不十分な場合は、`message:`パラメータを使用して、バリデーションメッセージ全体をカスタマイズできます。

```php
use Livewire\Attributes\Validate;

#[Validate('required', message: 'Please fill out your date of birth.')]
public $dob = '';
```

メッセージをカスタマイズするルールが複数ある場合は、次のように、それぞれに完全に独立した`#[Validate]`属性を使用することをお勧めします。

```php
use Livewire\Attributes\Validate;

#[Validate('required', message: 'Please enter a title.')]
#[Validate('min:5', message: 'Your title is too short.')]
public $title = '';
```

`#[Validate]`属性の配列構文を使用する場合は、次のようにカスタム属性とメッセージを指定できます。

```php
use Livewire\Attributes\Validate;

#[Validate([
    'titles' => 'required',
    'titles.*' => 'required|min:5',
], message: [
    'required' => 'The :attribute is missing.',
    'titles.required' => 'The :attribute are missing.',
    'min' => 'The :attribute is too short.',
], attribute: [
    'titles.*' => 'title',
])]
public $titles = [];
```

## `rules()`メソッドの定義

Livewireの`#[Validate]`属性の代替として、コンポーネントに`rules()`という名前のメソッドを定義し、フィールドと対応するバリデーションルールのリストを返すことができます。これは、PHP 属性がサポートしていないランタイム構文（たとえば、Laravelの`Rule::password()`のようなルールオブジェクト）を使用しようとしている場合に役立ちます。

Livewire は、コンポーネント内で`$this->validate()`を実行するときに、これらのルールを適用します。`messages()`関数と`validationAttributes()`関数も定義できます。

次に例を示します。

```php
use Livewire\Component;
use App\Models\Post;
use Illuminate\Validation\Rule;

class CreatePost extends Component
{
	public $title = '';

    public $content = '';

    protected function rules() // [tl! highlight:6]
    {
        return [
            'title' => Rule::exists('posts', 'title'),
            'content' => 'required|min:3',
        ];
    }

    protected function messages() // [tl! highlight:6]
    {
        return [
            'content.required' => 'The :attribute are missing.',
            'content.min' => 'The :attribute is too short.',
        ];
    }

    protected function validationAttributes() // [tl! highlight:6]
    {
        return [
            'content' => 'description',
        ];
    }

    public function save()
    {
        $this->validate();

		Post::create([
            'title' => $this->title,
            'content' => $this->content,
		]);

		return redirect()->to('/posts');
    }

    // …
}
```

> [!warning] `rules()`メソッドはデータ更新時にバリデーションを行いません
> `rules()`メソッドを使用してルールを定義する場合、Livewireは`$this->validate()`を実行するときに、これらのバリデーションルールのみを使用してプロパティを検証します。これは、`wire:model`などを介してフィールドが更新されるたびに適用される標準の`#[Validate]`属性とは異なります。プロパティが更新されるたびにこれらのバリデーションルールを適用するには、追加のパラメータなしで`#[Validate]`を使用できます。

> [!warning] Livewireのメカニズムとの競合を避けてください
> Livewireのバリデーションユーティリティを使用する際、コンポーネントに`rules`、`messages`、`validationAttributes`、`validationCustomValues`という名前のプロパティまたはメソッドを含めないでください。ただし、バリデーションプロセスをカスタマイズする場合は除きます。そうしないと、Livewireのメカニズムと競合します。

## Laravel Ruleオブジェクトの使用

Laravelの`Rule`オブジェクトは、フォームに高度なバリデーション動作を追加するための非常に強力な方法です。

次に、Livewireの`rules()`メソッドと組み合わせてRuleオブジェクトを使用して、より洗練されたバリデーションを実現する例を示します。

```php
<?php

namespace App\Livewire;

use Illuminate\Validation\Rule;
use App\Models\Post;
use Livewire\Form;

class UpdatePost extends Form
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

    public function mount()
    {
        $this->title = $this->post->title;
        $this->content = $this->post->content;
    }

    public function update()
    {
        $this->validate(); // [tl! highlight]

        $this->post->update($this->all());

        $this->reset();
    }

    // …
}
```

## バリデーションエラーの手作業制御

Livewireのバリデーションユーティリティは、ほとんどの一般的なバリデーションシナリオを処理できます。ただし、コンポーネント内のバリデーションメッセージを完全に制御したい場合があります。

以下は、Livewireコンポーネントでバリデーションエラーを操作するために使用できるすべてのメソッドです。

メソッド | 説明
--- | ---
`$this->addError([key], [message])` | エラーバッグにバリデーションメッセージを手作業で追加します
`$this->resetValidation([?key])` | 指定したキーのバリデーションエラーをリセットするか、キーを指定していない場合はすべてのエラーをリセットします
`$this->getErrorBag()` | Livewireコンポーネントが使用する基盤となるLaravelエラーバッグを取得します

> [!info] フォームオブジェクトでの`$this->addError()`の使用
> フォームオブジェクト内で`$this->addError`を使用してエラーを手作業で追加すると、キーには、フォームが親コンポーネントで割り当てられているプロパティの名前が自動的にプレフィックスとして付きます。たとえば、コンポーネントでフォームを`$data`という名前のプロパティに割り当てる場合、キーは`data.key`になります。

## バリデータインスタンスへのアクセス

Livewireが`validate()`メソッド内で内部的に使用するValidatorインスタンスにアクセスしたい場合があります。これは、`withValidator`メソッドを使用して可能です。指定したクロージャは、完全に構築されたバリデータを引数として受け取り、バリデーションルールを実際に評価する前に、そのメソッドを呼び出すことができます。

以下は、Livewireの内部バリデータをインターセプトして、手作業で条件をチェックし、追加のバリデーションメッセージを追加する例です。

```php
use Livewire\Attributes\Validate;
use Livewire\Component;
use App\Models\Post;

class CreatePost extends Component
{
    #[Validate('required|min:3')]
	public $title = '';

    #[Validate('required|min:3')]
    public $content = '';

    public function boot()
    {
        $this->withValidator(function ($validator) {
            $validator->after(function ($validator) {
                if (str($this->title)->startsWith('"')) {
                    $validator->errors()->add('title', 'Titles cannot start with quotations');
                }
            });
        });
    }

    public function save()
    {
		Post::create($this->all());

		return redirect()->to('/posts');
    }

    // …
}
```

## カスタムバリデータの使用

Livewireで独自のバリデーションシステムを使用したい場合は、問題ありません。Livewireは、コンポーネント内でスローされたすべての`ValidationException`例外をキャッチし、Livewire独自の`validate()`メソッドを使用しているかのように、エラーをビューに提供します。

以下は`CreatePost`コンポーネントの例ですが、Livewireのバリデーション機能を使用する代わりに、完全にカスタムなバリデータを作成してコンポーネントプロパティに適用しています。

```php
use Illuminate\Support\Facades\Validator;
use Livewire\Component;
use App\Models\Post;

class CreatePost extends Component
{
	public $title = '';

    public $content = '';

    public function save()
    {
        $validated = Validator::make(
            // Data to validate... (検証するデータ)
            ['title' => $this->title, 'content' => $this->content],

            // Validation rules to apply... (適用するバリデーションルール)
            ['title' => 'required|min:3', 'content' => 'required|min:3'],

            // Custom validation messages... (カスタムバリデーションメッセージ)
            ['required' => 'The :attribute field is required'],
         )->validate();

		Post::create($validated);

		return redirect()->to('/posts');
    }

    // …
}
```

## バリデーションのテスト

Livewireは、`assertHasErrors()`メソッドなど、バリデーションシナリオに役立つテストユーティリティを提供します。

以下は、`title`プロパティに入力が設定されていない場合にLivewireがバリデーションエラーをスローすることを確認する基本的なテストケースです。

```php
<?php

use App\Livewire\CreatePost;
use Livewire\Livewire;

it('cannot create a post without a title', function () {
    Livewire::test(CreatePost::class)
        ->set('content', 'Sample content...')
        ->call('save')
        ->assertHasErrors('title');
});
```

エラーの有無をテストすることに加え、`assertHasErrors` メソッドの第二引数に検証対象のルールを渡すことで、アサーションを特定のルールに絞り込むことができます。

```php
it('cannot create a post with a title shorter than 3 characters', function () {
    Livewire::test(CreatePost::class)
        ->set('title', 'Sa')
        ->set('content', 'Sample content...')
        ->call('save')
        ->assertHasErrors(['title' => ['min:3']]);
});
```

複数のプロパティに対して同時にバリデーションエラーの有無をアサートすることもできます。

```php
it('cannot create a post without a title and content', function () {
    Livewire::test(CreatePost::class)
        ->call('save')
        ->assertHasErrors(['title', 'content']);
});
```

Livewire が提供するその他のテストユーティリティの詳細については、[テストのドキュメント](/docs/4.x/testing) を参照してください。

## JavaScript でエラーにアクセスする

Livewire は、バリデーションエラーにクライアント側からアクセスするための `$errors` マジックプロパティを提供しています。

```blade
<form wire:submit="save">
    <input type="email" wire:model="email">

    <div wire:show="$errors.has('email')">
        <span wire:text="$errors.first('email')"></span>
    </div>

    <button type="submit">Save</button>
</form>
```

### 利用可能なメソッド

- `$errors.has('field')` - フィールドにエラーがあるか確認する
- `$errors.missing('field')` - フィールドにエラーがないか確認する
- `$errors.first('field')` - フィールドの最初のエラーメッセージを取得する
- `$errors.get('field')` - フィールドのすべてのエラーメッセージを取得する
- `$errors.all()` - すべてのフィールドのすべてのエラーを取得する
- `$errors.clear()` - すべてのエラーをクリアする
- `$errors.clear('field')` - 特定のフィールドのエラーをクリアする

Alpine.js を使用している場合は、`$wire.$errors` を介して `$errors` にアクセスします。

## 非推奨の `[#Rule]` 属性

Livewire v3 が最初にリリースされたとき、バリデーション属性 (`#[Rule]`) には "Validate" ではなく "Rule" という用語を使用していました。

Laravel のルールオブジェクトとの命名の競合のため、これはその後 `#[Validate]` に変更されました。Livewire v3 はどちらもサポートしていますが、最新の状態を維持するために、`#[Rule]` のすべての出現箇所を `#[Validate]` に変更することをお勧めします。

## 関連項目

- **[フォーム](/docs/4.x/forms)** — リアルタイムのフィードバックでフォーム入力を検証する
- **[プロパティ](/docs/4.x/properties)** — 永続化する前にプロパティ値を検証する
- **[Validate属性](/docs/4.x/attribute-validate)** — プロパティの検証に#[Validate]を使用する
- **[アクション](/docs/4.x/actions)** — アクションメソッド内のデータを検証する
