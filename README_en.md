<p align="center">
  <img src="docs/images/lingoshelf.png" alt="LingoShelf" width="84">
</p>

<h1 align="center">LingoShelf</h1>

<p align="center">Open-source Android EPUB reader for foreign languages with instant lookup and parallel translation.</p>

<p align="center">
  <a href="README.md">简体中文</a> · <strong>English</strong> · <a href="README_ja.md">日本語</a> · <a href="README_ko.md">한국어</a> · <a href="README_fr.md">Français</a> · <a href="README_es.md">Español</a>
</p>

<p align="center">
  <a href="https://github.com/seihn2/lingoshelf/releases/tag/v1.1"><img alt="Android 1.1" src="https://img.shields.io/badge/Android-1.1-6545C5?style=flat-square"></a>
  <a href="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml"><img alt="Android CI" src="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/License-MIT-277767?style=flat-square"></a>
</p>

<p align="center">
  <strong><a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk">Download Android 1.1 APK</a></strong> ·
  <a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk.sha256">SHA-256</a> ·
  <a href="https://github.com/seihn2/lingoshelf/releases">All releases and checksums</a>
</p>

<p align="center">
  <img src="docs/images/library.png" alt="Library" width="30%">
  <img src="docs/images/reader-tools.png" alt="Reader tools" width="30%">
  <img src="docs/images/library-dark.png" alt="Dark library" width="30%">
</p>

## Quick start

1. Install the universal APK after verifying the matching `.sha256` checksum file. Builds signed with the same key upgrade existing LingoShelf installs directly.
2. Tap `+` in the library to import an EPUB, and tap the continue reading card to return to your last spot.
3. Long-press any word or sentence to look it up or translate it, then save definitions and example sentences to Vocabulary in the bottom bar. Filter saved entries by language and open Notes from the top-right corner of Vocabulary.
4. The new Settings home gives direct access to Reading, Translation, AI Settings, and Offline Dictionaries, with WebDAV and backup organized under Sync.

[**User guide**](docs/usage.md) · [Troubleshooting](docs/troubleshooting.md) · [Report an issue](https://github.com/seihn2/lingoshelf/issues/new/choose)

## Built for reading

- **Multilingual reading**

  Selection translation defaults to one target language and lets you add more as needed. For full-text multilingual parallel translation, you can set separate character limits for pre-translation and reference context.
- **Offline dictionaries**

  Five offline dictionaries (English-English, English-Chinese, Japanese-Chinese, Japanese-Japanese, and Chinese-Chinese) are available for on-demand download. Importing some MDict 2.x (MDX/MDD) dictionaries is supported.
- **AI close reading**

  Look up words in context, identify phrases, break down long sentences, and reveal translations step by step. You can also recap earlier sections when resuming a book, save per-book terminology, and create custom AI skills.
- **Typography**

  Renders Japanese furigana and lets you preview 10 Chinese, English, Japanese, and French serif and sans-serif reading fonts offline before downloading on demand.

## Network and privacy

Local reading and downloaded dictionaries work offline. AI features including OpenAI Responses, online translation, and optional OpenAI TTS send relevant text to your chosen provider and may incur charges. WebDAV sync is optional.

[Privacy](docs/privacy.md) · [Terms of use](docs/terms.md)

## Local build

Requires Flutter 3.47.2, JDK 17, Android SDK 36, NDK 28.2.13676358, Node.js, and Git.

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

Include the app version, device model, and reproduction steps when reporting issues, and remove API keys and private excerpts.

[**Contributing and building**](CONTRIBUTING.md) · [Report an issue](https://github.com/seihn2/lingoshelf/issues/new/choose)

## License and credits

LingoShelf is independently maintained and builds on [Anx Reader 1.15.0 Beta 3](https://github.com/Anxcye/anx-reader) developed by Anxcye, retaining the original author's [MIT](LICENSE) copyright notice. Fonts and dictionaries are subject to their respective licenses.
