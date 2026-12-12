<p align="center">
  <img src="docs/images/lingoshelf.png" alt="LingoShelf" width="84">
</p>

<h1 align="center">LingoShelf</h1>

<p align="center">단어 검색과 대역 번역에 집중한 Android용 오픈소스 외국어 EPUB 리더입니다.</p>

<p align="center">
  <a href="README.md">简体中文</a> · <a href="README_en.md">English</a> · <a href="README_ja.md">日本語</a> · <strong>한국어</strong> · <a href="README_fr.md">Français</a> · <a href="README_es.md">Español</a>
</p>

<p align="center">
  <a href="https://github.com/seihn2/lingoshelf/releases/tag/v1.1"><img alt="Android 1.1" src="https://img.shields.io/badge/Android-1.1-6545C5?style=flat-square"></a>
  <a href="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml"><img alt="Android CI" src="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/License-MIT-277767?style=flat-square"></a>
</p>

<p align="center">
  <strong><a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk">Android 1.1 설치 파일 다운로드</a></strong> ·
  <a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk.sha256">SHA-256</a> ·
  <a href="https://github.com/seihn2/lingoshelf/releases">전체 릴리스 및 체크섬</a>
</p>

<p align="center">
  <img src="docs/images/library.png" alt="서재" width="30%">
  <img src="docs/images/reader-tools.png" alt="읽기 도구" width="30%">
  <img src="docs/images/library-dark.png" alt="다크 서재" width="30%">
</p>

## 빠른 시작

1. 공용 APK를 내려받은 뒤 같은 이름의 `.sha256` 파일로 무결성을 확인하세요. 서명이 같은 APK는 기존 LingoShelf 위에 바로 덮어써 업데이트할 수 있습니다.
2. 서재에서 `+` 버튼을 눌러 EPUB을 불러오고, 이어 읽기 카드를 탭해 마지막으로 읽던 위치로 돌아갑니다.
3. 단어나 문장을 길게 눌러 단어 검색이나 번역을 실행하고 뜻과 예문을 하단 바 단어장에 저장하세요. 단어장은 언어별로 필터링할 수 있으며 오른쪽 상단에서 노트를 열 수 있습니다.
4. 새 설정 홈에서 읽기, 번역, AI 설정, 오프라인 사전에 바로 들어갈 수 있으며 WebDAV와 백업은 동기화 메뉴 안에 있습니다.

[**사용 가이드**](docs/usage.md) · [문제 해결](docs/troubleshooting.md) · [문제 제보](https://github.com/seihn2/lingoshelf/issues/new/choose)

## 실전 읽기 기능

- **다국어 읽기**　텍스트 선택 번역은 기본적으로 한 가지 언어로 번역되며 원하는 대상 언어를 추가할 수 있습니다. 전문 다국어 대역에서는 미리 번역할 분량과 참고 문맥의 글자 수 상한을 각각 설정할 수 있습니다.
- **오프라인 사전**　영영, 영중, 일중, 일일, 중중 5종의 오프라인 사전을 필요에 따라 다운로드할 수 있습니다. 일부 MDict 2.x(MDX/MDD) 사전 가져오기를 지원합니다.
- **AI 정독**　독서 중 문맥에 맞춰 단어를 찾고 숙어와 표현을 파악하며 긴 문장을 분석하고 번역도 단계별로 살펴볼 수 있습니다. 읽던 책을 이어 볼 때 앞부분 내용을 되짚어 보고 책별 용어를 기록하며 맞춤형 AI 스킬도 직접 만들 수 있습니다.
- **조판**　일본어 후리가나 표시를 지원하며 중국어, 영어, 일본어, 프랑스어 세리프 및 산세리프 읽기 글꼴 10종을 오프라인에서 미리 보고 필요할 때만 내려받을 수 있습니다.

## 네트워크 및 개인정보

로컬 독서와 내려받은 사전은 오프라인으로 동작합니다. OpenAI Responses를 포함한 AI 기능, 온라인 번역, 선택 기능인 OpenAI TTS는 관련 텍스트를 선택한 서비스로 전송하며 요금이 발생할 수 있습니다. WebDAV 동기화는 선택 사항입니다.

[개인정보 안내](docs/privacy.md) · [이용 약관](docs/terms.md)

## 로컬 빌드

Flutter 3.47.2, JDK 17, Android SDK 36, NDK 28.2.13676358, Node.js, Git이 필요합니다.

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

문제를 제보할 때는 앱 버전, 기기 모델, 재현 단계를 함께 적고 API 키와 민감한 책 발췌문은 제거해 주세요.

[**기여 및 빌드**](CONTRIBUTING.md) · [문제 제보](https://github.com/seihn2/lingoshelf/issues/new/choose)

## 라이선스 및 크레딧

LingoShelf는 Anxcye가 개발한 [Anx Reader 1.15.0 Beta 3](https://github.com/Anxcye/anx-reader)을 바탕으로 독자적으로 유지보수하는 프로젝트이며 원저작자의 [MIT](LICENSE) 저작권 표시를 유지합니다. 글꼴과 사전은 각자의 라이선스를 따릅니다.
