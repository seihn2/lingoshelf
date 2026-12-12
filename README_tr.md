# LingoShelf

[简体中文](README.md) · [English](README_en.md) · [Русский](README_RU.md) · [Türkçe](README_tr.md)

LingoShelf, sözlükler ve yapay zeka araçlarıyla yabancı dilde EPUB kitapları derinlemesine okumak için geliştirilmiş açık kaynaklı bir Android okuyucusudur. Japonca bir romanda furigana açabilir ya da İngilizce bir kitap okurken bilmediğiniz kelimelere bakıp uzun cümleleri okuma sayfasından ayrılmadan inceleyebilirsiniz.

[Android Beta 6 İndir](https://github.com/seihn2/lingoshelf/releases/download/lingoshelf-android-beta.6/LingoShelf-1.15.0-beta.6-android-universal.apk) · [Tüm Sürümler ve Doğrulama Dosyaları](https://github.com/seihn2/lingoshelf/releases)

## Özellikler

### Okuma ve Yazı Tipleri

- EPUB okuma ve Japonca furigana desteği
- Japonca, Çince, İngilizce ve Fransızca için çevrimdışı önizlemeli ve isteğe bağlı indirilebilen 10 serif ve sans-serif yazı tipi
- Uygulama genelinde birleşik seçim kutuları ve uzun listelerde arama desteği

### Çeviri ve Paralel Okuma

- İsteğe bağlı çoklu dil geçişli seçili metin çevirisi
- Ön çeviri ve bağlam için ayrı karakter bütçesi sunan tam metin paralel çeviri

### Yapay Zeka ve Kelime Defteri

- Bağlam içi yapay zeka sözlük araması, seçilen maddeleri kelime defterine ekleme ve dile göre filtreleme
- Uzun cümle analizi, ifade açıklaması, aşamalı çeviri, önceki olay özeti, kitap bazlı terim belleği ve özel yapay zeka becerileri
- OpenAI Responses desteği ve isteğe bağlı OpenAI TTS seslendirme

### Çevrimdışı Sözlükler ve Eşitleme

- İsteğe bağlı indirilebilen beş çevrimdışı sözlük (EN-EN, EN-ZH, JA-ZH, JA-JA, ZH-ZH) ve uyumlu yerel MDict 2.x içe aktarma
- İsteğe bağlı WebDAV eşitleme

## Android Kurulumu

Yukarıdaki doğrudan bağlantıyı kullanabilir ya da [Tüm Sürümler ve Doğrulama Dosyaları](https://github.com/seihn2/lingoshelf/releases) sayfasından en güncel `LingoShelf Android Beta` sürümüne giderek `-universal.apk` ile biten dosyayı indirebilir ve yanındaki SHA256 değerini doğrulayabilirsiniz.

Uygulama kimliği `com.seihn2.lingoshelf` olarak tanımlıdır. Aynı imzaya sahip paket eski LingoShelf kurulumunun üzerine doğrudan kurulabilir ve uygulama orijinal Anx Reader ile yan yana çalışabilir. Orijinal Anx Reader kitaplığı otomatik olarak aktarılmaz.

## Kaynak ve Bağlantılar

LingoShelf, [Anx Reader](https://github.com/Anxcye/anx-reader) 1.15.0 Beta 3 sürümü temel alınarak bağımsız biçimde sürdürülür ve kaynak projenin resmi sürümü değildir. Anxcye MIT telif hakkı ile üçüncü taraf yazı tipi ve sözlüklerin kendi lisansları [LICENSE](LICENSE) kapsamında korunur.

Ana sayfa için [README.md](README.md), İngilizce sürüm için [README_en.md](README_en.md), kullanım ve gizlilik notları için [docs/usage.md](docs/usage.md) ile [docs/privacy.md](docs/privacy.md) dosyalarına bakabilirsiniz.
