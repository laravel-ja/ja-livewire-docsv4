リアルタイムアプリケーションでは、ユーザーのデバイスがインターネットに接続できなくなったことを視覚的に示すと役立つ場合があります。

たとえば、Livewire上にブログプラットフォームを構築した場合、オフライン時にユーザーに通知して、Livewireがデータベースに保存できない状態でブログ投稿全体を書き上げてしまうのを防ぎたいことがあります。

Livewireはそのような場合のために`wire:offline`ディレクティブを提供しています。Livewireコンポーネント内の要素に`wire:offline`を追加すると、デフォルトでは非表示になり、ユーザーが接続を失うと表示されるようになります。

```blade
<div wire:offline>
    This device is currently offline.
</div>
```

ネットワーク接続が回復すると、要素は再び表示されなくなります。

## クラスの切り替え

`class`修飾子を追加すると、ユーザーが接続を失ったときに要素にクラスを追加できます。ユーザーがオンラインに戻ると、そのクラスを再び削除します。

```blade
<div wire:offline.class="bg-red-300">
```

または、`.remove`修飾子を使用すると、ユーザーが接続を失ったときにクラスを削除できます。この例では、ユーザーが接続を失っている間、`<div>`から`bg-green-300`クラスを削除します。

```blade
<div class="bg-green-300" wire:offline.class.remove="bg-green-300">
```

## 属性の切り替え

`.attr`修飾子を使用すると、ユーザーが接続を失ったときに要素に属性を追加できます。この例では、ユーザーが接続を失っている間、「Save」ボタンは無効になります。

```blade
<button wire:offline.attr="disabled">Save</button>
```

## リファレンス

```blade
wire:offline
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.class="class-name"` | オフライン時にCSSクラスを追加する |
| `.class.remove="class-name"` | オフライン時にCSSクラスを削除する |
| `.attr="attribute"` | オフライン時にHTML属性を追加する |
