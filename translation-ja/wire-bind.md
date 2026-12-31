
`wire:bind` は、HTML属性をコンポーネントのプロパティまたは式に動的にバインドするディレクティブです。Bladeの属性構文を使用するのとは異なり、`wire:bind` は完全な再レンダを必要とせずに、クライアント側で属性をリアクティブに更新します。

Alpineの `x-bind` ディレクティブに精通している場合、この2つは基本的に同じです。

## 基本的な使い方

```blade
<input wire:model="message" wire:bind:class="message.length > 240 && 'text-red-500'">
```

ユーザーが入力すると、`wire:bind:class` はメッセージの長さに反応し、クライアント側で即座にクラスを適用します。

## 一般的なユースケース

### スタイルのバインディング

```blade
<div wire:bind:style="{ 'color': textColor, 'font-size': fontSize + 'px' }">
    Styled text
</div>
```

### hrefのバインディング

```blade
<a wire:bind:href="url">Dynamic link</a>
```

### disabled状態のバインディング

```blade
<button wire:bind:disabled="isArchived">Delete</button>
```

### data属性のバインディング

```blade
<div wire:bind:data-count="count">...</div>
```

## リファレンス

```blade
wire:bind:{attribute}="expression"
```

`{attribute}` は、有効な任意のHTML属性名（例: `class`、`style`、`href`、`disabled`、`data-*`）に置き換えます。

このディレクティブには修飾子がありません。
