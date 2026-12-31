LivewireはLaravelのパッケージなので、Livewireをインストールして使用する前に、Laravelアプリケーションが起動して実行されている必要があります。新しいLaravelアプリケーションのセットアップについてサポートが必要な場合は、[公式Laravelドキュメント](https://laravel.com/docs/installation)を参照してください。

## 前提条件

Livewireをインストールする前に、以下が揃っていることを確認してください。

- Laravelバージョン10以降
- PHPバージョン8.1以降

## Livewireのインストール

Livewireをインストールするには、ターミナルを開き、Laravelアプリケーションのディレクトリに移動して、次のコマンドを実行します。

```shell
composer require livewire/livewire
```

これで完了です！LivewireはLaravelのパッケージ自動検出を使用するため、追加のセットアップは必要ありません。

> [!warning] Alpineの二重読み込みを避ける
> LivewireはAlpineを含み、自動的に初期化します。アプリケーションがすでに`resources/js/app.js`やCDN経由でAlpineを読み込んでいる場合は、初期化エラーを避けるため、Livewireを使用するページからその別のコピーを削除してください。必要な変更については[Alpineの重複インストールの削除](/docs/4.x/troubleshooting#multiple-instances-of-alpine)を参照してください。
>
> カスタムAlpineプラグインをJavaScriptバンドルに残すには、[手作業でのバンドル](#manually-bundling-livewire-and-alpine)に従ってLivewireのAlpineインスタンスを使用してください。

**最初のコンポーネントを作る準備はできましたか？** [クイックスタートガイド](/docs/4.x/quickstart)に進み、数分で最初のLivewireコンポーネントを作成しましょう。

## レイアウトファイルの作成

Livewireコンポーネントをフルページとして使用する場合は、レイアウトファイルが必要です。Livewireコマンドを使って生成できます。

```shell
php artisan livewire:layout
```

これにより、`resources/views/layouts/app.blade.php`に以下の内容のレイアウトファイルを作成します。

```blade
<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">

        <title>{{ $title ?? config('app.name') }}</title>

        @vite(['resources/css/app.css', 'resources/js/app.js'])

        @livewireStyles
    </head>
    <body>
        {{ $slot }}

        @livewireScripts
    </body>
</html>
```

`@livewireStyles`と`@livewireScripts`ディレクティブは、Livewireが動作するために必要なJavaScriptとCSSアセットを含めます。LivewireはAlpine.jsをJavaScriptにバンドルしているため、両方を一緒に読み込みます。

> [!info] アセットの挿入は自動です
> これらのディレクティブがなくても、LivewireはLivewireコンポーネントを含むページにアセットを自動的に挿入します。ただし、ディレクティブを含めると、アセットの配置場所を明示的に制御できるため、パフォーマンスの最適化や他のパッケージとの互換性に役立つ場合があります。

## 設定ファイルの公開

Livewireは「ゼロ設定」で動き、規約に従うことで追加設定なしに使用できます。ただし、必要に応じて、Livewireの設定ファイルを公開してカスタマイズできます。

```shell
php artisan livewire:config
```

これにより、Laravelアプリケーションの`config`ディレクトリに新しい`livewire.php`ファイルを生成し、そこからさまざまなLivewire設定をカスタマイズできます。

---

# 高度な設定

以下のセクションでは、ほとんどのアプリケーションでは必要のない高度なシナリオを扱います。特定の要件がある場合にのみ設定してください。

## LivewireとAlpineの手作業バンドル

**必要な場合：** Alpine.jsプラグインを使用したい、またはAlpineとLivewireの初期化タイミングをきめ細かく制御したい場合です。

デフォルトでは、LivewireはJavaScriptにバンドルしたAlpine.jsを自動的に読み込みます。ただし、Alpineプラグインを登録したい場合や初期化順序をカスタマイズしたい場合は、JavaScriptビルドツールを使ってLivewireとAlpineを手作業でバンドルできます。

まず、レイアウトファイルに`@livewireScriptConfig`ディレクティブを追加します。

```blade
<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">

        <title>{{ $title ?? config('app.name') }}</title>

        @vite(['resources/css/app.css', 'resources/js/app.js'])

        @livewireStyles
    </head>
    <body>
        {{ $slot }}

        @livewireScriptConfig
    </body>
</html>
```

`@livewireScriptConfig`ディレクティブは、Livewireが必要とする設定とランタイムのグローバルを挿入しますが、LivewireとAlpineの実際のJavaScriptは含みません（それらは自分でバンドルするためです）。手作業でバンドルする場合は、`@livewireScripts`を`@livewireScriptConfig`に置き換えてください。

次に、`resources/js/app.js`ファイルでLivewireとAlpineをインポートして起動します。

```js
import { Livewire, Alpine } from '../../vendor/livewire/livewire/dist/livewire.esm';
import Clipboard from '@ryangjchandler/alpine-clipboard'

Alpine.plugin(Clipboard)

Livewire.start()
```

> [!tip] Livewireの更新後にアセットを再構築する
> 手作業でバンドルする場合は、ComposerでLivewireを更新するたびにJavaScriptアセットを再構築する（`npm run build`）ことを忘れないでください。

## Livewireのアップデートエンドポイントのカスタマイズ

**必要な場合：** アプリケーションがローカライズ（`/en/`、`/fr/`など）やマルチテナント（`/tenant-1/`、`/tenant-2/`など）のためにルートプレフィックスを使用している場合、ルーティング構造に合わせてLivewireのアップデートエンドポイントをカスタマイズする必要があるかもしれません。

デフォルトでは、Livewireはコンポーネントのアップデートを`/livewire-{hash}/update`のようなハッシュベースのエンドポイントに送信します。ここで`{hash}`はアプリケーションの`APP_KEY`から派生します。カスタマイズするには、サービスプロバイダ（通常は`App\Providers\AppServiceProvider`）に独自のルートを登録します。

```php
use Livewire\Livewire;

class AppServiceProvider extends ServiceProvider
{
    public function boot()
    {
        Livewire::setUpdateRoute(function ($handle, $path) {
            return Route::post('/custom' . $path, $handle);
        });
    }
}
```

`$path`パラメータは、ハッシュベースのパス（例：`/livewire-{hash}/update`）を含んでおり、インストールごとに一意なエンドポイントを維持します。

アップデートルートにミドルウェアを追加することもできます。

```php
Livewire::setUpdateRoute(function ($handle, $path) {
    return Route::post('/custom' . $path, $handle)
        ->middleware(['web', 'auth']);
});
```

## JavaScriptアセットURLのカスタマイズ

**必要な場合：** アプリケーションがローカライズやマルチテナントのためにルートプレフィックスを使用している場合、ルーティング構造に合わせてLivewireがJavaScriptをどこから配信するかをカスタマイズする必要があるかもしれません。

デフォルトでは、Livewireは`/livewire-{hash}/livewire.js`のようなハッシュベースのエンドポイントからJavaScriptを配信します。ここで`{hash}`はアプリケーションの`APP_KEY`から派生します。インストールごとに一意なこのパスにより、自動スキャナがLivewireアプリケーションを標的にすることが難しくなります。

カスタマイズするには、サービスプロバイダに独自のルートを登録します。

```php
use Livewire\Livewire;

class AppServiceProvider extends ServiceProvider
{
    public function boot()
    {
        Livewire::setScriptRoute(function ($handle, $path) {
            return Route::get('/custom' . $path, $handle);
        });
    }
}
```

`$path`パラメータは、ハッシュベースのパス（例：`/livewire-{hash}/livewire.js`）を含んでおり、インストールごとに一意なエンドポイントを維持します。

## Livewireのアセットをパブリックディレクトリへ公開する

**必要な場合：** LivewireのJavaScriptを、Laravelのルーティングではなく、Webサーバを通じて直接配信したい場合（例：CDN配信や特定のキャッシュ戦略のため）です。

LivewireのJavaScriptアセットを`public`ディレクトリに公開できます。

```bash
php artisan livewire:publish --assets
```

Livewireを更新したときにアセットを最新の状態に保つようにするには、`composer.json`に次を追加します。

```json
{
    "scripts": {
        "post-update-cmd": [
            "@php artisan vendor:publish --tag=livewire:assets --ansi --force"
        ]
    }
}
```

> [!warning] ほとんどのアプリケーションでは不要です
> アセットの公開が必要になることはほとんどありません。Laravelがアセットを動的に配信できない特定のアーキテクチャ要件がある場合にのみ行ってください。

## アセットの自動挿入を無効にする

**必要な場合：** Livewireのアセットを読み込むタイミングと方法を完全に制御したい場合は、自動挿入を無効にできます。

`config/livewire.php`ファイルの`inject_assets`設定オプションを更新します。

```php
'inject_assets' => false,
```

無効にした場合、Livewireを動作させるにはレイアウトに`@livewireStyles`と`@livewireScripts`を手作業で含める必要があります。

あるいは、特定のページでアセットの挿入を強制できます。

```php
\Livewire\Livewire::forceAssetInjection();
```

アセットを挿入したいルートまたはコントローラで、これを呼び出します。

---

# トラブルシューティング

## LivewireのJavaScriptが読み込めない（404エラー）

**症状：** LivewireのJavaScriptファイルが404エラーを返す、またはLivewireの機能が動作しない。

Livewireは`/livewire-{hash}/livewire.js`のようなハッシュベースのエンドポイントからJavaScriptを配信します。ここで`{hash}`はアプリケーションの`APP_KEY`から派生します。この一意なパスはインストールごとに異なります。

**よくある原因：**

**Nginxの設定がルートをブロックしている：**
カスタム設定のNginxを使用している場合、Laravelの動的なLivewireルートをブロックしている可能性があります。次のいずれかを実行してください。
- `/livewire-*/`に一致するリクエストをLaravelへ渡すようNginxを設定する。

    ```nginx
    location ~ ^/livewire-[a-f0-9]+/ {
        try_files $uri $uri/ /index.php?$query_string;
    }
    ```

- [Livewireを手作業でバンドル](#manually-bundling-livewire-and-alpine)して、Laravelを通じた配信を避ける
- [Livewireのアセットを公開](#publishing-livewires-assets-to-public-directory)して、Webサーバから直接配信する

**ルートキャッシュ：**
`php artisan route:cache`を実行している場合、LaravelがLivewireのルートを認識できない可能性があります。キャッシュをクリアしてください。

```shell
php artisan route:clear
```

**@livewireScriptsが欠落している：**
アセットの自動挿入を無効にしている場合は、レイアウトファイルの`</body>`の前に`@livewireScripts`があることを確認してください。

## LivewireコンポーネントのないページでAlpine.jsが利用できない

**症状：** Livewireコンポーネントが1つもないページでAlpine.jsを使用したい。

**解決策：** LivewireはAlpineをバンドルしているため、Livewireコンポーネントのないページでも`@livewireScripts`を含める必要があります。

```blade
<!DOCTYPE html>
<html>
    <head>
        @livewireStyles
    </head>
    <body>
        <!-- Livewireコンポーネントはないが、Alpineを使いたい-->
        <div x-data="{ open: false }">
            <button @click="open = !open">Toggle</button>
        </div>

        @livewireScripts
    </body>
</html>
```

あるいは、[LivewireとAlpineを手作業でバンドル](#manually-bundling-livewire-and-alpine)し、JavaScriptでAlpineをインポートしてください。

## コンポーネントが更新されない、またはブラウザコンソールにエラーが出る

**以下を確認してください：**
- レイアウトの`<head>`に`@livewireStyles`があることを確認する
- レイアウトの`</body>`の前に`@livewireScripts`があることを確認する
- ブラウザの開発者コンソールでJavaScriptエラーを確認する
- サポートされているPHPバージョン（8.1+）とLaravelバージョン（10+）で実行していることを確認する
- アプリケーションのキャッシュをクリアする：`php artisan cache:clear`

問題が解決しない場合は、[トラブルシューティングのドキュメント](/docs/4.x/troubleshooting)でより詳細なデバッグ手順を確認してください。
