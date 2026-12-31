LivewireコンポーネントをLaravelパッケージに含めるには、パッケージのサービスプロバイダで登録する必要があります。

## 単一ファイルとマルチファイルのコンポーネント

単一ファイル（SFC）およびマルチファイル（MFC）コンポーネントの場合は、サービスプロバイダの`boot()`メソッドで`addNamespace`を使用します。

```php
use Livewire\Livewire;

public function boot(): void
{
    Livewire::addNamespace(
        namespace: 'mypackage',
        viewPath: __DIR__ . '/../resources/views/livewire',
    );
}
```

これにより、パッケージの`resources/views/livewire`ディレクトリ内のすべてのSFCおよびMFCコンポーネントを、`mypackage`名前空間の下に登録します。

**使用法:**

```blade
<livewire:mypackage::counter />
<livewire:mypackage::users.table />
```

## クラスベースのコンポーネント

クラスベースのコンポーネントの場合は、追加のパラメータを指定し、Laravelにビューを登録する必要があります。

```php
use Livewire\Livewire;

public function boot(): void
{
    Livewire::addNamespace(
        namespace: 'mypackage',
        classNamespace: 'MyVendor\\MyPackage\\Livewire',
        classPath: __DIR__ . '/Livewire',
        classViewPath: __DIR__ . '/../resources/views/livewire',
    );

    $this->loadViewsFrom(__DIR__ . '/../resources/views', 'my-package');
}
```

コンポーネントの`render()`メソッドでは、Laravelのパッケージ名前空間構文を使用してビューを参照する必要があります。

```php
public function render()
{
    return view('my-package::livewire.counter');
}
```

**使用法:**

```blade
<livewire:mypackage::counter />
```

## ファイル命名

Livewireのコンポーネントファイル名で使用する⚡絵文字のプレフィックスは、パッケージを公開するときにComposerで問題を引き起こす可能性があります。パッケージ開発では、コンポーネントのファイル名に稲妻の絵文字を使用しないでください。`⚡counter.blade.php`の代わりに`counter.blade.php`を使用してください。
