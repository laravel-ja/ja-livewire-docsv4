# CSP（Content Security Policy）ビルド

Livewireは、`'unsafe-eval'`を禁止する厳格なContent Security Policy（CSP）ヘッダを使用する環境でもLivewireアプリケーションを使用できる、CSPセーフビルドを提供しています。

## Content Security Policy（CSP）とは？

Content Security Policy（CSP）は、クロスサイトスクリプティング（XSS）やコードインジェクション攻撃など、さまざまな種類の攻撃を防ぐためのセキュリティ標準です。CSPは、ブラウザがロードおよび実行できるリソースをWeb開発者が制御できるようにすることで機能します。

最も制限の厳しいCSPディレクティブの1つは`'unsafe-eval'`であり、これを省略すると、JavaScriptが`eval()`、`new Function()`、および実行時に文字列をコードとしてコンパイル・実行する類似の構文を通じて動的コードを実行できなくなります。

### CSPがLivewireに影響する理由

デフォルトでは、Livewire（およびその基盤となるAlpine.jsフレームワーク）は、次のようなHTML属性からのJavaScript式をコンパイル・実行するために`new Function()`宣言を使用します。

```html
<button wire:click="$set('count', count + 1)">Increment</button>
<div wire:show="user.role === 'admin'">Admin panel</div>
```

このアプローチは`eval()`を直接使用するよりもはるかに高速かつ安全ですが、それでも、セキュリティを重視する多くのアプリケーションが強制する`'unsafe-eval'` CSPディレクティブに違反します。

## CSPセーフモードを有効にする

LivewireのCSPセーフモードを有効にするには、アプリケーションの設定を変更する必要があります。

### 設定

`config/livewire.php`ファイルで、`csp_safe`オプションを`true`に設定します。

```php
'csp_safe' => true,
```

## Alpine.jsへの影響

**重要**：LivewireでCSPセーフモードを有効にすると、アプリケーション内のすべてのAlpine.js機能も影響を受けます。Alpineは自動的にCSPセーフな評価器を使用するため、アプリ全体のすべてのAlpine式が同じパース制限の対象になります。

ここがほとんどの開発者が制約を実感するポイントです。Alpine式は一般的なLivewire式よりも複雑になる傾向があるためです。

## サポートされる内容

CSPビルドは、Livewireで使用する一般的なJavaScript式のほとんどをサポートしています。

### 基本的なLivewire式
```html
<!-- これらは動作する-->
<button wire:click="increment">+</button>
<button wire:click="decrement">-</button>
<button wire:click="reset">Reset</button>
<button wire:click="save">Save</button>
<input wire:model="name">
<input wire:model.live="search">
```

### パラメータ付きのメソッド呼び出し
```html
<!-- これらは動作する-->
<button wire:click="updateUser('John', 25)">Update User</button>
<button wire:click="setCount(42)">Set Count</button>
<button wire:click="saveData({ name: 'John', age: 30 })">Save Object</button>
```

### プロパティのアクセスと更新
```html
<!-- これらは動作する-->
<input wire:model="user.name">
<input wire:model="settings.theme">
<button wire:click="$set('user.active', true)">Activate</button>
<div wire:show="user.role === 'admin'">Admin Panel</div>
```

### Alpineの基本式
```html
<!-- これらは動作する-->
<div x-data="{ count: 0, name: 'Livewire' }" wire:ignore>
    <button x-on:click="count++">Increment</button>
    <span x-text="count"></span>
    <span x-text="'Hello ' + name"></span>
    <div x-show="count > 5">Count is high!</div>
</div>
```

## サポートされない内容

一部の高度なJavaScript機能は、CSPセーフモードでは動作しません。

### 複雑なJavaScript式
```html
<!-- L These don't work -->
<button wire:click="items.filter(i => i.active).length">Count Active</button>
<div wire:show="users.some(u => u.role === 'admin')">Has Admin</div>
<button wire:click="(() => console.log('Hi'))()">Complex Function</button>
```

### テンプレートリテラルと高度な構文
```html
<!-- L これらは動作しない-->
<div x-text="`Hello ${name}`">Bad</div>
<div x-data="{ ...defaults }">Bad</div>
<button x-on:click="() => doSomething()">Bad</button>
```

### 動的なプロパティアクセス
```html
<!-- L これらは動作しない-->
<div wire:show="user[dynamicProperty]">Bad</div>
<button wire:click="this[methodName]()">Bad</button>
```

## 制限の回避策

複雑なAlpine式には、`Alpine.data()`を使用するか、ロジックをメソッドに移してください。

```html
<!-- Instead of complex inline expressions -->
<div x-data="users">
    <div x-show="hasActiveAdmins">Admin panel available</div>
    <span x-text="activeUserCount">0</span>
</div>

<script nonce="[nonce]">
    Alpine.data('users', () => ({
        users: ...,

        get hasActiveAdmins() {
            return this.users.filter(u => u.active && u.role === 'admin').length > 0;
        },

        get activeUserCount() {
            return this.users.filter(u => u.active).length;
        }
    }));
</script>
```

## CSPヘッダの例

LivewireのCSPセーフビルドで動作するCSPヘッダの例を次に示します。

```
Content-Security-Policy: default-src 'self';
                        script-src 'nonce-[random]' 'strict-dynamic';
                        style-src 'self' 'unsafe-inline';
```

要点。
- `script-src`ディレクティブから`'unsafe-eval'`を削除する
- `'nonce-[random]'`を使用したnonceベースのスクリプトロードを使用する
- 動的にロードしたスクリプトとの互換性を高めるために`'strict-dynamic'`の追加を検討する

## パフォーマンスの考慮事項

CSPセーフビルドは、次のような異なる式評価器を使用します。

- **パース**：式の初回パースがわずかに遅くなる（通常は無視できる程度）
- **ランタイム**：単純な式では同程度のランタイムパフォーマンス
- **バンドルサイズ**：カスタムパーサによりJavaScriptバンドルがわずかに大きくなる

ほとんどのアプリケーションでは、これらの違いは認識できませんが、具体的なユースケースでテストする価値があります。

## CSP実装のテスト

CSPの設定が機能していることを確認するには。

1. Webサーバまたはアプリケーションで**CSPヘッダを有効にする**
2. **ブラウザの開発者ツールでテストする** - CSP違反はコンソールに表示されます
3. **式が動作することを確認する** - LivewireとAlpineのすべての式が正常に機能するはずです
4. **コンソールエラーを確認する** - `unsafe-eval`違反が表示されないはずです

## CSPセーフモードを使用するタイミング

次のような場合はCSPセーフモードの使用を検討してください。

- アプリケーションに厳格なCSPへの準拠が必要
- セキュリティを重視する環境向けのアプリケーションを構築している
- 組織のセキュリティポリシーが`'unsafe-eval'`を禁止している
- 必須のCSP制限があるプラットフォームにデプロイしている