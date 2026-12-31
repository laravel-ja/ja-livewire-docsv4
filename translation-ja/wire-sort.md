
Livewireは、`wire:sort`ディレクティブによるドラッグ＆ドロップの並べ替えを提供します。親要素に追加し、各子要素に`wire:sort:item`を使用すると、リストをスムーズなアニメーション付きで、すぐに並べ替え可能にできます。

## 基本的な使い方

リストを並べ替え可能にするには、ハンドラメソッド名を指定した`wire:sort`を親要素に、一意の識別子を指定した`wire:sort:item`を各子要素に追加します。

```php
<?php

use Livewire\Component;

new class extends Component {
    public TodoList $list;

    public function handleSort($id, $position)
    {
        $task = $this->list->tasks()->findOrFail($id);

        // Update the task's position and re-order other tasks...
    }
};
```

```blade
<ul wire:sort="handleSort">
    @foreach ($list->tasks as $task)
        <li wire:key="{{ $task->id }}" wire:sort:item="{{ $task->id }}">
            {{ $task->title }}
        </li>
    @endforeach
</ul>
```

ユーザーが項目を新しい位置にドラッグ＆ドロップすると、Livewireはハンドラを2つのパラメータで呼び出します：項目の識別子（`wire:sort:item`から）と、0から始まる新しい位置です。

新しい順序をデータベースに永続化するのは、あなたの責任です。

## グループ間の並べ替え

複数のリスト間で項目をドラッグできるようにするには、各コンテナに同じグループ名を指定した`wire:sort:group`を使用します。

項目をどのグループにドロップしたかを識別するには、各コンテナに`wire:sort:group-id`を追加します。その値をハンドラの3番目のパラメータとして渡します。

```php
<?php

use Livewire\Component;
use Livewire\Attributes\Computed;
use App\Models\Card;

new class extends Component {
    public Board $board;

    #[Computed]
    public function columns()
    {
        return $this->board->columns;
    }

    public function handleSort($id, $position, $columnId)
    {
        $card = $this->board->cards()->findOrFail($id);

        // Update the card's position and re-order other cards...
    }
};
```

```blade
<div>
    @foreach ($this->columns as $column)
        <ul wire:sort="handleSort" wire:sort:group="cards" wire:sort:group-id="{{ $column->id }}">
            @foreach ($column->cards as $card)
                <li wire:key="{{ $card->id }}" wire:sort:item="{{ $card->id }}">
                    {{ $card->title }}
                </li>
            @endforeach
        </ul>
    @endforeach
</div>
```

項目を別のグループにドラッグした場合、ドロップ先グループのハンドラのみが実行されます。

## ソートハンドル

デフォルトでは、項目のどこをクリックしてもドラッグできます。ドラッグを特定のハンドルからのみ開始できるように制限するには、`wire:sort:handle`を使用します。

```blade
<ul wire:sort="handleSort">
    @foreach ($list->tasks as $task)
        <li wire:key="{{ $task->id }}" wire:sort:item="{{ $task->id }}">
            <div wire:sort:handle>
                <!-- Drag icon... -->
            </div>

            {{ $task->title }}
        </li>
    @endforeach
</ul>
```

これで、ユーザーはハンドル要素からしかドラッグを開始できなくなります。

## 要素の無視

特定の領域がドラッグ操作をトリガーしないようにするには、`wire:sort:ignore`を使用します。これは、並べ替え可能な項目内のボタンやその他のインタラクティブな要素に便利です。

```blade
<ul wire:sort="handleSort">
    @foreach ($list->tasks as $task)
        <li wire:key="{{ $task->id }}" wire:sort:item="{{ $task->id }}">
            {{ $task->title }}

            <div wire:sort:ignore>
                <button type="button">Edit</button>
            </div>
        </li>
    @endforeach
</ul>
```

## リファレンス

```blade
wire:sort="method"
wire:sort:item="id"
wire:sort:group="name"
wire:sort:group-id="identifier"
wire:sort:handle
wire:sort:ignore
```

このディレクティブには修飾子がありません。
