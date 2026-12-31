Livewireは、コンポーネント内でのファイルアップロードのための強力なサポートを提供します。

まず、コンポーネントに `WithFileUploads` トレイトを追加します。このトレイトを追加すると、他の入力タイプと同じようにファイル入力に `wire:model` を使用でき、あとの処理はLivewireが行ってくれます。

以下は、写真をアップロードする簡単なコンポーネントの例です。

```php
<?php // resources/views/components/⚡upload-photo.blade.php

use Livewire\Attributes\Validate;
use Livewire\WithFileUploads;
use Livewire\Component;

new class extends Component {
    use WithFileUploads;

    #[Validate('image|max:1024')] // 1MB Max
    public $photo;

    public function save()
    {
        $this->validate();

        $this->photo->store(path: 'photos');
    }
};
```

```blade
<form wire:submit="save">
    <input type="file" wire:model="photo">

    @error('photo') <span class="error">{{ $message }}</span> @enderror

    <button type="submit">写真を保存</button>
</form>
```

> [!warning] "upload" メソッドは予約済みです
> 上記の例では、"upload" メソッドの代わりに "save" メソッドを使用していることに注意してください。これはよくある「落とし穴」です。"upload" という用語はLivewireが予約しています。コンポーネント内でメソッドまたはプロパティ名として使用することはできません。

開発者の視点から見ると、ファイル入力の処理は他の入力タイプの処理と変わりません。`<input>` タグに `wire:model` を追加するだけで、残りの処理はすべてLivewireが自動的に行います。

ただし、Livewireでファイルアップロードを機能させるためには、内部でより多くの処理が行われています。ユーザーがアップロードするファイルを選択したときに何が起こるかの概要を以下に示します。

1. 新しいファイルを選択すると、LivewireのJavaScriptは、一時的な「署名付き」アップロードURLを取得するために、サーバ上のコンポーネントに最初のリクエストを送信します。
2. URLを受信すると、JavaScriptは署名付きURLへの実際の「アップロード」を実行し、Livewireが指定した一時ディレクトリにアップロードを保存し、新しい一時ファイルのユニークなハッシュIDを返します。
3. ファイルをアップロードしてユニークなハッシュIDを生成すると、LivewireのJavaScriptはサーバ上のコンポーネントに最終リクエストを送信し、目的のパブリックプロパティを新しい一時ファイルに「設定」するように指示します。
4. これで、パブリックプロパティ（この場合は `$photo`）への一時的なアップロードファイルの設定が完了し、いつでも保存またはバリデーションできるようになります。

## アップロードしたファイルの保存

前の例が示しているのは、最も基本的な保存シナリオ、すなわち一時的にアップロードしたファイルをアプリケーションのデフォルトのファイルシステムディスクの「photos」ディレクトリへ移動するというものです。

ただし、保存したファイルの名前をカスタマイズしたり、ファイルを保持する特定のストレージ「ディスク」（S3など）を指定したりすることもできます。

> [!tip] 元のファイル名
> 一時的なアップロードの元のファイル名には、`->getClientOriginalName()` メソッドを呼び出すことでアクセスできます。

