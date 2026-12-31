こんにちは！Livewireの貢献ガイドへようこそ。このガイドでは、新しい機能の提案、失敗するテストの修正、バグの解決を通して、Livewireに貢献する方法を見ていきます。

## LivewireとAlpineをローカルにセットアップする
貢献するには、LivewireとAlpineのリポジトリがローカルマシンにセットアップされていることを確認するのが最も簡単な方法です。これにより、変更を加えたり、テストスイートを簡単に実行したりできます。

### リポジトリのフォークとクローン
まず、リポジトリをフォークしてクローンします。これを行う最も簡単な方法は、[GitHub CLI](https://cli.github.com/)を使用することですが、GitHubの[リポジトリページ](https://github.com/livewire/livewire)の「Fork」ボタンをクリックして、これらの手順を手作業で実行することもできます。

```shell
# Fork and clone Livewire
gh repo fork livewire/livewire --default-branch-only --clone=true -- livewire

# Switch the working directory to livewire
cd livewire

# composerの依存関係をすべてインストール
composer install

# Duskが正しく設定されていることを確認
vendor/bin/dusk-updater detect --no-interaction
```

Alpineをセットアップするには、[NPM](https://docs.npmjs.com/downloading-and-installing-node-js-and-npm)がインストールされていることを確認してから、次のコマンドを実行します。手作業でフォークしたい場合は、[リポジトリページ](https://github.com/alpinejs/alpine)にアクセスしてください。

```shell
# Fork and clone Alpine
gh repo fork alpinejs/alpine --default-branch-only --clone=true --remote=false -- alpine

# 作業ディレクトリをalpineに切り替える
cd alpine

# Install all npm dependencies
npm install

# すべてのAlpineパッケージをビルド
npm run build

# Link all Alpine packages locally
cd packages/alpinejs && npm link && cd ../../
cd packages/anchor && npm link && cd ../../
cd packages/collapse && npm link && cd ../../
cd packages/csp && npm link && cd ../../
cd packages/docs && npm link && cd ../../
cd packages/focus && npm link && cd ../../
cd packages/history && npm link && cd ../../
cd packages/intersect && npm link && cd ../../
cd packages/mask && npm link && cd ../../
cd packages/morph && npm link && cd ../../
cd packages/navigate && npm link && cd ../../
cd packages/persist && npm link && cd ../../
cd packages/sort && npm link && cd ../../
cd packages/ui && npm link && cd ../../

# 作業ディレクトリをlivewireに戻す
cd ../livewire

# Link all packages
npm link alpinejs @alpinejs/anchor @alpinejs/collapse @alpinejs/csp @alpinejs/docs @alpinejs/focus @alpinejs/history @alpinejs/intersect @alpinejs/mask @alpinejs/morph @alpinejs/navigate @alpinejs/persist @alpinejs/sort @alpinejs/ui

# Build Livewire
npm run build
```

## 失敗するテストの貢献

Livewire自体のテストスイートはPHPUnitとLaravel Duskを使用しています。以下の例は、フレームワークへの貢献においてこれらの慣習に従ったものです。アプリケーション内のコンポーネントをテストする場合は、[Pestを推奨します](/docs/4.x/testing)。

バグに遭遇し、特にLivewireコアの複雑さを考えると、どうすれば解決できるかわからない場合は、どこから始めればよいか迷うかもしれません。そのような場合は、失敗するテストを提出するのが最も簡単なアプローチです。そうすれば、より経験豊富な人がバグの特定と修正を支援できます。それでも、Livewireがどのように動作するかをより深く理解するために、コアを調べてみることをお勧めします。

ステップバイステップで見ていきましょう。

#### 1. テストを追加する場所を決定する
Livewireコアは、特定のLivewire機能に対応するさまざまなフォルダに分かれています。例。

```shell
src/Features/SupportAccessingParent
src/Features/SupportAttributes
src/Features/SupportAutoInjectedAssets
src/Features/SupportBladeAttributes
src/Features/SupportChecksumErrorDebugging
src/Features/SupportComputed
src/Features/SupportConsoleCommands
src/Features/SupportDataBinding
//…
```

発生しているバグに関連する機能を見つけてください。適切なフォルダが見つからない場合、またはどれを選択すればよいかわからない場合は、いずれかを選択し、テストを正しい機能セットに配置するのに支援が必要であることをプルリクエストで言及できます。

#### 2. テストの種類を決定する
Livewireテストスイートは、次の2種類のテストから成ります。

1. **単体テスト**: これらのテストは、LivewireのPHP実装に焦点を当てています。
2. **ブラウザテスト**: これらのテストは、実際のブラウザ内で一連のステップを実行し、正しい結果をアサートします。それらは主にLivewireのJavaScript実装に焦点を当てています。

どちらの種類のテストを選択すればよいかわからない場合、またはLivewireのテストの作成に慣れていない場合は、ブラウザテストから始めることができます。アプリケーションとブラウザで実行する手順を実装して、バグを再現します。

単体テストは`UnitTest.php`ファイルに追加し、ブラウザテストは`BrowserTest.php`に追加する必要があります。これらのファイルのいずれかまたは両方が存在しない場合は、自分で作成できます。

**単体テスト**

```php
use Tests\TestCase;

class UnitTest extends TestCase
{
    public function test_livewire_can_run_action(): void
    {
       // …
    }
}
```

**ブラウザテスト**

```php
use Tests\BrowserTestCase;

class BrowserTest extends BrowserTestCase
{
    public function test_livewire_can_run_action()
    {
        // …
    }
}
```

> [!tip] テストの書き方がわからない？
> 既存の単体テストとブラウザテストを調べて、テストの書き方を学ぶことができます。既存のテストをコピーして貼り付けるだけでも、独自のテストを作成するための優れた出発点となります。

#### 3. テストを実行する
プルリクエストを送信する前に、テストが成功することを確認してください。次のコマンドのいずれかを実行することで確認できます。

```shell
vendor/bin/phpunit --filter "test_can_make_method_a_computed" # To run a specific test
vendor/bin/phpunit # To run all tests
```

デフォルトでは、ブラウザテストをヘッド付きモードで実行します。ヘッドレスモードで実行する場合は、Livewireリポジトリのルートに`.env`ファイルを作成し、`DUSK_HEADLESS_DISABLED=false`を追加してください。

#### 4. プルリクエストのブランチを準備する
機能または失敗するテストが完了したら、Pull Request (PR) をLivewireリポジトリに送信します。まず、変更を別のブランチにコミットしてください (`main`の使用は避けてください)。新しいブランチを作成するには、`git`コマンドを使用します。

```shell
git checkout -b my-feature
```

ブランチには任意の名前を付けることができますが、後々のために、機能または失敗するテストを反映するわかりやすい名前を使用すると役立ちます。

次に、変更をブランチにコミットします。`git add .`を使用してすべての変更をステージングし、`git commit -m "Add my feature"`を使用して、わかりやすいコミットメッセージとともにすべての変更をコミットします。

ただし、ブランチは現在、ローカルマシンでのみ使用可能です。Pull Requestを作成するには、`git push`を使用してブランチをフォークしたLivewireリポジトリにプッシュする必要があります。

```shell
git push origin my-feature

Enumerating objects: 13, done.
Counting objects: 100% (13/13), done.
Delta compression using up to 8 threads
Compressing objects: 100% (6/6), done.

To github.com:Username/livewire.git
 * [new branch]        my-feature -> my-feature
```

#### 5. プルリクエストを送信する
もう少しです！Webブラウザを開き、フォークしたLivewireリポジトリ (`https://github.com/<your-username>/livewire`)に移動します。画面の中央に、新しい通知「**my-feature had recent pushes 1 minute ago**」と「**Compare & pull request**」というボタンが表示されます。ボタンをクリックして、プルリクエストフォームを開きます。

フォームに、プルリクエストを説明するタイトルを入力し、説明セクションに進みます。テキストエリアには、あらかじめ定義したテンプレートがすでに入っています。すべての質問に答えてみてください。

```
Review the contribution guide first at: https://livewire.laravel.com/docs/contribution-guide

1️⃣ Is this something that is wanted/needed? Did you create a discussion about it first?
Yes, you can find the discussion here: https://github.com/livewire/livewire/discussions/999999

2️⃣ Did you create a branch for your fix/feature? (Main branch PR's will be closed)
Yes, the branch is named `my-feature`

3️⃣ Does it contain multiple, unrelated changes? Please separate the PRs out.
No, the changes are only related to my feature.

4️⃣ Does it include tests? (Required)
Yes

5️⃣ Please include a thorough description (including small code snippets if possible) of the improvement and reasons why it's useful.

These changes will improve memory usage. You can see the benchmark results here:

// …

```

すべて設定完了？**Create pull request**をクリックしてください🚀 おめでとうございます！初めての貢献に成功しました🎉

メンテナがPRを確認し、フィードバックを提供したり、変更を要求したりする場合があります。できるだけ早くフィードバックに対応するようにしてください。

Livewireへの貢献ありがとうございます！
