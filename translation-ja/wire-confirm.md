
Livewireで危険な操作を実行する前に、ユーザーに何らかの視覚的な確認を提供したい場合があります。

Livewireでは、アクション (`wire:click`、`wire:submit`など) に加えて `wire:confirm` を追加することで、これを簡単に行うことができます。

以下は、「Delete post」ボタンに確認ダイアログを追加する例です。

```blade
<button
    type="button"
    wire:click="delete"
    wire:confirm="Are you sure you want to delete this post?"
>
    Delete post <!-- [tl! highlight:-2,1] -->
</button>
```

ユーザーが「Delete post」をクリックすると、Livewireは確認ダイアログ（デフォルトのブラウザ確認アラート）を表示します。ユーザーがEscapeキーを押すか、キャンセルを押すと、Livewireはアクションを実行しません。「OK」を押すと、アクションが完了します。

## ユーザーに入力を求める

ユーザーのアカウントを完全に削除するなどの、さらに危険な操作の場合には、確認のために特定の文字列を入力させる確認プロンプトを表示したい場合があります。

Livewireは、便利な `.prompt` 修飾子を提供します。これを `wire:confirm` に適用すると、ユーザーに入力を求め、入力が指定した文字列（`wire:confirm` 値の最後に "|" (パイプ) 文字で指定）と（大文字小文字を区別して）一致する場合にのみアクションを確定します。

```blade
<button
    type="button"
    wire:click="delete"
    wire:confirm.prompt="Are you sure?\n\nType DELETE to confirm|DELETE"
>
    Delete account <!-- [tl! highlight:-2,1] -->
</button>
```

ユーザーが「Delete account」を押すと、プロンプトに「DELETE」を入力した場合にのみLivewireがアクションを実行し、それ以外の場合はアクションをキャンセルします。

## リファレンス

```blade
wire:confirm="message"
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.prompt` | 入力を求めます。形式: "message\|expected-input" |

