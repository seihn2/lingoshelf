<p align="center">
  <img src="docs/images/lingoshelf.png" alt="LingoShelf" width="84">
</p>

<h1 align="center">LingoShelf</h1>

<p align="center">辞書引きと対訳に強い Android 向けオープンソース外国語 EPUB リーダー。</p>

<p align="center">
  <a href="README.md">简体中文</a> · <a href="README_en.md">English</a> · <strong>日本語</strong> · <a href="README_ko.md">한국어</a> · <a href="README_fr.md">Français</a> · <a href="README_es.md">Español</a>
</p>

<p align="center">
  <a href="https://github.com/seihn2/lingoshelf/releases/tag/v1.1"><img alt="Android 1.1" src="https://img.shields.io/badge/Android-1.1-6545C5?style=flat-square"></a>
  <a href="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml"><img alt="Android CI" src="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/License-MIT-277767?style=flat-square"></a>
</p>

<p align="center">
  <strong><a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk">Android 1.1 APK をダウンロード</a></strong> ·
  <a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk.sha256">SHA-256</a> ·
  <a href="https://github.com/seihn2/lingoshelf/releases">全リリースとチェックサム</a>
</p>

<p align="center">
  <img src="docs/images/library.png" alt="本棚" width="30%">
  <img src="docs/images/reader-tools.png" alt="読書ツール" width="30%">
  <img src="docs/images/library-dark.png" alt="ダークテーマの本棚" width="30%">
</p>

## クイックスタート

1. ユニバーサル APK をダウンロードし、同名の `.sha256` ファイルで整合性を確認してから導入します。同じ署名の APK なら既存の LingoShelf に上書き更新できます。
2. 本棚の `+` から EPUB を読み込み、続きから読むカードをタップすると前回の位置に戻れます。
3. 単語や文を長押しして辞書検索や翻訳を行い、意味と例文を下部バーの単語帳に保存できます。単語帳は言語ごとに絞り込め、右上からノートへ移動できます。
4. 新しい設定ホームから読書、翻訳、AI 設定、オフライン辞書へ直接アクセスでき、WebDAV とバックアップは同期内にあります。

[**使い方ガイド**](docs/usage.md) · [トラブルシューティング](docs/troubleshooting.md) · [問題を報告](https://github.com/seihn2/lingoshelf/issues/new/choose)

## 実用機能

- **多言語リーディング**　選択翻訳はデフォルトで 1 言語に翻訳され、必要に応じて対象言語を追加できます。全文の多言語対訳では、先読み翻訳と参照コンテキストの文字数上限を個別に設定できます。
- **オフライン辞書**　英英・英中・日中・日日・中中の5種類のオフライン辞書を必要に応じてダウンロードできます。一部の MDict 2.x（MDX/MDD）辞書のインポートに対応しています。
- **AI 精読**　読書中の文脈に合わせた単語検索やフレーズの検出、長文の構造分解に加え、訳文を段階的に確認できます。読みかけの本を再開するときにこれまでの流れを振り返ったり、本ごとの用語を記録したり、独自の AI スキルを作成したりすることも可能です。
- **組版**　日本語のルビ表示に対応し、中英日仏の明朝系とゴシック系の読書フォント 10 種をオフラインでプレビューして必要なものだけダウンロードできます。

## 通信とプライバシー

ローカル読書と取得済みの辞書はオフラインで使えます。OpenAI Responses を含む AI 機能、オンライン翻訳、任意利用の OpenAI TTS は関連テキストを選択先のサービスへ送信し、料金が発生する場合があります。WebDAV 同期は任意です。

[プライバシー](docs/privacy.md) · [利用規約](docs/terms.md)

## ローカルビルド

Flutter 3.47.2、JDK 17、Android SDK 36、NDK 28.2.13676358、Node.js、Git が必要です。

```bash
git clone https://github.com/seihn2/lingoshelf.git
cd lingoshelf
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs

flutter test
node --test test/epub_spine_test.mjs
flutter build apk --debug
```

問題報告にはバージョン、端末名、再現手順を添え、API キーや個人的な抜粋は削除してください。

[**コントリビュートとビルド**](CONTRIBUTING.md) · [問題を報告](https://github.com/seihn2/lingoshelf/issues/new/choose)

## ライセンスと謝辞

LingoShelf は Anxcye 氏が開発した [Anx Reader 1.15.0 Beta 3](https://github.com/Anxcye/anx-reader) をベースに独自に保守しているプロジェクトで、原作者の [MIT](LICENSE) 著作権表示を保持しています。フォントと辞書はそれぞれ個別のライセンスに従います。
