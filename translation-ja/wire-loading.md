
ローディングインジケーターは、優れたユーザーインターフェイスを作成する上で重要な要素です。サーバにリクエストを送信している際に、ユーザーに視覚的なフィードバックを提供し、処理の完了を待っていることを知らせます。

> [!tip] 代わりにdata-loadingの使用を検討してください
> `wire:loading`は単純な表示/非表示のシナリオには優れていますが、Livewire v4ではネットワークリクエストをトリガーする要素に自動的に`data-loading`属性を導入しています。このアプローチはしばしばよりシンプルで柔軟です—`wire:target`ディレクティブなしでTailwindを使用してローディング状態を直接スタイル設定でき、他のコンポーネントにイベントを発行する場合でもシームレスに機能します。[data-loadingの詳細はこちら →](/docs/4.x/loading-states)

## 基本的な使用法

Livewireは、ローディングインジケーターを制御するためのシンプルかつ非常に強力な構文を提供します。それが `wire:loading` です。`wire:loading` を任意の要素に追加すると、デフォルトでその要素は非表示になり（CSSで `display: none` を使用）、リクエストをサーバに送信すると表示されます。

以下は、`CreatePost` コンポーネントのフォームで `wire:loading` を使用してローディングメッセージを切り替える基本的な例です。

```blade
<form wire:submit="save">
    <!-- … -->

    <button type="submit">Save</button>

    <div wire:loading> <!-- [tl! highlight:2] -->
        Saving post...
    </div>
</form>
```

ユーザーが「Save」を押すと、「save」アクションを実行している間、ボタンの下に「Saving post...」というメッセージが表示されます。メッセージは、サーバからの応答を受信してLivewireが処理すると消えます。

### 要素の削除

あるいは、逆の効果を得るために `.remove` を追加して、要素をデフォルトで表示し、サーバへのリクエスト中に非表示にできます。

```blade
<div wire:loading.remove>...</div>
```

## クラスの切り替え

要素の表示/非表示を切り替えるだけでなく、サーバへのリクエスト中にCSSクラスをオン/オフすることで、既存の要素のスタイルを変更すると便利なことがよくあります。このテクニックは、背景色の変更、不透明度の低下、回転アニメーションの実行などに使用できます。

