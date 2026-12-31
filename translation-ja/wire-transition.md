
`wire:transition` は、ブラウザネイティブの [View Transitions API](https://developer.mozilla.org/en-US/docs/Web/API/View_Transitions_API) を使用して、要素が表示・非表示・変化するときにスムーズなアニメーションを有効にします。

JavaScriptベースのアニメーションライブラリとは異なり、View Transitionsはハードウェアアクセラレーションを利用し、ブラウザがネイティブに処理するため、オーバーヘッドが少なくよりスムーズなアニメーションになります。

## 基本的な使い方

Livewireの更新中に追加、削除、または変更される可能性のある要素には、`wire:transition` を追加します。

```php
class ShowPost extends Component
{
    public Post $post;

    public $showComments = false;
}
```

```blade
<div>
    <button wire:click="$toggle('showComments')">Toggle comments</button>

    @if ($showComments)
        <div wire:transition> <!-- [tl! highlight] -->
            @foreach ($post->comments as $comment)
                <div>{{ $comment->body }}</div>
            @endforeach
        </div>
    @endif
</div>
```

コメントが表示または非表示になると、ブラウザはそれらを突然表示・非表示にするのではなく、スムーズにクロスフェードします。

## 名前付きトランジション

デフォルトでは、Livewireは `wire:transition` を持つ要素に view-transition-name `match-element` を割り当てます。より高度なトランジション効果を有効にするために、カスタム名を指定できます。

```blade
<div wire:transition="sidebar">...</div>
```

これにより、要素の `view-transition-name` CSSプロパティを `sidebar` に設定し、CSSでターゲットにしてカスタムアニメーションを適用できます。

## CSSでアニメーションをカスタマイズする

View Transitionsは完全にCSSで制御できます。view-transitionの疑似要素をターゲットにすることで、アニメーションをカスタマイズできます。

```css
/* Customize the transition for a specific element */
::view-transition-old(sidebar) {
    animation: 300ms ease-out both slide-out;
}

::view-transition-new(sidebar) {
    animation: 300ms ease-in both slide-in;
}

@keyframes slide-out {
    to { transform: translateX(-100%); }
}

@keyframes slide-in {
    from { transform: translateX(100%); }
}
```

View Transitions APIは、スタイルを設定できる3つの疑似要素を提供します。
- `::view-transition-old(name)` — 退出する要素のスナップショット
- `::view-transition-new(name)` — 進入する要素のスナップショット
- `::view-transition-group(name)` — 両方のスナップショットのコンテナ

## トランジションタイプ

ステップウィザードのように方向に応じて異なるアニメーションが必要な、より複雑なシナリオでは、トランジションタイプを使用できます。これにより、「forward」と「backward」で異なるアニメーションを適用できます。

トランジションタイプを設定するには、`$this->transition()` メソッドを使用します。

```php
class Wizard extends Component
{
    public $step = 1;

    public function goToStep($step)
    {
        $this->transition(type: $step > $this->step ? 'forward' : 'backward');

        $this->step = $step;
    }
}
```

次に、CSSで `:active-view-transition-type()` セレクタを使用して、そのタイプをターゲットにします。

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

常に同じ方向に遷移するメソッドには、代わりに `#[Transition]` 属性を使用できます。

```php
use Livewire\Attributes\Transition;

class Wizard extends Component
{
    public $step = 1;

    #[Transition(type: 'forward')]
    public function next()
    {
        $this->step++;
    }

    #[Transition(type: 'backward')]
    public function previous()
    {
        $this->step--;
    }
}
```

### 型付きスワップ中の名前なしトランジション

型付きトランジションが有効な場合、Livewireはそのスワップを1つのまとまった単位として扱います。そのスワップ内の*名前なし* `wire:transition` 要素は名前なしのままで、ブラウザのデフォルトのフェードを持つ独立したグループになるのではなく、親のスナップショットとともに動きます。

```blade
<div wire:transition="slide">
    <p>Step content</p>

    {{-- Unnamed: rides along with the parent's "slide" during a typed swap --}}
    <div wire:transition>
        <button>Save</button>
    </div>
</div>
```

型付きスワップ中に内側の要素を独立してアニメーションさせたい場合は、明示的な名前を付けます。

```blade
<div wire:transition="badge">...</div>
```

型付きトランジションの外（バリデーションエラーが表示されるような通常のモーフ）では、名前なしの `wire:transition` 要素は引き続き `match-element` を使用し、以前と同じように独立してアニメーションします。

## トランジションをスキップする

特定のアクションでトランジションを無効にしたい場合があります。たとえば、アニメーションなしで最初のステップに即座にジャンプすべき「リセット」ボタンなどです。

現在のリクエストでトランジションを無効にするには、`$this->skipTransition()` を使用します。

```php
public function reset()
{
    $this->skipTransition();

    $this->step = 1;
}
```

または、`skip: true` を指定した `#[Transition]` 属性を使用します。

```php
use Livewire\Attributes\Transition;

#[Transition(skip: true)]
public function reset()
{
    $this->step = 1;
}
```

## モーション軽減設定への配慮

Livewireはユーザーの [prefers-reduced-motion](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion#user_preferences) 設定を自動的に尊重します。これが有効な場合、モーションに敏感なユーザーに不快感を与えないよう、トランジションは無効になります。

## ブラウザサポート

Chrome 111+、Edge 111+、Safari 18+はView Transitionsをサポートしています。View Transitionsをサポートしていないブラウザでは、要素はアニメーションなしで表示・非表示になります。機能自体は動作しますが、視覚的なトランジションが起きないだけです。

> [!warning] Firefoxのサポートは限定的です
> Firefox 144+は基本的なview transitionsをサポートしますが、トランジションタイプはサポートしません。

[caniuse.comでブラウザサポートを確認する →](https://caniuse.com/view-transitions)

## ページ訪問間のトランジション

`wire:transition` はコンポーネントの更新中に要素をアニメーションさせます。代わりに `wire:navigate` によるページ訪問間で要素をアニメーションさせるには、`.navigate` 修飾子を使用します。

```blade
<h2 wire:transition.navigate="post-{{ $post->id }}">{{ $post->title }}</h2>
```

このディレクティブは要素スコープです。ページ訪問中にアニメーションするのはマークした領域のみで、マークしていないレイアウト要素は静止したままです。名前なしのディレクティブは1つのプライマリ領域を識別します。追加の領域や共有要素には明示的な名前を使用してください。詳細は[Navigateのドキュメント](/docs/4.x/navigate#animating-page-visits-with-view-transitions)を参照してください。

## 関連項目

- **[wire:show](/docs/4.x/wire-show)** — CSS displayで表示を切り替える
- **[Navigate](/docs/4.x/navigate#animating-page-visits-with-view-transitions)** — `.navigate` でページ訪問間をアニメーションする
- **[ローディング状態](/docs/4.x/loading-states)** — リクエスト中のローディングインジケーターを表示する
- **[Alpine Transitions](https://alpinejs.dev/directives/transition)** — より複雑なアニメーションのニーズに

## リファレンス

| ディレクティブ | 説明 |
|-----------|-------------|
| `wire:transition` | `match-element` を使用してコンポーネント更新中に要素をアニメーションする |
| `wire:transition="name"` | コンポーネント更新中に名前付き要素をアニメーションする |
| `wire:transition.navigate` | ページのプライマリ要素領域を訪問間でアニメーションする |
| `wire:transition.navigate="name"` | 名前付き領域または共有要素を訪問間でアニメーションする |

| 修飾子 | 説明 |
|----------|-------------|
| `.navigate` | コンポーネント更新の代わりにページ訪問間で要素をトランジションする。名前なしの場合はページのプライマリ領域になります。名前付きの場合は追加の領域または共有要素になります。 |
