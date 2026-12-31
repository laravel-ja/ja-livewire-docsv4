
Livewireは、リクエスト間でコンポーネントをJSONにデハイドレート（シリアライズ）し、PHPコンポーネントにハイドレート（アンシリアライズ）するため、そのプロパティはJSONシリアライズ可能である必要があります。

PHPは標準で、ほとんどのプリミティブ値を簡単にJSONにシリアライズできます。しかし、Livewireコンポーネントがより洗練されたプロパティ型（モデル、コレクション、Carbonインスタンス、Stringableなど）をサポートするためには、より堅牢なシステムが必要です。

したがって、Livewireは「シンセサイザ」と呼ばれる拡張ポイントを提供し、ユーザーは任意のカスタムプロパティ型をサポートできます。

> [!tip] まずハイドレーションを理解してください
> シンセサイザを使用する前に、Livewireのハイドレーションシステムを完全に理解しておくことをお勧めします。[ハイドレーションに関するドキュメント](/docs/4.x/hydration)を読むことで、より詳しく学ぶことができます。

## シンセサイザの理解

カスタムシンセサイザの作成を検討する前に、Livewireが[Laravel Stringables](https://laravel.com/docs/strings)をサポートするために使用する内部シンセサイザを見てみましょう。

アプリケーションに次の`CreatePost`コンポーネントが含まれているとします。

```php
class CreatePost extends Component
{
    public $title = '';
}
```

リクエスト間で、Livewireはこのコンポーネントの状態を次のようなJSONオブジェクトにシリアライズするかもしれません。

```js
state: { title: '' },
```

次に、`$title`プロパティの値がプレーンな文字列ではなくStringableであるより高度な例を考えてみましょう。

```php
class CreatePost extends Component
{
    public $title = '';

    public function mount()
    {
        $this->title = str($this->title);
    }
}
```

このコンポーネントの状態を表すデハイドレート済みのJSONは、プレーンな空文字列の代わりに[メタデータタプル](/docs/4.x/hydration#deeply-nested-tuples)を含んでいます。

```js
state: { title: ['', { s: 'str' }] },
```

Livewireは、このタプルを使用して、次のリクエストで`$title`プロパティをStringableにハイドレートできます。

シンセサイザの外側から見た動作は確認できたので、Livewire内部のStringableシンセサイザの実際のソースコードを以下に示します。

```php
use Illuminate\Support\Stringable;

class StringableSynth extends Synth
{
    public static $key = 'str';

    public static function match($target)
    {
        return $target instanceof Stringable;
    }

    public function dehydrate($target)
    {
        return [$target->__toString(), []];
    }

    public function hydrate($value)
    {
        return str($value);
    }
}
```

これを一つずつ分解してみましょう。

最初は`$key`プロパティです。

```php
public static $key = 'str';
```

すべてのシンセサイザは、`['', { s: 'str' }]`のような[メタデータタプル](/docs/4.x/hydration#deeply-nested-tuples)をStringableに変換するためにLivewireが使用する静的な`$key`プロパティを含んでいる必要があります。気づいたかもしれませんが、各メタデータタプルには、このキーを参照する`s`キーがあります。

逆に、Livewireがプロパティをデハイドレートしている場合、シンセサイザの静的な`match()`関数を使用して、この特定のシンセサイザが現在のプロパティをデハイドレートするのに適した候補であるかどうかを判定します（`$target`はプロパティの現在の値です）。

```php
public static function match($target)
{
    return $target instanceof Stringable;
}
```

`match()`がtrueを返した場合、`dehydrate()`メソッドを使用して、プロパティのPHP値を入力として受け取り、JSON化可能な[メタデータ](/docs/4.x/hydration#deeply-nested-tuples)タプルを返します。

```php
public function dehydrate($target)
{
    return [$target->__toString(), []];
}
```

さて、次のリクエストの開始時に、このシンセサイザがタプル内の`{ s: 'str' }`キーでマッチした後、Livewireは`hydrate()`メソッドを呼び出してプロパティの生のJSON表現を渡し、プロパティに割り当てるための完全なPHP互換の値を返すことを期待します。

```php
public function hydrate($value)
{
    return str($value);
}
```

## カスタムシンセサイザの登録

カスタムプロパティをサポートするために独自のシンセサイザを作成する方法を示すために、次の`UpdateProperty`コンポーネントを例として使用します。

```php
class UpdateProperty extends Component
{
    public Address $address;

    public function mount()
    {
        $this->address = new Address();
    }
}
```

`Address`クラスのソースコードを以下に示します。

```php
namespace App\Dtos\Address;

class Address
{
    public $street = '';
    public $city = '';
    public $state = '';
    public $zip = '';
}
```

`Address`型のプロパティをサポートするために、次のシンセサイザを使用できます。

```php
use App\Dtos\Address;

class AddressSynth extends Synth
{
    public static $key = 'address';

    public static function match($target)
    {
        return $target instanceof Address;
    }

    public function dehydrate($target)
    {
        return [[
            'street' => $target->street,
            'city' => $target->city,
            'state' => $target->state,
            'zip' => $target->zip,
        ], []];
    }

    public function hydrate($value)
    {
        $instance = new Address;

        $instance->street = $value['street'];
        $instance->city = $value['city'];
        $instance->state = $value['state'];
        $instance->zip = $value['zip'];

        return $instance;
    }
}
```

アプリケーションでグローバルに利用できるようにするには、Livewireの`propertySynthesizer`メソッドを使用して、サービスプロバイダのブートメソッドからシンセサイザを登録できます。

```php
class AppServiceProvider extends ServiceProvider
{
    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        Livewire::propertySynthesizer(AddressSynth::class);
    }
}
```

## データバインディングのサポート

上記の`UpdateProperty`の例を使用すると、`Address`オブジェクトのプロパティへ`wire:model`を直接バインディングできるようにしたくなるでしょう。シンセサイザを使用すると、`get()`メソッドと`set()`メソッドを使ってこれをサポートできます。

```php
use App\Dtos\Address;

class AddressSynth extends Synth
{
    public static $key = 'address';

    public static function match($target)
    {
        return $target instanceof Address;
    }

    public function dehydrate($target)
    {
        return [[
            'street' => $target->street,
            'city' => $target->city,
            'state' => $target->state,
            'zip' => $target->zip,
        ], []];
    }

    public function hydrate($value)
    {
        $instance = new Address;

        $instance->street = $value['street'];
        $instance->city = $value['city'];
        $instance->state = $value['state'];
        $instance->zip = $value['zip'];

        return $instance;
    }

    public function get(&$target, $key) // [tl! highlight:8]
    {
        return $target->{$key};
    }

    public function set(&$target, $key, $value)
    {
        $target->{$key} = $value;
    }
}
```

## 配列形式のシンセサイザ

プロパティの更新中、Livewireはネストした値をハイドレートするために、前回のスナップショットのシンセサイザメタデータを再利用することがあります。シンセサイザが常に値を配列としてシリアライズする場合は、`ArrayShapedSynth`インターフェイスを実装してください。

```php
use Livewire\Mechanisms\HandleComponents\Synthesizers\ArrayShapedSynth;
use Livewire\Mechanisms\HandleComponents\Synthesizers\Synth;

class AddressSynth extends Synth implements ArrayShapedSynth
{
    // …
}
```

これは、トップレベルまたはネストした更新が前の値を非配列値に置き換えるときに、Livewireがシンセサイザを実行しないように指示します。代わりに、Livewireは受信した値を置換値として扱います。配列の更新は通常どおりシンセサイザを通ります。

シンセサイザの`hydrate()`メソッドが配列を必要とする場合にのみ、このインターフェイスを実装してください。日付、Enum、整数、浮動小数点数、文字列などのスカラ値をハイドレートするシンセサイザは、これを実装すべきではありません。このインターフェイスがなければ、Livewireは後方互換性のために、非配列の更新に前回のシンセサイザメタデータを適用し続けます。
