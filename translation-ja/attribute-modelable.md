`#[Modelable]`属性は、親コンポーネントから`wire:model`を使用してバインドできるプロパティを子コンポーネント内で指定します。

## 基本的な使い方

子コンポーネント内のプロパティをバインド可能にするには、そのプロパティに`#[Modelable]`属性を適用します。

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
    <input type="text" wire:model="value">
</div>
```

これで、親コンポーネントは他の入力要素と同じようにこの子コンポーネントにバインドできます。

```php
<?php // resources/views/components/⚡todos.blade.php

use Livewire\Component;

new class extends Component {
    public $todo = '';

    public function addTodo()
    {
        // Use $this->todo here...
    }
};
?>

<div>
    <livewire:todo-input wire:model="todo" /> <!-- [tl! highlight] -->

    <button wire:click="addTodo">Add Todo</button>
</div>
```

ユーザーが`todo-input`コンポーネントに入力すると、親の`$todo`プロパティを自動的に更新します。

## 動作

`#[Modelable]`がない場合は、親と子の間の双方向の通信を手作業で処理する必要があります。

```php
// Without #[Modelable] - manual approach
<livewire:todo-input
    :value="$todo"
    @input="todo = $event.value"
/>
```

`#[Modelable]`属性は、`wire:model`をコンポーネントに直接使用できるようにすることで、これをシンプルにします。

## 再利用可能な入力コンポーネントの構築

`#[Modelable]`は、ネイティブのHTML入力のように扱えるカスタム入力コンポーネントを作成するのに最適です。

```php
<?php // resources/views/components/⚡date-picker.blade.php

use Livewire\Attributes\Modelable;
use Livewire\Component;

new class extends Component {
    #[Modelable]
    public $date = '';
};
?>

<div>
    <input
        type="date"
        wire:model="date"
        class="border rounded px-3 py-2"
    >
</div>
```

```blade
{{-- 親での使用--}}
<livewire:date-picker wire:model="startDate" />
<livewire:date-picker wire:model="endDate" />
```

> [!warning]
> コンポーネントのルート要素を`wire:model`を持つフォームコントロールにすることはできません。`<div>`のようなラッパ要素で入力を囲んでください。Livewireは親のバインディングを接続するためにルート要素に`wire:model`と`x-modelable`を注入するため、同じ要素に2つ目の`wire:model`があると競合が発生します。

## 修飾子

親側では、タイミングとネットワークを制御するための`wire:model`修飾子を使用できます。

```blade
{{-- キー入力ごとにライブ更新--}}
<livewire:todo-input wire:model.live="todo" />

{{-- Debounce updates --}}
<livewire:todo-input wire:model.live.debounce.500ms="todo" />

{{-- Throttle updates --}}
<livewire:todo-input wire:model.live.throttle.500ms="todo" />
```

> [!note] コンポーネントでのイベントベースの修飾子
> `.blur`、`.change`、`.enter`などのイベントベースの修飾子は、リアクティブなコンポーネントバインディングではなく、特定の要素のDOMイベントを制御します。Modelableなコンポーネントの同期タイミングを制御するには、子コンポーネント内の実際の入力要素にこれらの修飾子を配置します。
>
> ```blade
> {{-- Parent --}}
> <livewire:todo-input wire:model="todo" />
>
> {{-- Child component --}}
> <input wire:model.blur="value" />
> ```

## 例：カスタムリッチテキストエディタ

以下は、リッチテキストエディタコンポーネントのより複雑な例です。

```php
<?php // resources/views/components/⚡rich-editor.blade.php

use Livewire\Attributes\Modelable;
use Livewire\Component;

new class extends Component {
    #[Modelable]
    public $content = '';
};
?>

<div>
    <div
        x-init="
            // ここでリッチテキストエディタライブラリを初期化
            editor.on('change', () => {
                $wire.content = editor.getContent()
            })
        "
    >
        <!-- Rich text editor UI -->
    </div>
</div>
```

```blade
{{-- Usage --}}
<livewire:rich-editor wire:model="postContent" />
```

## 制限事項

> [!warning] modelableなプロパティはコンポーネントごとに1つまで
> 現在、Livewireはコンポーネントごとに1つの`#[Modelable]`属性のみをサポートしているため、最初に指定した1つだけをバインドします。

## 使用するタイミング

次のような場合に`#[Modelable]`を使用します。

* 再利用可能な入力コンポーネントを作成する場合（日付ピッカー、カラーピッカー、リッチテキストエディタ）
* `wire:model`と連携する必要があるフォームコンポーネントを構築する場合
* サードパーティのJavaScriptライブラリをLivewireコンポーネントとしてラップする場合
* 特別なバリデーションやフォーマットを持つカスタム入力を作成する場合

## さらに深く掘り下げる

親子コンポーネント間の通信とデータバインディングの詳細については、[コンポーネントのネストのドキュメント](/docs/4.x/nesting#binding-to-child-data-using-wiremodel)を参照してください。
