`#[Locked]`属性は、クライアント側がプロパティを変更するのを防ぎ、モデルIDのような機密データをユーザーによる改ざんから保護します。

## 基本的な使い方

フロントエンドから変更すべきではないパブリックプロパティに`#[Locked]`属性を適用します。

```php
<?php // resources/views/components/post/⚡show.blade.php

use Livewire\Attributes\Locked;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Locked] // [tl! highlight]
    public $postId;

    public function mount($id)
    {
        $this->postId = $id;
    }

    public function delete()
    {
        Post::find($this->postId)->delete();

        return redirect('/posts');
    }
};
```

ユーザーがブラウザのDevToolsやリクエストの改ざんを通じてロックしたプロパティを変更しようとすると、Livewireは例外をスローし、アクションの実行を防ぎます。

> [!warning] バックエンドからの変更は引き続き可能
> 属性`#[Locked]`を持つプロパティは、コンポーネントのPHPコード内では引き続き変更できます。ロックはクライアント側の改ざんのみを防ぎます。自分のメソッド内で信頼できないユーザー入力をロックしたプロパティに渡さないよう注意してください。

## 使用するタイミング

`#[Locked]`は次のような場合に使用します。

* ユーザーが変更すべきではないモデルIDを格納する
* コンポーネントのライフサイクル全体を通じて認可に関わる機密データを保持する
* セキュリティ境界として機能する任意のパブリックプロパティを保護する

> [!tip] モデルのプロパティはデフォルトで安全
> Eloquentモデルをパブリックプロパティに格納すると、LivewireはIDが改ざんされないように自動的に保証します。`#[Locked]`属性は必要ありません。
> ```php
> <?php // resources/views/components/post/⚡show.blade.php
>
> use Livewire\Component;
> use App\Models\Post;
>
> new class extends Component {
>     public Post $post; // Already protected [tl! highlight]
>
>     public function mount($id)
>     {
>         $this->post = Post::find($id);
>     }
> };
> ```

## なぜ`protected`プロパティではないのか

機密データに`protected`プロパティをそのまま使えないのはなぜか疑問に思うかもしれません。

Livewireはリクエスト間でパブリックプロパティのみを永続化することに注意してください。`protected`プロパティは静的なハードコード値には問題なく使えますが、実行時に保存する必要があるデータは、リクエスト間で適切に永続化するためにパブリックプロパティを使用する必要があります。

ここで`#[Locked]`が不可欠になります。パブリックプロパティの永続性を保ちつつ、クライアント側の改ざんから保護できます。

## Livewireはこれを自動的に行えないのか？

理想的な世界では、Livewireはデフォルトでプロパティをロックし、そのプロパティに`wire:model`を使用している場合のみ変更を許可するでしょう。

残念ながら、それにはLivewireがすべてのBladeテンプレートを解析し、`wire:model`や同様のAPIがプロパティを変更するかどうかを理解する必要があります。

技術的およびパフォーマンス的なオーバーヘッドが増えるだけでなく、Alpineやその他のカスタムJavaScriptのようなものがプロパティを変更するかどうかを検出することは不可能です。

そのため、Livewireはデフォルトでパブリックプロパティを自由に変更可能にしつつ、必要に応じてロックするためのツールを開発者に提供し続けます。
