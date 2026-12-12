<p align="center">
  <img src="docs/images/lingoshelf.png" alt="LingoShelf" width="84">
</p>

<h1 align="center">LingoShelf</h1>

<p align="center">Lecteur EPUB open source sur Android pour les langues étrangères, axé sur la recherche instantanée et la traduction parallèle.</p>

<p align="center">
  <a href="README.md">简体中文</a> · <a href="README_en.md">English</a> · <a href="README_ja.md">日本語</a> · <a href="README_ko.md">한국어</a> · <strong>Français</strong> · <a href="README_es.md">Español</a>
</p>

<p align="center">
  <a href="https://github.com/seihn2/lingoshelf/releases/tag/v1.1"><img alt="Android 1.1" src="https://img.shields.io/badge/Android-1.1-6545C5?style=flat-square"></a>
  <a href="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml"><img alt="Android CI" src="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/License-MIT-277767?style=flat-square"></a>
</p>

<p align="center">
  <strong><a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk">Télécharger l&#x27;APK Android 1.1</a></strong> ·
  <a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk.sha256">SHA-256</a> ·
  <a href="https://github.com/seihn2/lingoshelf/releases">Toutes les versions et sommes de contrôle</a>
</p>

<p align="center">
  <img src="docs/images/library.png" alt="Bibliothèque" width="30%">
  <img src="docs/images/reader-tools.png" alt="Outils de lecture" width="30%">
  <img src="docs/images/library-dark.png" alt="Bibliothèque sombre" width="30%">
</p>

## Démarrage rapide

1. Téléchargez l'APK universel puis vérifiez le fichier `.sha256` du même nom. Un paquet doté de la même signature met directement à jour une ancienne installation de LingoShelf.
2. Touchez `+` dans la bibliothèque pour importer un EPUB, puis touchez la carte de reprise pour revenir au dernier passage lu.
3. Appuyez longuement sur un mot ou une phrase pour consulter le dictionnaire ou traduire, puis enregistrez les définitions et les exemples dans l'onglet Vocabulaire de la barre inférieure. Vous pouvez filtrer les entrées par langue et ouvrir les Notes depuis le coin supérieur droit de Vocabulaire.
4. La nouvelle page d'accueil des paramètres offre un accès direct à la lecture, à la traduction, aux paramètres IA et aux dictionnaires hors ligne, avec WebDAV et la sauvegarde regroupés dans Synchronisation.

[**Guide d'utilisation**](docs/usage.md) · [Dépannage](docs/troubleshooting.md) · [Signaler un problème](https://github.com/seihn2/lingoshelf/issues/new/choose)

## Fonctions de lecture

- **Lecture multilingue**

  La traduction sur sélection vise une seule langue par défaut, mais vous pouvez ajouter d'autres langues cibles. Pour la traduction parallèle multilingue du texte intégral, vous pouvez définir séparément la limite de caractères de la traduction anticipée et du contexte de référence.
- **Dictionnaires hors ligne**

  Cinq dictionnaires hors ligne (anglais-anglais, anglais-chinois, japonais-chinois, japonais-japonais et chinois-chinois) sont téléchargeables à la demande. L'importation de certains dictionnaires MDict 2.x (MDX/MDD) est prise en charge.
- **Lecture approfondie IA**

  Consultez les mots en contexte, repérez les expressions, décomposez les phrases longues et affichez la traduction étape par étape. Vous pouvez aussi obtenir un rappel de ce que vous avez déjà lu en reprenant un livre, enregistrer la terminologie propre à chaque ouvrage et créer des compétences IA.
- **Typographie**

  Affiche les furigana japonais et permet de prévisualiser hors ligne 10 polices de lecture avec ou sans empattement pour le chinois, l'anglais, le japonais et le français avant de les télécharger à la demande.

## Réseau et confidentialité

La lecture locale et les dictionnaires téléchargés fonctionnent hors ligne. Les fonctions IA dont OpenAI Responses, la traduction en ligne et le TTS OpenAI facultatif envoient le texte concerné au fournisseur choisi et peuvent entraîner des frais. La synchronisation WebDAV reste facultative.

[Confidentialité](docs/privacy.md) · [Conditions d'utilisation](docs/terms.md)

## Compilation locale

Nécessite Flutter 3.47.2, JDK 17, Android SDK 36, NDK 28.2.13676358, Node.js et Git.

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

Joignez la version de l'application, le modèle de l'appareil et les étapes de reproduction dans tout signalement, et retirez vos clés API ainsi que les extraits privés.

[**Contribuer et compiler**](CONTRIBUTING.md) · [Signaler un problème](https://github.com/seihn2/lingoshelf/issues/new/choose)

## Licence et crédits

LingoShelf est maintenu de manière indépendante à partir d'[Anx Reader 1.15.0 Beta 3](https://github.com/Anxcye/anx-reader), développé par Anxcye, et conserve la mention de droit d'auteur [MIT](LICENSE) d'origine. Les polices et dictionnaires restent soumis à leurs licences respectives.
