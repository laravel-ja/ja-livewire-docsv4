`#[Js]`属性は、クライアント側で実行するJavaScriptコードを返すメソッドを指定します。`#[Js]`が付いたメソッドは、サーバリクエストを行わずにテンプレートから直接呼び出すことができます。

## 基本的な使い方

JavaScript式を返すメソッドに`#[Js]`属性を適用します。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Attributes\Js;
use Livewire\Component;

new class extends Component {
    public $title = '';
    public $content = '';

    #[Js] // [tl! highlight:start]
    public function resetForm()
    {
        return <<<'JS'
            $wire.title = ''
            $wire.content = ''
        JS;
    } // [tl! highlight:end]
};
```

```blade
<form wire:submit="save">
    <input wire:model="title" placeholder="Title">
    <textarea wire:model="content" placeholder="Content"></textarea>

    <button type="submit">Save</button>
    <button type="button" @click="$wire.resetForm()">Reset</button> <!-- [tl! highlight] -->
</form>
```

`$wire.resetForm()`を呼び出すと、JavaScriptはブラウザで直接実行されます。サーバとのラウンドトリップは発生しません。

## サーバアクションの後にJavaScriptを実行する

JavaScriptを**サーバアクションの完了後**に実行する必要がある場合は、代わりに`js()`メソッドを使用します。

```php
<?php // resources/views/components/post/⚡create.blade.php

use Livewire\Component;
use App\Models\Post;

new class extends Component {
    public $title = '';

    public function save()
    {
        Post::create(['title' => $this->title]);

        $this->js("alert('Post saved successfully!')"); // [tl! highlight]
    }
};
```

`js()`メソッドは、サーバのレスポンスが到着したときに実行するJavaScriptをキューに入れます。

## $wireへのアクセス

JavaScript式の中でコンポーネントの`$wire`オブジェクトにアクセスできます。

```php
#[Js]
public function resetForm()
{
    return <<<'JS'
        $wire.title = ''
        $wire.content = ''
    JS;
}
```

## いつ使うか

次のような場合に`#[Js]`を使用します。

* サーバのオーバーヘッドなしでフォームフィールドをリセットまたはクリアする
* JavaScriptのアニメーションやトランジションをトリガーする
* 再レンダリングせずにクライアント側の状態を更新する
* 再利用可能なJavaScriptロジックを複数の場所から実行する
* サードパーティのJavaScriptライブラリと統合する

## JavaScriptアクションと#[Js]メソッド

重要な違いがあります。

* **`#[Js]`メソッド**はPHPで定義され、JavaScriptコードを返します。サーバリクエストを行わずに`$wire.methodName()`を介して呼び出せます。
* **JavaScriptアクション**（`$js.methodName`）は、`@script`ブロックを使用して完全にJavaScriptで定義します。

どちらの方法も、サーバとのラウンドトリップなしでクライアント上でJavaScriptを実行します。違いは、JavaScriptコードが定義されている場所です。

```php
<?php // resources/views/components/⚡example.blade.php

use Livewire\Attributes\Js;
use Livewire\Component;

new class extends Component {
    public $count = 0;

    // PHPで定義されたJavaScript
    #[Js]
    public function showCount()
    {
        return "alert('Count is: {$this->count}')";
    }
};
```

```blade
<div>
    <button @click="$wire.showCount()">Show Count (from PHP)</button>
    <button @click="$js.incrementLocal()">Increment Local (from JS)</button>
</div>

@script
<script>
    // JavaScript defined in JavaScript
    $js('incrementLocal', () => {
        console.log('No server request made')
    })
</script>
@endscript
```

## 詳細情報

LivewireでのJavaScript統合の詳細については、次を参照してください。

* [JavaScriptドキュメント](/docs/4.x/javascript)
* [JavaScriptアクションドキュメント](/docs/4.x/actions#javascript-actions)
