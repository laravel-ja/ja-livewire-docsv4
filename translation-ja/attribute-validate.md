`#[Validate]`属性は、バリデーションルールをコンポーネントのプロパティに関連付け、自動的なリアルタイムバリデーションと簡潔なルール宣言を可能にします。

## 基本的な使い方

バリデーションが必要なプロパティに`#[Validate]`属性を適用します。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Attributes\Validate;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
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

        return redirect('/posts');
    }
};
?>

<div>
    <input type="text" wire:model="title">
    @error('title') <span class="error">{{ $message }}</span> @enderror

    <textarea wire:model="content"></textarea>
    @error('content') <span class="error">{{ $message }}</span> @enderror

    <button wire:click="save">Save Post</button>
</div>
```

`#[Validate]`を使用すると、Livewireは更新のたびにプロパティを自動的にバリデーションし、ユーザーに即座のフィードバックを提供します。

## 仕組み

プロパティに`#[Validate]`を追加すると。

1. **自動バリデーション** - プロパティを更新するたびにバリデーションします
2. **リアルタイムフィードバック** - ユーザーはバリデーションエラーをすぐに確認できます
3. **手作業によるバリデーション** - 保存する前に引き続き`$this->validate()`を呼び出して、すべてのプロパティをバリデーションするようにします

## リアルタイムバリデーション

デフォルトでは、`#[Validate]`はプロパティを更新するとバリデーションを実行します。

```php
<?php // resources/views/components/⚡registration.blade.php

use Livewire\Attributes\Validate;
use Livewire\Component;

new class extends Component {
    #[Validate('required|email|unique:users,email')]
    public $email = '';

    #[Validate('required|min:8')]
    public $password = '';
};
?>

<div>
    <input type="email" wire:model.live.blur="email">
    @error('email') <span>{{ $message }}</span> @enderror

    <input type="password" wire:model.live.blur="password">
    @error('password') <span>{{ $message }}</span> @enderror
</div>
```

ユーザーがフォームに入力すると、すぐにバリデーションフィードバックを受け取ります。

## 自動バリデーションの無効化

`$this->validate()`を明示的に呼び出したときのみバリデーションするには、`onUpdate: false`を使用します。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Attributes\Validate;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Validate('required|min:3', onUpdate: false)] // [tl! highlight]
    public $title = '';

    #[Validate('required|min:3', onUpdate: false)] // [tl! highlight]
    public $content = '';

    public function save()
    {
        $validated = $this->validate();
        Post::create($validated);
        return redirect('/posts');
    }
};
```

これで、バリデーションはプロパティの更新のたびではなく、`save()`を呼び出したときにのみ実行されます。

## カスタム属性名

バリデーションメッセージのフィールド名をカスタマイズします。

```php
#[Validate('required', as: 'date of birth')] // [tl! highlight]
public $dob;
```

エラーメッセージは「The dob field is required」ではなく「The date of birth field is required」になります。

## カスタムバリデーションメッセージ

デフォルトのバリデーションメッセージを上書きします。

```php
#[Validate('required', message: 'Please provide a post title')] // [tl! highlight]
public $title;
```

複数のルールには、複数の属性を使用します。

```php
#[Validate('required', message: 'Please provide a post title')]
#[Validate('min:3', message: 'This title is too short')]
public $title;
```

## 配列のバリデーション

配列プロパティとその子要素をバリデーションします。

```php
<?php // resources/views/components/⚡task-list.blade.php

use Livewire\Attributes\Validate;
use Livewire\Component;

new class extends Component {
    #[Validate([
        'tasks' => 'required|array|min:1',
        'tasks.*' => 'required|string|min:3',
    ])]
    public $tasks = [];

    public function addTask()
    {
        $this->tasks[] = '';
    }
};
```

これにより、配列自体と個々のタスクの両方をバリデーションします。

## 制限事項

> [!warning] Ruleオブジェクトはサポートされていません
> PHP属性はLaravelのRuleオブジェクトを直接使用できません。`Rule::exists()`のような複雑なルールには、代わりに`rules()`メソッドを使用します。
>
> ```php
> protected function rules()
> {
>     return [
>         'email' => ['required', 'email', Rule::unique('users')->ignore($this->userId)],
>     ];
> }
> ```

## 使用するタイミング

`#[Validate]`は次のような場合に使用します。

* リアルタイムバリデーションフィードバック付きのフォームを構築する
* バリデーションルールをプロパティ定義と同じ場所に配置する
* シンプルで読みやすいバリデーションロジックを作成する
* より良いUXのためにインラインのバリデーションを実装する

`rules()`メソッドは次のような場合に使用します。

* LaravelのRuleオブジェクトが必要な場合
* ルールが動的な値に依存する場合
* 複雑な条件付きバリデーションを扱う場合
* ルール定義を一箇所に集約したい場合

## 例：お問い合わせフォーム

バリデーションを含む完全なお問い合わせフォームを次に示します。

```php
<?php // resources/views/pages/⚡contact.blade.php

use Livewire\Attributes\Validate;
use Livewire\Component;
use App\Mail\ContactMessage;
use Illuminate\Support\Facades\Mail;

new class extends Component {
    #[Validate('required|min:2', as: 'name')]
    public $name = '';

    #[Validate('required|email')]
    public $email = '';

    #[Validate('required')]
    public $subject = '';

    #[Validate('required|min:10', as: 'message')]
    public $message = '';

    public function submit()
    {
        $validated = $this->validate();

        Mail::to('support@example.com')->send(new ContactMessage($validated));

        session()->flash('success', 'Message sent successfully!');

        $this->reset();
    }
};
?>

<div>
    @if (session('success'))
        <div class="alert">{{ session('success') }}</div>
    @endif

    <form wire:submit="submit">
        <div>
            <input type="text" wire:model.live.blur="name" placeholder="Your name">
            @error('name') <span class="error">{{ $message }}</span> @enderror
        </div>

        <div>
            <input type="email" wire:model.live.blur="email" placeholder="Your email">
            @error('email') <span class="error">{{ $message }}</span> @enderror
        </div>

        <div>
            <input type="text" wire:model.live.blur="subject" placeholder="Subject">
            @error('subject') <span class="error">{{ $message }}</span> @enderror
        </div>

        <div>
            <textarea wire:model.live.blur="message" placeholder="Your message"></textarea>
            @error('message') <span class="error">{{ $message }}</span> @enderror
        </div>

        <button type="submit">Send Message</button>
    </form>
</div>
```

ユーザーはフォームに入力する際、わかりやすいフィールド名と役立つエラーメッセージとともに、すぐにフィードバックを受け取ります。

## 詳細情報

フォームオブジェクト、カスタムルール、テストを含むバリデーションの包括的なドキュメントは、[バリデーションのドキュメント](/docs/4.x/validation)を参照してください。

## リファレンス

```php
#[Validate(
    mixed $rule = null,
    ?string $attribute = null,
    ?string $as = null,
    mixed $message = null,
    bool $onUpdate = true,
    bool $translate = true,
)]
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|------|---------|-------------|
| `$rule` | `mixed` | `null` | 適用するバリデーションルール |
| `$attribute` | `?string` | `null` | バリデーションエラーメッセージ用のカスタム属性名 |
| `$as` | `?string` | `null` | バリデーションエラーメッセージに表示する親しみやすい名前 |
| `$message` | `mixed` | `null` | バリデーション失敗時のカスタムエラーメッセージ |
| `$onUpdate` | `bool` | `true` | プロパティ更新時にバリデーションを実行するかどうか |
| `$translate` | `bool` | `true` | バリデーションメッセージを翻訳するかどうか |
