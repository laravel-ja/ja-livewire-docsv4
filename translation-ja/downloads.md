
Livewireでのファイルダウンロードは、Laravel本体での場合とほぼ同じように機能します。通常、Livewireコンポーネント内で任意のLaravelのダウンロードユーティリティを使用でき、期待どおりに動作するはずです。

ただし、内部的には、Livewireはファイルダウンロードを標準的なLaravelアプリケーションとは異なる方法で処理します。Livewireを使用する場合、ファイルの内容をBase64エンコードしてフロントエンドに送信し、クライアント側で直接ダウンロードできるようにバイナリにデコードします。

## 基本的な使い方

Livewireでファイルダウンロードをトリガーするのは、標準的なLaravelのダウンロードレスポンスを返すのと同じくらい簡単です。

以下は、請求書PDFをダウンロードする「Download」ボタンを含む`show-invoice`コンポーネントの例です。

```php
<?php // resources/views/components/⚡show-invoice.blade.php

use Livewire\Component;
use App\Models\Invoice;

new class extends Component {
    public Invoice $invoice;

    public function mount(Invoice $invoice)
    {
        $this->invoice = $invoice;
    }

    public function download()
    {
        return response()->download( // [tl! highlight:2]
            $this->invoice->file_path, 'invoice.pdf'
        );
    }
};
```

```blade
<div>
    <h1>{{ $invoice->title }}</h1>

    <span>{{ $invoice->date }}</span>
    <span>{{ $invoice->amount }}</span>

    <button type="button" wire:click="download">Download</button> <!-- [tl! highlight] -->
</div>
```

Laravelコントローラと同様に、`Storage`ファサードを使用してダウンロードを開始することもできます。

```php
public function download()
{
    return Storage::disk('invoices')->download('invoice.csv');
}
```

## ストリーミングダウンロード

Livewireはストリーミングダウンロードもできます。ただし、実際にはこれらをストリーミングしません。Livewireは、ファイルの内容を収集してブラウザに配信するまでダウンロードをトリガーしません。

```php
public function download()
{
    return response()->streamDownload(function () {
        echo '...'; // ダウンロードコンテンツを直接エコー...
    }, 'invoice.pdf');
}
```

## ファイルダウンロードのテスト

Livewireは、指定した名前でファイルをダウンロードしたことを簡単にテストするための`->assertFileDownloaded()`メソッドも提供します。

```php
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use App\Models\Invoice;
use Livewire\Livewire;

uses(RefreshDatabase::class);

it('can download an invoice', function () {
    Storage::fake('invoices');
    Storage::disk('invoices')->put('invoice.pdf', 'Invoice contents');

    $invoice = Invoice::factory()->create([
        'file_path' => Storage::disk('invoices')->path('invoice.pdf'),
    ]);

    Livewire::test('show-invoice', ['invoice' => $invoice])
        ->call('download')
        ->assertFileDownloaded('invoice.pdf');
});
```

また、`->assertNoFileDownloaded()`メソッドを使用して、コンポーネントをレンダしてもダウンロードをトリガーしないことを確認できます。

```php
use Illuminate\Foundation\Testing\RefreshDatabase;
use App\Models\Invoice;
use Livewire\Livewire;

uses(RefreshDatabase::class);

it('does not download an invoice until requested', function () {
    $invoice = Invoice::factory()->create();

    Livewire::test('show-invoice', ['invoice' => $invoice])
        ->assertNoFileDownloaded();
});
```
