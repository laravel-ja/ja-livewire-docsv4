`#[Json]`属性は、アクションをJSONエンドポイントとしてマークし、データをJavaScriptに直接返します。バリデーションエラーは、構造化されたエラーデータを伴うPromiseの拒否を発生させます。これは、Bladeでレンダリングするのではなく、JavaScriptが利用するアクションに最適です。

## 基本的な使い方

JavaScriptで使用するデータを返す任意のアクションメソッドに`#[Json]`属性を適用します。

```php
<?php // resources/views/components/⚡search.blade.php

use Livewire\Attributes\Json;
use Livewire\Component;
use App\Models\Post;

new class extends Component {
    #[Json] // [tl! highlight]
    public function search($query)
    {
        return Post::where('title', 'like', "%{$query}%")
            ->limit(10)
            ->get();
    }
};
```

```blade
<div x-data="{ query: '', posts: [] }">
    <input
        type="text"
        x-model="query"
        x-on:input.debounce="$wire.search(query).then(data => posts = data)"
    >

    <ul>
        <template x-for="post in posts">
            <li x-text="post.title"></li>
        </template>
    </ul>
</div>
```

`search()`メソッドは投稿をAlpineに直接返し、Alpineでは`posts`配列に格納し、クライアント側でレンダリングします。

## レスポンスの処理

JSONメソッドは成功時に戻り値で解決し、バリデーションに失敗すると拒否します。

**成功時：**
```js
let data = await $wire.search('query')
// data = [ { id: 1, title: '...' }, ...]
```

**バリデーション失敗時：**
```js
try {
    let data = await $wire.save()
} catch (e) {
    // e.status = 422
    // e.errors = { name: ['The name field is required.'] }
}
```

または`.catch()`を使用する場合。
```js
$wire.save()
    .then(data => {
        // 成功時の処理
        console.log(data)
    })
    .catch(e => {
        if (e.status === 422) {
            // バリデーションエラーの処理
            console.log(e.errors)
        }
    })
```

## エラー拒否の構造

Promiseが拒否されると、エラーオブジェクトはこの構造になります。

```js
{
    status: 422,    // HTTPステータスコード（バリデーションエラーの場合は422）
    body: null,     // Raw response body (null for validation errors)
    json: null,     // Parsed JSON (null for validation errors)
    errors: {...}   // Validation errors object
}
```

HTTPエラー（500など）の場合は同じ構造ですが、実際のレスポンスデータが含まれます。

```js
{
    status: 500,
    body: '<html>...</html>',
    json: null,
    errors: null
}
```

## 動作

`#[Json]`属性は自動的に2つの動作を適用します。

1. **レンダリングをスキップ** - JavaScriptがレスポンスを消費するため、アクション完了後にコンポーネントは再レンダリングしません
2. **非同期に実行** - アクションを他のリクエストをブロックせずに並列で実行します

これらの動作は、APIスタイルのエンドポイントで期待する動作と一致します。

## 使用するタイミング

`#[Json]`は次のような場合に使用します。

* **動的な検索/オートコンプリートの構築** - ドロップダウンや候補リストの結果を取得する
* **JavaScriptへのデータ読み込み** - チャート、マップ、その他のJS駆動UIにデータを入力する
* **JS処理でフォームを送信** - 成功/エラー状態をJavaScriptで処理したい場合
* **サードパーティライブラリとの統合** - 独自のレンダリングを管理するライブラリにデータを提供する

> [!warning] バリデーションエラーは分離される
> JSONメソッドは、バリデーションエラーをPromiseの拒否経由でのみ返します。`$wire.$errors`やコンポーネントのエラーバッグには表示されません。これは意図的なもので、JSONメソッドは自己完結しており、コンポーネントのレンダリング状態に影響を与えません。

## 関連項目

- **[アクション](/docs/4.x/actions)** — メソッドの呼び出しと戻り値の受け取りについて
- **[バリデーション](/docs/4.x/validation)** — Livewireコンポーネントのサーバサイドバリデーション
- **[Async属性](/docs/4.x/attribute-async)** — ブロックせずに並列でアクションを実行する
- **[Renderless属性](/docs/4.x/attribute-renderless)** — アクション後の再レンダリングをスキップする
