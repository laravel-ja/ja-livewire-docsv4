
Livewire を使うと、`wire:model` を使ってコンポーネントのプロパティの値をフォーム入力と簡単にバインドできます。

以下は、`wire:model` を使用して、"Create Post" コンポーネントで `$title` および `$content` プロパティをフォーム入力とバインドする簡単な例です。

```php
use Livewire\Component;
use App\Models\Post;

class CreatePost extends Component
{
    public $title = '';

    public $content = '';

    public function save()
    {
		$post = Post::create([
			'title' => $this->title
			'content' => $this->content
		]);

        // …
    }
}
```

```blade
<form wire:submit="save">
    <label>
        <span>Title</span>

        <input type="text" wire:model="title"> <!-- [tl! highlight] -->
    </label>

    <label>
        <span>Content</span>

        <textarea wire:model="content"></textarea> <!-- [tl! highlight] -->
    </label>

	<button type="submit">Save</button>
</form>
```

両方の入力が `wire:model` を使用しているため、「Save」ボタンを押すと、それらの値はサーバのプロパティと同期します。

> [!warning] "なぜ入力してもコンポーネントがライブアップデートしないのですか？"
> ブラウザでこれを試して、タイトルが自動的に更新されない理由がわからない場合、それはLivewireは「アクション」を送信したとき—submitボタンを押すようなとき—にのみコンポーネントを更新し、ユーザーがフィールドに入力したときには更新しないからです。これによりネットワークリクエストを削減し、パフォーマンスが向上します。ユーザーが入力するときに「ライブ」更新を有効にするには、代わりに`wire:model.live`を使用できます。[データバインディングの詳細はこちら](/docs/4.x/properties#data-binding)。

## 更新タイミングのカスタマイズ

デフォルトでは、Livewire はアクションを実行したとき（`wire:click` や `wire:submit` など）にのみネットワークリクエストを送信し、`wire:model` 入力を更新したときは送信しません。

これによりネットワークリクエストを削減し、Livewire のパフォーマンスが大幅に向上するとともに、ユーザーによりスムーズな体験を提供します。

ただし、リアルタイムバリデーションなど、サーバをより頻繁に更新したい場合があります。

### ライブ更新

ユーザーが入力フィールドに入力するときにプロパティの更新をサーバに送信するには、`wire:model` に `.live` 修飾子を追加します。

```html
<input type="text" wire:model.live="title">
```

#### デバウンスのカスタマイズ

デフォルトでは、`wire:model.live` を使用すると、Livewire はサーバの更新に 150 ミリ秒のデバウンスを追加します。これは、ユーザーが継続的に入力している場合、Livewire はリクエストを送信する前に、ユーザーが 150 ミリ秒間入力を停止するまで待機することを意味します。

このタイミングは、`.live`の後に`.debounce.Xms`を追加することでカスタマイズできます。デバウンスを250ミリ秒に変更する例は次のとおりです。

```html
<input type="text" wire:model.live.debounce.250ms="title">
```

### 「blur」イベントでの更新

`.blur`修飾子は、ユーザーが入力から離れるまで同期を遅延させます。

```html
<input type="text" wire:model.blur="title">
```

blur時にネットワークリクエストも送信するには、`.live`を追加します。

```html
<input type="text" wire:model.blur.live="title">
```

### 「change」イベントでの更新

`.change`修飾子はchangeイベントでトリガーします。これはselect要素に便利です。

```html
<select wire:model.change="state">...</select>

<!-- ネットワークリクエスト付き-->
<select wire:model.change.live="state">...</select>
```

### 「enter」キーでの更新

`.enter`修飾子は、ユーザーがEnterキーを押したときに同期します。

```html
<input type="text" wire:model.enter="search">

<!-- ネットワークリクエスト付き-->
<input type="text" wire:model.enter.live="search">
```

## 入力フィールド

Livewire は、ほとんどのネイティブ入力要素をすぐにサポートしています。つまり、ブラウザの任意の入力要素に `wire:model` をアタッチして、プロパティをそれらに簡単にバインドできるはずです。

以下は、利用可能なさまざまな入力タイプと、Livewire コンテキストでのそれらの使用方法をまとめた包括的なリストです。

### テキスト入力

まず第一に、テキスト入力はほとんどのフォームの基盤です。以下は、「title」という名前のプロパティをテキスト入力にバインドする方法です。

```blade
<input type="text" wire:model="title">
```

### テキストエリア入力

Textarea 要素も同様に簡単です。textarea に `wire:model` を追加するだけで、値をバインドします。

```blade
<textarea type="text" wire:model="content"></textarea>
```

「content」の値を文字列で初期化している場合、Livewire はその値で textarea を埋めます。以下のようなことを行う必要はありません。

```blade
<!-- 警告：このスニペットは、すべきでないことを示しています... -->

<textarea type="text" wire:model="content">{{ $content }}</textarea>
```

### チェックボックス

チェックボックスは、ブール値プロパティを切り替える場合など、単一の値に使用できます。または、チェックボックスを使用して、関連する値のグループ内の単一の値を切り替えることもできます。両方のシナリオについて説明します。

#### 単一のチェックボックス

サインアップフォームの最後に、ユーザーがメールの更新にオプトインできるチェックボックスがある場合があります。このプロパティを `$receiveUpdates` と呼ぶことができます。`wire:model` を使用して、この値をチェックボックスに簡単にバインドできます。

```blade
<input type="checkbox" wire:model="receiveUpdates">
```

これで、`$receiveUpdates` の値が `false` の場合、チェックボックスはオフになります。もちろん、値が `true` の場合、チェックボックスはオンになります。

#### 複数のチェックボックス

次に、ユーザーが更新を受信するかどうかを決定できることに加えて、クラスに `$updateTypes` という配列プロパティがあり、ユーザーがさまざまな更新タイプから選択できるとします。

```php
public $updateTypes = [];
```

複数のチェックボックスを `$updateTypes` プロパティにバインドすることにより、ユーザーは複数の更新タイプを選択でき、それらを `$updateTypes` 配列プロパティに追加します。

```blade
<input type="checkbox" value="email" wire:model="updateTypes">
<input type="checkbox" value="sms" wire:model="updateTypes">
<input type="checkbox" value="notification" wire:model="updateTypes">
```

たとえば、ユーザーが最初の 2 つのボックスをオンにし、3 番目のボックスをオンにしない場合、`$updateTypes` の値は `["email", "sms"]` になります。

### ラジオボタン

単一のプロパティの 2 つの異なる値を切り替えるには、ラジオボタンを使用します。

```blade
<input type="radio" value="yes" wire:model="receiveUpdates">
<input type="radio" value="no" wire:model="receiveUpdates">
```

### セレクトドロップダウン

Livewire を使用すると、`<select>` ドロップダウンを簡単に操作できます。ドロップダウンに `wire:model` を追加すると、現在選択されている値を、指定したプロパティにバインドし、その逆も同様です。

さらに、選択するオプションに手作業で `selected` を追加する必要はありません。Livewire が自動的に処理します。

以下は、静的な州のリストを入れたセレクトドロップダウンの例です。

```blade
<select wire:model="state">
    <option value="AL">Alabama</option>
    <option value="AK">Alaska</option>
    <option value="AZ">Arizona</option>
    ...
</select>
```

特定の州を選択すると（たとえば、「Alaska」）、コンポーネントの `$state` プロパティを `AK` に設定します。値を「AK」ではなく「Alaska」に設定する場合は、`<option>` 要素から `value=""` 属性を完全に省略できます。

多くの場合、Blade を使用してドロップダウンオプションを動的に構築します。

```blade
<select wire:model="state">
    @foreach (\App\Models\State::all() as $state)
        <option value="{{ $state->id }}">{{ $state->label }}</option>
    @endforeach
</select>
```

デフォルトで特定のオプションを選択していない場合は、「都道府県を選択...」などのグレー表示のプレースホルダーオプションをデフォルトで表示します。

```blade
<select wire:model="state">
    <option disabled value="">都道府県を選択...</option>

    @foreach (\App\Models\State::all() as $state)
        <option value="{{ $state->id }}">{{ $state->label }}</option>
    @endforeach
</select>
```

ご覧のとおり、テキスト入力のように select メニューには「placeholder」属性はありません。代わりに、リストの最初のオプションとして `disabled` オプション要素を追加する必要があります。

### 依存セレクトドロップダウン

場合によっては、ある select メニューを別の select メニューに依存させたい場合があります。たとえば、選択した州に基づいて変化する都市のリストなどです。

ほとんどの場合、これは期待どおりに機能しますが、重要な注意点が 1 つあります。変更する select に `wire:key` を追加して、オプションが変わったときに Livewire がその値を正しく更新するようにする必要があります。

以下は、州と都市の 2 つの select の例です。州の select が変わると、都市の select のオプションが適切に変わります。

```blade
<!-- States select menu... -->
<select wire:model.live="selectedState">
    @foreach (State::all() as $state)
        <option value="{{ $state->id }}">{{ $state->label }}</option>
    @endforeach
</select>

<!-- Cities dependent select menu... -->
<select wire:model.live="selectedCity" wire:key="{{ $selectedState }}"> <!-- [tl! highlight] -->
    @foreach (City::whereStateId($selectedState->id)->get() as $city)
        <option value="{{ $city->id }}">{{ $city->label }}</option>
    @endforeach
</select>
```

繰り返しますが、ここで標準でないのは、2 番目の select に追加した `wire:key` だけです。これにより、州が変わったときに、「selectedCity」の値を適切にリセットします。

### 複数選択ドロップダウン

「multiple」select メニューを使用している場合、Livewire は期待どおりに機能します。この例では、州を選択すると `$states` 配列プロパティに追加し、選択を解除すると削除します。

```blade
<select wire:model="states" multiple>
    <option value="AL">Alabama</option>
    <option value="AK">Alaska</option>
    <option value="AZ">Arizona</option>
    ...
</select>
```

## イベントの伝播

デフォルトでは、`wire:model`は要素自体で直接発生したinput/changeイベントのみをリッスンし、子要素からバブリングするイベントはリッスンしません。これにより、他のフォーム入力を含むモーダルやアコーディオンなどのコンテナ要素で`wire:model`を使用したときに予期しない動作を防ぎます。

たとえば、`wire:model="showModal"`のモーダルとその内部の入力フィールドがある場合、その入力をクリアしてもchangeイベントがバブリングして誤ってモーダルが閉じることはありません。

### 子イベントのリッスン

子要素からバブリングするイベントにも`wire:model`を反応させたいまれなケースでは、`.deep`修飾子を使用できます。

```blade
<div wire:model.deep="value">
    <input type="text"> <!-- Changes here will update $value -->
</div>
```

> [!warning] `.deep`は慎重に使用してください
> ほとんどのユースケースでは子イベントをリッスンする必要はありません。子孫要素からのイベントを特別にキャプチャする必要がある場合にのみ、`.deep`を使用してください。

## ネストしたプロパティへのアクセス

`wire:model`は、ネストしたプロパティ、配列要素、フォームオブジェクトフィールドへのバインドにドット表記をサポートしています。

```blade
<input type="text" wire:model="address.city">

<input type="text" wire:model="items.0.name">

<input type="text" wire:model="form.title">
```

代替としてブラケット表記も使用できます。

```blade
<input type="text" wire:model="address['city']">

<input type="text" wire:model="items[0].name">
```

どちらの表記も同等です — `address['city']`は`address.city`と同じパスを解決します。ブラケット表記とドット表記は単一の式内で自由に混在させることができます。

## レンダリングのスキップ

`.renderless`修飾子は、コンポーネントを再レンダリングせずにライブモデルの更新をサーバに送信します。

```blade
<input type="text" wire:model.renderless.live="search">
```

これは、サーバに永続化する必要があるが、メッセージ完了後に現在のDOMをモーフしないモデル更新に役立ちます。

`.renderless`はサーバメッセージにのみ影響するため、`.live`と一緒に使用してください。

## さらに深く掘り下げる

HTMLフォームのコンテキストで`wire:model`を使用する方法の詳細については、[Livewireフォームのドキュメントページ](/docs/4.x/forms)を参照してください。

## 関連情報

- **[フォーム](/docs/4.x/forms)** — Livewireでフォームを構築するための完全ガイド
- **[プロパティ](/docs/4.x/properties)** — データバインディングとプロパティ管理を理解する
- **[バリデーション](/docs/4.x/validation)** — バインドしたプロパティをリアルタイムでバリデーションする
- **[ファイルアップロード](/docs/4.x/uploads)** — wire:modelでファイル入力をバインドする

## リファレンス

```blade
wire:model="propertyName"
wire:model="property.nested"
wire:model="property['nested']"
wire:model="property[0]"
```

### 修飾子

| 修飾子 | 説明 |
|----------|-------------|
| `.live` | サーバに更新を送信する |
| `.blur` | blur時のみ更新する |
| `.change` | change時のみ更新する |
| `.enter` | enterキーのみ更新する |
| `.lazy` | change時に更新しネットワークリクエストを送信する（v3互換） |
| `.debounce.Xms` | 更新をデバウンスする（`.live`と併用） |
| `.throttle.Xms` | 更新をスロットルする（`.live`と併用） |
| `.number` | サーバで値を`int`にキャストする |
| `.boolean` | サーバで値を`bool`にキャストする |
| `.fill` | HTMLの`value`属性から初期値を使用する |
| `.deep` | 子要素からのイベントもリッスンする |
| `.renderless` | ライブモデル更新後の再レンダリングをスキップする |
| `.preserve-scroll` | 更新中もスクロール位置を維持する |
