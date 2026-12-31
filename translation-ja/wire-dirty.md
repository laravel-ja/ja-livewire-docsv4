
従来の HTML ページでは、ユーザーが「送信」ボタンを押したときにのみフォームを送信します。

しかし、Livewire は従来のフォーム送信よりもはるかに多くのことができます。フォーム入力をリアルタイムで検証したり、ユーザーが入力するにつれてフォームを保存したりすることも可能です。

これらの「リアルタイム」更新のシナリオでは、フォームやその一部を変更したもののデータベースにはまだ保存していないことを、ユーザーに知らせるのが役立ちます。

フォームに未保存の入力が含まれている場合、そのフォームは「ダーティ」と見なされます。サーバの状態とクライアント側の状態を同期するネットワークリクエストをトリガーしたときにのみ、「クリーン」になります。

## 基本的な使い方

Livewire では、`wire:dirty` ディレクティブを使って、ページ上の視覚要素を簡単に切り替えられます。

`wire:dirty` を要素に追加すると、クライアント側の状態がサーバ側の状態と異なる場合にのみ要素を表示するように Livewire に指示することになります。

以下は、フォームに未保存の入力が含まれていることをユーザーに示す視覚的な「未保存の変更...」という表示を含む `UpdatePost` フォームの例です。

```blade
<form wire:submit="update">
    <input type="text" wire:model="title">

    <!-- … -->

    <button type="submit">Update</button>

    <div wire:dirty>Unsaved changes...</div> <!-- [tl! highlight] -->
</form>
```

`wire:dirty` を「未保存の変更...」メッセージに追加しているため、メッセージはデフォルトで非表示になります。 ユーザーがフォーム入力を変更し始めると、Livewire は自動的にメッセージを表示します。

ユーザーがフォームを送信すると、サーバ/クライアントデータが再び同期状態になるため、メッセージは再び消えます。

### 要素の削除

`.remove` 修飾子を `wire:dirty` に追加することにより、要素をデフォルトで表示し、コンポーネントが「ダーティ」状態の場合にのみ非表示にできます。

```blade
<div wire:dirty.remove>The data is in-sync...</div>
```

## プロパティの更新のターゲット設定

ユーザーが入力フィールドから離れた直後に`wire:model.live.blur`を使ってサーバ上のプロパティを更新しているとします。このシナリオでは、`wire:dirty`ディレクティブを含む要素に`wire:target`を追加することで、そのプロパティにのみ「ダーティ」表示を出すことができます。

タイトルプロパティを変更した場合にのみダーティ表示を表示する例を次に示します。

```blade
<form wire:submit="update">
    <input wire:model.live.blur="title">

    <div wire:dirty wire:target="title">Unsaved title...</div> <!-- [tl! highlight] -->

    <button type="submit">Update</button>
</form>
```

## クラスの切り替え

多くの場合、要素全体を切り替える代わりに、状態が「ダーティ」になったときに入力の個々の CSS クラスを切り替えたいことがあります。

以下は、ユーザーが入力フィールドに入力すると境界線が黄色になり、「未保存」状態を示す例です。 次に、ユーザーが Tab キーでフィールドから離れると、境界線が消え、状態がサーバに保存済みであることを示します。

```blade
<input wire:model.live.blur="title" wire:dirty.class="border-yellow-500">
```

## `$dirty`式を使用する

`wire:dirty`ディレクティブに加えて、Livewireディレクティブ内の`$dirty`式や、Alpineの`$wire.$dirty()`を使って、ダーティ状態をプログラムでチェックできます。

### コンポーネント全体がダーティかチェックする

コンポーネント上のいずれかのプロパティに未保存の変更があるかチェックするには。

```blade
<div wire:show="$dirty">You have unsaved changes</div>
```

### 特定のプロパティがダーティかチェックする

特定のプロパティを変更したかチェックするには。

```blade
<div wire:show="$dirty('title')">Title has been modified</div>
```

ネストしたプロパティもチェックできます。

```blade
<div wire:show="$dirty('user.name')">Name has been modified</div>
```

### ダーティ状態に基づく条件付きロジック

Alpineで`$wire.$dirty()`を使って、条件付きでロジックを実行できます。

```blade
<button x-on:click="$wire.$dirty('title') && $wire.save()">
    Save Title
</button>
```

あるいは、Alpineで条件付きクラスを適用できます。

```blade
<input
    wire:model="email"
    :class="$wire.$dirty('email') && 'border-yellow-500'"
>
```

## リファレンス

```blade
wire:dirty
wire:target="property"
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.remove` | デフォルトで要素を表示し、ダーティのとき非表示にする |
| `.class="class-name"` | ダーティのときCSSクラスを追加する |

### `$dirty`式

| 式 | 説明 |
|------------|-------------|
| `$dirty` | いずれかのプロパティに未保存の変更がある場合`true`を返す |
| `$dirty('property')` | 指定したプロパティに未保存の変更がある場合`true`を返す |
| `$dirty(['title', 'description'])` | 指定したプロパティのいずれかに未保存の変更がある場合`true`を返す |

`wire:show="$dirty"`のようなLivewireディレクティブ、またはAlpineで`$wire.$dirty()`として使用できます。
