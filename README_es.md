<p align="center">
  <img src="docs/images/lingoshelf.png" alt="LingoShelf" width="84">
</p>

<h1 align="center">LingoShelf</h1>

<p align="center">Lector EPUB de código abierto para Android enfocado en idiomas extranjeros, con consulta instantánea y traducción paralela.</p>

<p align="center">
  <a href="README.md">简体中文</a> · <a href="README_en.md">English</a> · <a href="README_ja.md">日本語</a> · <a href="README_ko.md">한국어</a> · <a href="README_fr.md">Français</a> · <strong>Español</strong>
</p>

<p align="center">
  <a href="https://github.com/seihn2/lingoshelf/releases/tag/v1.1"><img alt="Android 1.1" src="https://img.shields.io/badge/Android-1.1-6545C5?style=flat-square"></a>
  <a href="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml"><img alt="Android CI" src="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/License-MIT-277767?style=flat-square"></a>
</p>

<p align="center">
  <strong><a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk">Descargar APK de Android 1.1</a></strong> ·
  <a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk.sha256">SHA-256</a> ·
  <a href="https://github.com/seihn2/lingoshelf/releases">Todas las versiones y sumas de verificación</a>
</p>

<p align="center">
  <img src="docs/images/library.png" alt="Biblioteca" width="30%">
  <img src="docs/images/reader-tools.png" alt="Herramientas de lectura" width="30%">
  <img src="docs/images/library-dark.png" alt="Biblioteca oscura" width="30%">
</p>

## Inicio rápido

1. Descarga el APK universal y verifica el archivo `.sha256` con el mismo nombre. Las compilaciones con la misma firma actualizan directamente una instalación previa de LingoShelf.
2. Pulsa `+` en la biblioteca para importar un EPUB y toca la tarjeta de continuar leyendo para volver a tu última posición.
3. Mantén pulsada una palabra o frase para buscarla o traducirla y guarda sus definiciones y ejemplos en la pestaña Vocabulario de la barra inferior. Puedes filtrar por idioma y acceder a Notas desde la esquina superior derecha de Vocabulario.
4. La nueva pantalla principal de Ajustes da acceso directo a Lectura, Traducción, Ajustes de IA y Diccionarios sin conexión, con WebDAV y las copias de seguridad disponibles en Sincronización.

[**Guía de uso**](docs/usage.md) · [Solución de problemas](docs/troubleshooting.md) · [Informar un problema](https://github.com/seihn2/lingoshelf/issues/new/choose)

## Funciones de lectura

- **Lectura multilingüe**

  La traducción por selección muestra un idioma de destino por defecto y permite añadir más idiomas. En la traducción paralela multilingüe del texto completo, puedes configurar por separado el límite de caracteres para la traducción anticipada y el contexto de referencia.
- **Diccionarios sin conexión**

  Cinco diccionarios sin conexión (inglés-inglés, inglés-chino, japonés-chino, japonés-japonés y chino-chino) se pueden descargar bajo demanda. Se admite la importación de algunos diccionarios MDict 2.x (MDX/MDD).
- **Lectura detallada con IA**

  Consulta palabras en contexto, identifica expresiones, desglosa oraciones largas y revela la traducción paso a paso. También puedes ponerte al día con lo ya leído al retomar un libro, registrar la terminología propia de cada obra y crear habilidades de IA.
- **Tipografía**

  Muestra furigana japonés y permite previsualizar sin conexión 10 fuentes de lectura serif y sans-serif para chino, inglés, japonés y francés antes de descargarlas bajo demanda.

## Red y privacidad

La lectura local y los diccionarios descargados funcionan sin conexión. Las funciones de IA, incluido OpenAI Responses, la traducción en línea y el TTS opcional de OpenAI envían el texto correspondiente al proveedor elegido y pueden generar cargos. La sincronización WebDAV es opcional.

[Privacidad](docs/privacy.md) · [Términos de uso](docs/terms.md)

## Compilación local

Requiere Flutter 3.47.2, JDK 17, Android SDK 36, NDK 28.2.13676358, Node.js y Git.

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

Incluye la versión de la aplicación, el modelo del dispositivo y los pasos para reproducir el fallo, y elimina claves API y extractos privados.

[**Contribuir y compilar**](CONTRIBUTING.md) · [Informar un problema](https://github.com/seihn2/lingoshelf/issues/new/choose)

## Licencia y créditos

LingoShelf es un proyecto mantenido de forma independiente a partir de [Anx Reader 1.15.0 Beta 3](https://github.com/Anxcye/anx-reader), desarrollado por Anxcye, y conserva el aviso de derechos de autor [MIT](LICENSE) original. Las fuentes y los diccionarios se rigen por sus respectivas licencias.
