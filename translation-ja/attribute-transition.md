`#[Transition]`属性はアクションメソッドのビュートランジション動作を設定し、トランジションの種類を指定したり、トランジションを完全にスキップしたりできます。

## 基本的な使い方

固有のトランジションアニメーションをトリガーすべきアクションメソッドに`#[Transition]`属性を適用します。

```php
<?php

use Livewire\Attributes\Transition;
use Livewire\Component;

class Wizard extends Component
{
    public $step = 1;

    #[Transition(type: 'forward')] // [tl! highlight]
    public function next()
    {
        $this->step++;
    }

    #[Transition(type: 'backward')] // [tl! highlight]
    public function previous()
    {
        $this->step--;
    }
}
```

```blade
<div>
    <div wire:transition="content">
        Step {{ $step }}
    </div>

    <button wire:click="previous">Back</button>
    <button wire:click="next">Next</button>
</div>
```

トランジションの種類は、CSSで`:active-view-transition-type()`セレクタを使用して対象指定できます。

```css
html:active-view-transition-type(forward) {
    &::view-transition-old(content) {
        animation: 300ms ease-out both slide-out-left;
    }
    &::view-transition-new(content) {
        animation: 300ms ease-in both slide-in-right;
    }
}

html:active-view-transition-type(backward) {
    &::view-transition-old(content) {
        animation: 300ms ease-out both slide-out-right;
    }
    &::view-transition-new(content) {
        animation: 300ms ease-in both slide-in-left;
    }
}

@keyframes slide-out-left {
    from { transform: translateX(0); opacity: 1; }
    to { transform: translateX(-100%); opacity: 0; }
}

@keyframes slide-in-right {
    from { transform: translateX(100%); opacity: 0; }
    to { transform: translateX(0); opacity: 1; }
}

@keyframes slide-out-right {
    from { transform: translateX(0); opacity: 1; }
    to { transform: translateX(100%); opacity: 0; }
}

@keyframes slide-in-left {
    from { transform: translateX(-100%); opacity: 0; }
    to { transform: translateX(0); opacity: 1; }
}
```

## トランジションをスキップする

特定のアクションでトランジションを無効にするには、`skip: true`を使用します。

```php
#[Transition(skip: true)]
public function reset()
{
    $this->step = 1;
}
```

これは、"reset"や"cancel"のようにアニメーションなしで即座に更新すべきアクションに役立ちます。

## パラメータ

| パラメータ | 型 | 説明 |
|-----------|------|-------------|
| `type` | `string` | トランジションの種類の名前（例：`'forward'`、`'backward'`） |
| `skip` | `bool` | このアクションのトランジションを無効にする場合は`true`に設定する |

## 別の方法

### transition()を使う

実行時のロジックによって決まる動的なトランジションの種類には、代わりに`transition()`メソッドを使用します。

```php
public function goToStep($step)
{
    $this->transition(type: $step > $this->step ? 'forward' : 'backward');

    $this->step = $step;
}
```

### skipTransition()を使う

命令的にトランジションをスキップすることもできます。

```php
public function reset()
{
    $this->skipTransition();

    $this->step = 1;
}
```

## 詳細情報

ビュートランジションの詳細については、[wire:transitionドキュメント](/docs/4.x/wire-transition)を参照してください。