Livewireは、Laravelがアップロード済みのファイルの保存に使用するものと同じAPIに準拠しているので、[Laravelのファイルアップロードに関するドキュメント](https://laravel.com/docs/filesystem#file-uploads)を参照するとよいでしょう。以下に、いくつかの一般的なストレージシナリオと例を示します。

```php
public function save()
{
    // デフォルトのファイルシステムディスクの「photos」ディレクトリにファイルを保存します
    $this->photo->store(path: 'photos');

    // 設定された「s3」ディスクの「photos」ディレクトリにファイルを保存します
    $this->photo->store(path: 'photos', options: 's3');

    // ファイルを「avatar.png」というファイル名で「photos」ディレクトリに保存します
    $this->photo->storeAs(path: 'photos', name: 'avatar');

    // 設定された「s3」ディスクに「avatar.png」というファイル名で「photos」ディレクトリにファイルを保存します
    $this->photo->storeAs(path: 'photos', name: 'avatar', options: 's3');

    // 設定された「s3」ディスクで「public」な可視性を持つ「photos」ディレクトリにファイルを保存します
    $this->photo->storePublicly(path: 'photos', options: 's3');

    // 「avatar.png」という名前で、「public」な可視性を持つ、設定された「s3」ディスクの「photos」ディレクトリにファイルを保存します
    $this->photo->storePubliclyAs(path: 'photos', name: 'avatar', options: 's3');
}
```

## 複数のファイルの処理

Livewireは、`<input>` タグの `multiple` 属性を検出することで、複数のファイルアップロードを自動的に処理します。

たとえば、以下は `$photos` という名前の配列プロパティを持つコンポーネントです。フォームのファイル入力に `multiple` を追加すると、Livewireは自動的に新しいファイルをこの配列に追加します。

```php
<?php // resources/views/components/⚡upload-photos.blade.php

use Livewire\Attributes\Validate;
use Livewire\WithFileUploads;
use Livewire\Component;

new class extends Component {
    use WithFileUploads;

    #[Validate(['photos.*' => 'image|max:1024'])]
    public $photos = [];

    public function save()
    {
        $this->validate();

        foreach ($this->photos as $photo) {
            $photo->store(path: 'photos');
        }
    }
};
```

```blade
<form wire:submit="save">
    <input type="file" wire:model="photos" multiple>

    @error('photos.*') <span class="error">{{ $message }}</span> @enderror

    <button type="submit">写真を保存</button>
</form>
```

## ファイルのバリデーション

すでに説明したように、Livewireでのファイルアップロードのバリデーションは、標準のLaravelコントローラからのファイルアップロードの処理と同じです。

> [!warning] S3が適切に設定されていることを確認してください
> ファイルに関連するバリデーションルールの多くは、ファイルへのアクセスが必要です。[S3に直接アップロードする](#uploading-directly-to-amazon-s3)場合、S3上のファイルオブジェクトが公開されていなければ、これらのバリデーションルールは失敗します。

ファイルバリデーションの詳細については、[Laravelのファイルバリデーションに関するドキュメント](https://laravel.com/docs/validation#available-validation-rules)を参照してください。

## 一時プレビューURL

ユーザーがファイルを選択した後、通常はフォームを送信してファイルを保存する前に、そのファイルのプレビューを表示する必要があります。

Livewireは、アップロード済みのファイルの `->temporaryUrl()` メソッドを使用することで、これを簡単に実現します。

> [!info] 一時URLは画像に制限されています
> セキュリティ上の理由から、Livewireは、一時プレビューURLを画像MIMEタイプを持つファイルでのみサポートしています。

画像プレビューを使用したファイルアップロードの例を見てみましょう。

```php
<?php // resources/views/components/⚡upload-photo.blade.php

use Livewire\Attributes\Validate;
use Livewire\WithFileUploads;
use Livewire\Component;

new class extends Component {
    use WithFileUploads;

    #[Validate('image|max:1024')]
    public $photo;

    // …
};
```

```blade
<form wire:submit="save">
    @if ($photo) <!-- [tl! highlight:2] -->
        <img src="{{ $photo->temporaryUrl() }}">
    @endif

    <input type="file" wire:model="photo">

    @error('photo') <span class="error">{{ $message }}</span> @enderror

    <button type="submit">写真を保存</button>
</form>
```

すでに説明したように、Livewireは一時ファイルを非公開ディレクトリに保存します。したがって、通常、一時的なパブリックURLをユーザーに公開して画像のプレビューを表示する簡単な方法はありません。

ただし、Livewireは、アップロード済みの画像であるかのように装う一時的な署名付きURLを提供することで、この問題を解決します。これにより、ページはユーザーに画像のプレビューを表示できます。

このURLは、一時ディレクトリより上のディレクトリのファイルを表示しないように保護されています。また、署名されているため、ユーザーはこのURLを悪用してシステム上の他のファイルをプレビューすることはできません。

> [!tip] S3一時署名付きURL
> 一時ファイルストレージにS3を使用するようにLivewireを設定している場合、`->temporaryUrl()` を呼び出すと、Laravelアプリケーションサーバから画像プレビューがロードされないように、S3への一時的な署名付きURLを直接生成します。

## ファイルアップロードのテスト

Laravelの既存のファイルアップロードテストヘルパを使用して、ファイルアップロードをテストできます。

以下は、`upload-photo` 単一ファイルコンポーネントを Livewire でテストする例です。

```php
<?php

use Illuminate\Support\Facades\Storage;
use Illuminate\Http\UploadedFile;
use Livewire\Livewire;

it('can upload a photo', function () {
    Storage::fake('avatars');

    $file = UploadedFile::fake()->image('avatar.png');

    Livewire::test('upload-photo')
        ->set('photo', $file)
        ->call('save');

    Storage::disk('avatars')->assertExists('uploaded-avatar.png');
});
```

以下は、前述のテストに合格するために必要な `upload-photo` コンポーネントの例です。

```php
<?php // resources/views/components/⚡upload-photo.blade.php

use Livewire\WithFileUploads;
use Livewire\Component;

new class extends Component {
    use WithFileUploads;

    public $photo;

    public function save()
    {
        $this->photo->storeAs(path: '/', name: 'uploaded-avatar.png', options: 'avatars');
    }
};
?>

<form wire:submit="save">
    <input type="file" wire:model="photo">

    <button type="submit">写真を保存</button>
</form>
```

ファイルアップロードのテストの詳細については、[Laravelのファイルアップロードテストに関するドキュメント](https://laravel.com/docs/http-tests#testing-file-uploads)を参照してください。

## Amazon S3への直接アップロード

すでに説明したように、Livewireはすべてのファイルアップロードを、開発者がファイルを永続的に保存するまで一時ディレクトリに保存します。

デフォルトでは、Livewireはデフォルトのファイルシステムディスク構成（通常は `local`）を使用し、`livewire-tmp/` ディレクトリ内にファイルを保存します。

したがって、アップロードしたファイルを後でS3バケットに保存することを選択した場合でも、ファイルアップロードは常にアプリケーションサーバを利用しています。

アプリケーションサーバをバイパスして、Livewire の一時アップロードを代わりに S3 バケットに保存したい場合は、`.env` ファイルの `LIVEWIRE_TEMPORARY_FILE_UPLOAD_DISK` 環境変数を `s3`（または `s3` ドライバを使用する別のカスタムディスク）に設定します。

```env
LIVEWIRE_TEMPORARY_FILE_UPLOAD_DISK=s3
```

これで、ユーザーがファイルをアップロードしても、ファイルを実際にはサーバに保存せず、S3バケット内の `livewire-tmp/` サブディレクトリに直接アップロードします。

> [!tip]
> あるいは、`php artisan livewire:config` で Livewire の設定ファイルを公開し、`temporary_file_upload` 設定を完全に制御することもできます。

### 自動ファイルクリーンアップの構成

Livewireの一時アップロードディレクトリはすぐにファイルでいっぱいになるため、24時間以上前のファイルをクリーンアップするようにS3を構成することが重要です。

この動作を構成するには、ファイルアップロードにS3バケットを利用している環境で、次のArtisanコマンドを実行します。

```shell
php artisan livewire:configure-s3-upload-cleanup
```

これで、S3が24時間以上前の一時ファイルをすべて自動的にクリーンアップします。

> [!info]
> ファイルストレージにS3を使用していない場合、Livewireはファイルクリーンアップを自動的に処理するため、上記のコマンドを実行する必要はありません。

## ローディングインジケーター

ファイルアップロードの `wire:model` は、他の `wire:model` 入力タイプとは異なり動作しますが、ローディングインジケーターを表示するためのインターフェイスは同じです。

`wire:loading` を使用して、ファイルアップロードにスコープされたローディングインジケーターを表示できます。

```blade
<input type="file" wire:model="photo">

<div wire:loading wire:target="photo">アップロード中...</div>
```

または、Livewire の自動 `data-loading` 属性を使用する方が簡単です。

```blade
<div>
    <input type="file" wire:model="photo">

    <div class="not-data-loading:hidden">Uploading...</div>
</div>
```

これで、ファイルのアップロード中に「アップロード中...」というメッセージを表示し、アップロードが完了すると非表示になります。

[ローディング状態の詳細はこちら →](/docs/4.x/loading-states)

## 進行状況インジケーター

すべてのLivewireファイルアップロード操作は、対応する`<input>`要素でJavaScriptイベントを発行し、カスタムJavaScriptがイベントを捕捉できるようにします。

イベント | 説明
--- | ---
`livewire-upload-start` | アップロードが開始したときに発行されます
`livewire-upload-finish` | アップロードが正常に終了した場合に発行されます
`livewire-upload-cancel` | アップロードを途中でキャンセルした場合に発行されます
`livewire-upload-error` | アップロードが失敗した場合に発行されます
`livewire-upload-progress` | アップロードの進行状況のパーセンテージを含むイベント（アップロードの進行に伴って発行されます）

以下は、アップロードの進行状況バーを表示するために、LivewireファイルアップロードをAlpineコンポーネントでラップする例です。

```blade
<form wire:submit="save">
    <div
        x-data="{ uploading: false, progress: 0 }"
        x-on:livewire-upload-start="uploading = true"
        x-on:livewire-upload-finish="uploading = false"
        x-on:livewire-upload-cancel="uploading = false"
        x-on:livewire-upload-error="uploading = false"
        x-on:livewire-upload-progress="progress = $event.detail.progress"
    >
        <!-- File Input -->
        <input type="file" wire:model="photo">

        <!-- Progress Bar -->
        <div x-show="uploading">
            <progress max="100" x-bind:value="progress"></progress>
        </div>
    </div>

    <!-- … -->
</form>
```

## アップロードのキャンセル

アップロードに時間がかかる場合、ユーザーはそれをキャンセルしたい場合があります。 Livewireの`$cancelUpload()`関数をJavaScriptで使用して、この機能を提供できます。

以下は、`wire:click`を使用してクリックイベントを処理するLivewireコンポーネントで、[キャンセルアップロード]ボタンを作成する例です。

```blade
<form wire:submit="save">
    <!-- File Input -->
    <input type="file" wire:model="photo">

    <!-- Cancel upload button -->
    <button type="button" wire:click="$cancelUpload('photo')">Cancel Upload</button>

    <!-- … -->
</form>
```

「キャンセルアップロード」を押すと、ファイルアップロードリクエストを中止し、ファイル入力をクリアします。 ユーザーは別のファイルで別のアップロードを試みることができるようになりました。

または、次のようにAlpineから`cancelUpload(...)`を呼び出すこともできます。

```blade
<button type="button" x-on:click="$wire.cancelUpload('photo')">Cancel Upload</button>
```

## JavaScriptアップロードAPI

サードパーティのファイルアップロードライブラリとの統合には、単純な`<input type="file" wire:model="...">`要素よりも多くの制御が必要になることがよくあります。

これらのシナリオのために、Livewireは専用のJavaScript関数を公開します。

これらの関数はJavaScriptコンポーネントオブジェクトに存在し、Livewireコンポーネントのテンプレート内からLivewireの便利な`$wire`オブジェクトを使用してアクセスできます。

```blade
<script>
    let file = $wire.el.querySelector('input[type="file"]').files[0]

    // Upload a file...
    $wire.upload('photo', file, (uploadedFilename) => {
        // 成功コールバック
    }, () => {
        // Error callback...
    }, (event) => {
        // Progress callback...
        // event.detail.progress contains a number between 1 and 100 as the upload progresses
    }, () => {
        // Cancelled callback...
    })

    // 複数ファイルをアップロード
    $wire.uploadMultiple('photos', [file], successCallback, errorCallback, progressCallback, cancelledCallback)

    // Remove single file from multiple uploaded files...
    $wire.removeUpload('photos', uploadedFilename, successCallback)

    // Cancel an upload...
    $wire.cancelUpload('photos')
</script>
```

### アップロード前に画像を加工する

`wire:model` 付きのファイル入力は、ファイルを選択するとすぐにアップロードを開始します。アップロード前に画像を切り抜いたりサイズ変更したりするには、ソース入力に `wire:model` を付けず、画像エディタに選択したファイルをローカルで読み込ませます。

```blade
<input type="file" accept="image/*">
```

`$wire.upload()` を画像エディタの確認ハンドラから、加工済みの画像を渡して呼び出します。たとえば、`cropper` という名前で初期化した [Cropper.js 2](https://fengyuanchen.github.io/cropperjs/v2/api/) インスタンスの場合、確認ハンドラは正方形のアバターをエクスポートしてアップロードできます。

```js
let canvas = await cropper.getCropperSelection().$toCanvas({
    width: 256,
    height: 256,
})

canvas.toBlob((blob) => {
    if (! blob) {
        alert('The cropped image could not be exported. Please try again.')
        return
    }

    let file = new File([blob], 'avatar.png', { type: 'image/png' })

    $wire.upload('photo', file, () => {
        $wire.save()
    }, () => {
        alert('The upload failed. Please try again.')
    })
}, 'image/png')
```

このハンドラは、`cropper` とコンポーネントの `$wire` オブジェクトが利用可能な、既存の cropper 統合内で動作します。コンポーネントには引き続き `WithFileUploads`、`$photo` プロパティ、および画像を検証して保存する `save()` アクションが必要です。[上記](#storing-uploaded-files)を参照してください。

エディタが生成したマークアップを [`wire:ignore`](/docs/4.x/wire-ignore) でラップして、Livewire が更新中にそのままにするようにします。重複アップロードを防ぐため、エクスポートおよびアップロード中は確認ボタンを無効にします。

元の画像はブラウザに残ります。`new File()` はエクスポートした blob にファイル名と MIME タイプを与え、そのファイルだけをアップロードします。アップロードの成功コールバックから `save()` を呼び出すことで、検証と保存の前に `$photo` が設定されていることを保証します。`$wire.upload()` は await する promise を返しません。

## 設定

Livewireは、開発者が検証または保存できるようになる前に、すべてのファイルアップロードを一時的に保存するため、すべてのファイルアップロードに対していくつかのデフォルトの処理動作を想定しています。

### グローバルバリデーション

デフォルトでは、Livewireはすべての一時ファイルアップロードを次のルールで検証します：`file|max:12288`（12MB未満のファイルである必要があります）。

これらのルールをカスタマイズする場合は、アプリケーションの`config/livewire.php`ファイル内でそれを行うことができます。

```php
'temporary_file_upload' => [
    // …
    'rules' => 'file|mimes:png,jpg,pdf|max:102400', // (最大100MB、PNG、JPEG、およびPDFのみを受け入れます)
],
```

### グローバルミドルウェア

Livewireは、一時ファイルアップロードエンドポイントにデフォルトでスロットリングミドルウェアを割り当てています。 このエンドポイントが使用するミドルウェアを具体的に指定するには、次の構成オプションを使用します。

```php
'temporary_file_upload' => [
    // …
    'middleware' => 'throttle:5,1', // ユーザーごとに1分あたり5回のアップロードのみを許可します
],
```

### 一時アップロードディレクトリ

Livewireは、一時ファイルを指定のディスクの`livewire-tmp/`ディレクトリにアップロードします。 このディレクトリをカスタマイズするには、次の構成オプションを使用します。

```php
'temporary_file_upload' => [
    // …
    'directory' => 'tmp',
],
```

## 関連項目

- **[フォーム](/docs/4.x/forms)** — フォームでのファイルアップロードを処理する
- **[バリデーション](/docs/4.x/validation)** — アップロードしたファイルを検証する
- **[ローディング状態](/docs/4.x/loading-states)** — アップロードの進行状況インジケーターを表示する
- **[wire:model](/docs/4.x/wire-model)** — ファイル入力をプロパティにバインドする
