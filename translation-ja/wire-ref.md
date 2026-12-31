
LivewireのRefは、Livewire内の個々の要素やコンポーネントに名前を付け、それをターゲットにする方法を提供します。

イベントをディスパッチしたり、特定の要素にコンテンツをストリーミングしたりするのに便利です。

クラスやIDを使って要素をターゲットにする方法と概念上は似ていますが、よりすっきりした代替手段です。

ユースケースを以下に示します。

- 特定のコンポーネントにイベントをディスパッチする
- `$refs`を使用して要素をターゲットにする
- 特定の要素にコンテンツをストリーミングする

それぞれ詳しく見ていきましょう。

## イベントのディスパッチ

Refは、Livewireのイベントシステム内で特定の子コンポーネントをターゲットにするのに最適な方法です。

次のLivewireモーダルコンポーネントは、*close*イベントをリッスンします。

```php
<?php

new class extends Livewire\Component {
    public bool $isOpen = false;

    // …

    #[On('close')]
    public function close()
    {
        $this->isOpen = false;
    }
};
?>

<div wire:show="isOpen">
    {{ $slot }}
</div>
```

コンポーネントタグに`wire:ref`を追加すると、`ref:`パラメータを使って*close*イベントを直接ディスパッチできるようになります。

```php
<?php

new class extends Livewire\Component {
    public function save()
    {
        //

        $this->dispatch('close')->to(ref: 'modal');
    }
};
?>

<div>
    <!-- … -->

    <livewire:modal wire:ref="modal">
        <!-- … -->

        <button wire:click="save">Save</button>
    </livewire:modal>
</div>
```

## DOM要素へのアクセス

HTML要素に`wire:ref`を追加すると、`$refs`マジックプロパティ経由でアクセスできます。

リアルタイムで更新される文字数カウンタの例を考えましょう。

```php
<div>
    <textarea wire:model="message" wire:ref="message"></textarea>

    Characters: <span wire:ref="count">0</span>

    <!-- … -->
</div>

<script>
    this.$refs.message.addEventListener('input', (e) => {
        this.$refs.count.textContent = e.target.value.length
    })
</script>
```

## `$wire`へのアクセス

refがあるコンポーネントの`$wire`にアクセスしたい場合は、要素の`.$wire`プロパティ経由でアクセスできます。

```php
<div>
    <!-- … -->

    <livewire:modal wire:ref="modal">
        <!-- … -->

        <button wire:click="save()">Save</button>
    </livewire:modal>
</div>

<script>
    this.$intercept('save', ({ onFinish }) => {
        onFinish(() => {
            this.$refs.modal.$wire.close()
        })
    })
</script>
```

## コンテンツのストリーミング

LivewireはCSSセレクタを使ってコンポーネント内の要素に直接コンテンツをストリーミングできますが、`wire:ref`はより便利で見つけやすい方法です。

次のコンポーネントは、LLMが生成する回答をそのままストリーミングします。

```php
<?php

new class extends Livewire\Component {
    public $question = '';

    public function ask()
    {
        Ai::ask($this->question, function ($chunk) {
            $this->stream($chunk)->to(ref: 'answer');
        });

        $this->reset('question');
    }
};
?>

<div>
    <input type="text" wire:model="question">

    <button wire:click="ask"></button>

    <h2>Answer:</h2>

    <p wire:ref="answer"></p>
</div>
```

## 動的なRef

Refはループやその他の動的なコンテキストでも問題なく機能します。

複数のモーダルインスタンスを使った例を以下に示します。

```php
@foreach($users as $index => $user)
    <livewire:modal
        wire:key="{{ $user->id }}"
        wire:ref="{{ 'user-modal-' . $user->id }}"
    >
        <!-- … -->
    </livewire>
@endforeach
```

## スコープの振る舞い

Refは現在のコンポーネントにスコープされます。つまり、そのコンポーネント内の任意の要素はターゲットにできますが、ページ上の他のコンポーネントの要素はターゲットにできません。

コンポーネント内で複数の要素が同じref名を持つ場合、Livewireは最初に見つかったものを使用します。

## リファレンス

```blade
wire:ref="name"
```

このディレクティブには修飾子がありません。