以下は、[Tailwind](https://tailwindcss.com/) クラス `opacity-50` を使用して、フォームの送信中に「Save」ボタンを薄くする簡単な例です。

```blade
<button wire:loading.class="opacity-50">Save</button>
```

要素の切り替えと同様に、`wire:loading` ディレクティブに `.remove` を追加することで、逆のクラス操作を実行できます。以下の例では、「Save」ボタンを押すと、ボタンの `bg-blue-500` クラスを削除します。

```blade
<button class="bg-blue-500" wire:loading.class.remove="bg-blue-500">
    Save
</button>
```

## 属性の切り替え

デフォルトでは、フォームを送信すると、Livewireは自動的に送信ボタンを無効にし、フォームの処理中に各入力要素に `readonly` 属性を追加します。

ただし、このデフォルトの動作に加えて、Livewireは `.attr` 修飾子を提供し、要素の他の属性を切り替えたり、フォーム外の要素の属性を切り替えたりできます。

```blade
<button
    type="button"
    wire:click="remove"
    wire:loading.attr="disabled"
>
    Remove
</button>
```

上記のボタンは送信ボタンではないため、押してもLivewireのデフォルトのフォーム処理動作がこれを無効にすることはありません。代わりに、この動作を実現するために `wire:loading.attr="disabled"` を手作業で追加しました。

## 特定のアクションをターゲットにする

デフォルトでは、コンポーネントがサーバにリクエストを行うたびに、`wire:loading` をトリガーします。

ただし、サーバリクエストをトリガーできる複数の要素を持つコンポーネントでは、ローディングインジケーターを個々のアクションに絞り込む必要があります。

たとえば、次の「Save post」フォームを考えてみましょう。フォームを送信する「Save」ボタンに加えて、コンポーネントで「remove」アクションを実行する「Remove」ボタンもあるかもしれません。

次の `wire:loading` 要素に `wire:target` を追加することで、「Remove」ボタンをクリックしたときにのみローディングメッセージを表示するようにLivewireに指示できます。

```blade
<form wire:submit="save">
    <!-- … -->

    <button type="submit">Save</button>

    <button type="button" wire:click="remove">Remove</button>

    <div wire:loading wire:target="remove">  <!-- [tl! highlight:2] -->
        Removing post...
    </div>
</form>
```

上記の「Remove」ボタンを押すと、「Removing post...」というメッセージがユーザーに表示されます。ただし、「Save」ボタンを押した場合は、メッセージは表示されません。

### 複数のアクションをターゲットにする

ページ上のすべてではなく一部のアクションにだけ `wire:loading` を反応させたい場合があります。このような場合は、コンマで区切って複数のアクションを `wire:target` に渡すことができます。例。

```blade
<form wire:submit="save">
    <input type="text" wire:model.live.blur="title">

    <!-- … -->

    <button type="submit">Save</button>

    <button type="button" wire:click="remove">Remove</button>

    <div wire:loading wire:target="save, remove">  <!-- [tl! highlight:2] -->
        Updating post...
    </div>
</form>
```

ローディングインジケーター（「Updating post...」）は、「Remove」または「Save」ボタンを押したときにのみ表示され、`$title` フィールドをサーバに送信しているときは表示されなくなります。

### アクションパラメーターをターゲットにする

ページ上の複数の場所から同じアクションを異なるパラメーターでトリガーする状況では、追加のパラメーターを渡すことによって、`wire:target` を特定のアクションにさらに絞り込むことができます。たとえば、ページ上の各投稿に「Remove」ボタンが存在する次のシナリオを考えてみましょう。

```blade
<div>
    @foreach ($posts as $post)
        <div wire:key="{{ $post->id }}">
            <h2>{{ $post->title }}</h2>

            <button wire:click="remove({{ $post->id }})">Remove</button>

            <div wire:loading wire:target="remove({{ $post->id }})">  <!-- [tl! highlight:2] -->
                Removing post...
            </div>
        </div>
    @endforeach
</div>
```

`{{ $post->id }}` を `wire:target="remove"` に渡さないと、ページ上のいずれかのボタンをクリックしたときに「Removing post...」というメッセージが表示されます。

ただし、`wire:target` の各インスタンスに一意のパラメーターを渡しているため、Livewireは、一致するパラメーターを「remove」アクションに渡した場合にのみ、ローディングメッセージを表示します。

### プロパティの更新をターゲットにする

Livewireでは、プロパティの名前を `wire:target` ディレクティブに渡すことによって、特定のコンポーネントプロパティの更新をターゲットにすることもできます。

ユーザーが入力する際に `wire:model.live` を使ってリアルタイムバリデーションを行う、`username` という名前のフォーム入力の次の例を考えてみましょう。

```blade
<form wire:submit="save">
    <input type="text" wire:model.live="username">
    @error('username') <span>{{ $message }}</span> @enderror

    <div wire:loading wire:target="username"> <!-- [tl! highlight:2] -->
        Checking availability of username...
    </div>

    <!-- … -->
</form>
```

ユーザーが入力フィールドに入力すると、新しいユーザー名でサーバを更新したときに、「Checking availability...」というメッセージが表示されます。

### 特定のローディングターゲットを除外する

特定のプロパティまたはアクションを除く、すべてのLivewireリクエストに対してローディングインジケーターを表示したい場合があります。このような場合は、次のように `wire:target.except` 修飾子を使用できます。

```blade
<div wire:loading wire:target.except="download">...</div>
```

上記のローディングインジケーターは、コンポーネント上の「download」アクションを除く、すべてのLivewire更新リクエストに対して表示されるようになります。

## CSSのdisplayプロパティのカスタマイズ

`wire:loading` を要素に追加すると、Livewireは要素のCSS `display` プロパティを更新して、要素の表示と非表示を切り替えます。デフォルトでは、Livewireは非表示に `none` を、表示に `inline-block` を使用します。

次の例のように、`flex` などの `inline-block` 以外の表示値を使用する要素を切り替える場合は、`wire:loading` に `.flex` を追加できます。

```blade
<div class="flex" wire:loading.flex>...</div>
```

以下は、使用可能な表示値の完全なリストです。

```blade
<div wire:loading.inline-flex>...</div>
<div wire:loading.inline>...</div>
<div wire:loading.block>...</div>
<div wire:loading.table>...</div>
<div wire:loading.flex>...</div>
<div wire:loading.grid>...</div>
```

## ローディングインジケーターの遅延

高速な接続では、更新が非常に迅速に行われるため、Livewireはローディングインジケーターを画面に短時間だけ表示してからすぐに削除することがよくあります。このような場合、インジケーターは役立つアフォーダンスというよりも、気を散らすものになります。

このため、Livewireは、インジケーターの表示を遅延させる `.delay` 修飾子を用意しています。たとえば、次のように `wire:loading.delay` を要素に追加するとします。

```blade
<div wire:loading.delay>...</div>
```

上記の要素は、リクエストに200ミリ秒を超える時間がかかる場合にのみ表示されます。リクエストがそれより前に完了した場合、ユーザーはインジケーターを見ることはありません。

ローディングインジケーターを遅延させる時間をカスタマイズするには、Livewireの便利なインターバルエイリアスのいずれかを使用できます。

```blade
<div wire:loading.delay.shortest>...</div> <!-- 50ms -->
<div wire:loading.delay.shorter>...</div>  <!-- 100ms -->
<div wire:loading.delay.short>...</div>    <!-- 150ms -->
<div wire:loading.delay>...</div>          <!-- 200ms -->
<div wire:loading.delay.long>...</div>     <!-- 300ms -->
<div wire:loading.delay.longer>...</div>   <!-- 500ms -->
<div wire:loading.delay.longest>...</div>  <!-- 1000ms -->
```

## data-loadingでのスタイル設定

Livewireは、ネットワークリクエストをトリガーする任意の要素に`data-loading`属性を自動的に追加します。これにより、`wire:loading`ディレクティブを使用せずにCSSまたはTailwindでローディング状態を直接スタイル設定できます。

### Tailwindのdata属性バリアントの使用

Tailwindの`data-loading`バリアントを使用して、要素のロード中にスタイルを適用できます。

```blade
<button
    wire:click="save"
    class="data-loading:opacity-50 data-loading:pointer-events-none"
>
    Save Changes
</button>
```

ボタンをクリックしてリクエストが進行中の間、自動的に半透明になりクリックできなくなります。

### CSSの使用

Tailwindを使用していない場合は、標準のCSSで`data-loading`属性をターゲットにできます。

```css
[data-loading] {
    opacity: 0.5;
    pointer-events: none;
}

button[data-loading] {
    background-color: #ccc;
    cursor: wait;
}
```

### 親要素と子要素のスタイル設定

`has-data-loading:`バリアントを使用して、子に`data-loading`がある場合に親要素をスタイル設定できます。

```blade
<div class="has-data-loading:opacity-50">
    <button wire:click="save">Save</button>
</div>
```

または、`in-data-loading:`バリアントを使用して、`data-loading`を持つ親から子要素をスタイル設定できます。

```blade
<button wire:click="save">
    <span class="in-data-loading:hidden">Save</span>
    <span class="hidden in-data-loading:block">Saving...</span>
</button>
```

## 関連情報

- **[ローディング状態](/docs/4.x/loading-states)** — data-loading属性を使用したモダンなアプローチ
- **[アクション](/docs/4.x/actions)** — アクション処理中にフィードバックを表示する
- **[フォーム](/docs/4.x/forms)** — フォーム送信の進行状況を表示する

## リファレンス

```blade
wire:loading
wire:target="action"
wire:target="property"
wire:target.except="action"
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.remove` | デフォルトで要素を表示し、ロード中は非表示にする |
| `.class="class-name"` | ロード中にCSSクラスを追加する |
| `.class.remove="class-name"` | ロード中にCSSクラスを削除する |
| `.attr="attribute"` | ロード中にHTML属性を追加する |
| `.delay` | インジケーターの表示を200ms遅延する |
| `.delay.shortest` | 50ms遅延する |
| `.delay.shorter` | 100ms遅延する |
| `.delay.short` | 150ms遅延する |
| `.delay.long` | 300ms遅延する |
| `.delay.longer` | 500ms遅延する |
| `.delay.longest` | 1000ms遅延する |
| `.inline-flex` | `inline-flex`のdisplay値を使用する |
| `.inline` | `inline`のdisplay値を使用する |
| `.block` | `block`のdisplay値を使用する |
| `.table` | `table`のdisplay値を使用する |
| `.flex` | `flex`のdisplay値を使用する |
| `.grid` | `grid`のdisplay値を使用する |
