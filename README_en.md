<p align="center">
  <img src="docs/images/lingoshelf.png" alt="LingoShelf" width="80">
</p>

# LingoShelf

[简体中文](README.md) · [English](README_en.md) · [Русский](README_RU.md) · [Türkçe](README_tr.md)

LingoShelf is an open-source Android EPUB reader built for intensive foreign-language reading with dictionaries and AI tools. Whether you are reading a Japanese novel with furigana or looking up unfamiliar English words and breaking down complex sentences, everything works smoothly right from the reading page.

[Download Android Beta 6](https://github.com/seihn2/lingoshelf/releases/download/lingoshelf-android-beta.6/LingoShelf-1.15.0-beta.6-android-universal.apk) · [All Releases and Checksums](https://github.com/seihn2/lingoshelf/releases)

<p align="center">
  <img src="docs/images/library.png" alt="Library" width="29%">
  <img src="docs/images/reading.png" alt="Reading view" width="29%">
  <img src="docs/images/lookup.png" alt="Lookup simulated preview" width="29%">
</p>

The lookup screenshot on the right is a simulated example.

## Features

### Reading and Typography

- EPUB reading with Japanese furigana support
- 10 on-demand serif and sans-serif fonts for Japanese, Chinese, English, and French with offline sample previews right from the reading page
- Unified selection dialogs with search support for long option lists

### Translation and Parallel Reading

- Selection translation with on-demand multi-language switching
- Full-text multilingual parallel translation with separate character budgets for pre-translation and context

### AI Study Tools and Vocabulary

- AI contextual lookup with checkboxes to save entries to your vocabulary book and filter them by language
- Sentence breakdown, phrase explanation, progressive translation, story recap, per-book terminology memory, and custom AI skills
- OpenAI Responses support and optional OpenAI TTS playback

### Offline Dictionaries and Optional Sync

- On-demand offline dictionaries (EN-EN, EN-ZH, JA-ZH, JA-JA, ZH-ZH) and compatible local MDict 2.x import
- Optional WebDAV sync

## Installation

Use the direct download link above, or open [All Releases and Checksums](https://github.com/seihn2/lingoshelf/releases), select the latest `LingoShelf Android Beta` release, download the file ending with `-universal.apk`, and verify the adjacent SHA256 checksum.

The application ID is `com.seihn2.lingoshelf`. Same-signature builds update older LingoShelf installs directly, and LingoShelf can be installed alongside the original Anx Reader. The bookshelf from the original Anx Reader will not be imported automatically.

## Docs and Build

Read [Usage](docs/usage.md) for setup details, [Troubleshooting](docs/troubleshooting.md) and [Issue Triage](docs/issue-triage.md) for common issues, and [Contributing](CONTRIBUTING.md) for local build instructions.

## Privacy and Attribution

See [Privacy](docs/privacy.md) and [Terms](docs/terms.md) for network requests and license details. LingoShelf is independently maintained from [Anx Reader](https://github.com/Anxcye/anx-reader) 1.15.0 Beta 3 and is not an official upstream release. The original MIT copyright of Anxcye and the original licenses of third-party fonts and dictionaries are retained under [LICENSE](LICENSE).
