# OpenGPT-iOS

**Экспериментальный нативный GPT-клиент для iPhone на Swift и UIKit.**

OpenGPT-iOS — открытый проект приложения для общения с моделями OpenAI API. Проект создавался с целью запуска на старых устройствах Apple, в том числе на iPhone с iOS 15.

Проект находится в разработке. Приветствуются исправления ошибок, идеи и Pull Request от сообщества.

## Возможности и состояние проекта

- Нативное приложение на Swift / UIKit.
- Интеграция с OpenAI API.
- Сборка IPA через GitHub Actions.
- Архитектура ARM64.
- Минимальная версия iOS в текущей сборке — 12.0.
- Хранение настроек и API-ключа предусмотрено в приложении.

**Что ещё нужно улучшить:**
- Добавить нормальную иконку приложения.
- Проверить запуск и работу на разных версиях iOS.
- Улучшить интерфейс и обработку ошибок API.
- Улучшить выбор моделей.
- Проверить и развить работу с изображениями.
- Развить систему агентов.
- Оптимизировать работу на старых iPhone.

## Установка на iPhone

Для установки готового IPA понадобится:
- iPhone или iPad с совместимой версией iOS.
- Установленный TrollStore.
- IPA-файл из раздела Releases.

### Инструкция

1. Откройте раздел Releases этого репозитория.
2. Скачайте `OpenGPT-unsigned.ipa`.
3. Откройте TrollStore.
4. Нажмите `+` или выберите установку IPA-файла.
5. Укажите скачанный файл.
6. Дождитесь окончания установки.

Это экспериментальная неподписанная сборка для установки через TrollStore. Работа на каждом устройстве не гарантируется.

## Сборка приложения

Сборка выполняется через GitHub Actions на macOS с Xcode.

### Вариант 1. Собрать самостоятельно через GitHub Actions

1. Сделайте Fork репозитория.
2. Откройте вкладку Actions.
3. Выберите workflow `Build OpenGPT IPA`.
4. Нажмите `Run workflow`.
5. Дождитесь завершения сборки.
6. Откройте завершённый запуск workflow.
7. Скачайте artifact `OpenGPT-unsigned-IPA`.
8. Внутри архива будет `OpenGPT-unsigned.ipa`.

Сборка также запускается автоматически при push в ветку `main`.

### Вариант 2. Локальная сборка на macOS

Необходимы:
- macOS;
- Xcode;
- Git.

Команда сборки из корня проекта:

```bash
xcodebuild \
  -project OpenGPT.xcodeproj \
  -scheme OpenGPT \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  ARCHS=arm64 \
  ONLY_ACTIVE_ARCH=NO \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  clean build
```

Linux сам по себе не предоставляет Xcode. Для пользователей Linux предусмотрен вариант сборки через GitHub Actions.

## Настройка OpenAI API

Приложению требуется собственный API-ключ OpenAI.

1. Создайте ключ на https://platform.openai.com/api-keys
2. Откройте приложение.
3. Перейдите в Settings.
4. Вставьте свой API-ключ.
5. Укажите доступную вашему API-проекту модель, если приложение предлагает такую настройку.

**Важно:**
- Подписка ChatGPT Free или Plus не предоставляет бесплатный API-баланс.
- Использование API может быть платным.
- Каждый пользователь должен использовать собственный API-ключ.
- Не публикуйте свой ключ в Issues, Pull Requests, скриншотах или исходном коде.

## Как помочь проекту

Любой желающий может помочь развитию OpenGPT-iOS.

Можно:
- исправлять ошибки;
- улучшать дизайн;
- добавлять новые функции;
- оптимизировать производительность;
- тестировать приложение на разных устройствах;
- добавлять поддержку новых возможностей OpenAI API;
- улучшать систему агентов;
- работать над поддержкой изображений.

### Как предложить исправление

1. Сделайте Fork репозитория.
2. Создайте отдельную ветку.
3. Внесите изменения.
4. Проверьте сборку.
5. Создайте Pull Request с описанием изменений.

При обнаружении ошибки создайте Issue и укажите:
- модель устройства;
- версию iOS;
- что именно произошло;
- как повторить ошибку;
- лог сборки или скриншот, если есть.

Не прикладывайте API-ключи и другие секретные данные.

## Структура проекта

```text
OpenGPT-iOS/
├── .github/
│   └── workflows/
│       └── build-ipa.yml
├── OpenGPT.xcodeproj/
├── OpenGPT/
│   ├── AppDelegate.swift
│   ├── ChatViewController.swift
│   ├── DataStore.swift
│   ├── Info.plist
│   ├── KeychainStore.swift
│   ├── Models.swift
│   ├── OpenAIClient.swift
│   └── SettingsViewController.swift
├── .gitignore
├── BUILD_ON_LINUX_RU.md
└── build-unsigned-ipa.sh
```

## Известные ограничения

Текущая сборка успешно прошла GitHub Actions и проверку архитектуры ARM64. В `Info.plist` указана минимальная версия iOS 12.0.

При тестировании на iPhone 7 обнаружена проблема с отображением иконки приложения. Полная проверка запуска, всех функций и API ещё не завершена.

Пожалуйста, считайте проект экспериментальным.

## Безопасность

Не добавляйте API-ключи в репозиторий. Не используйте общий ключ разработчика для всех пользователей.

Для публичного приложения стоит отдельно продумать безопасную серверную архитектуру API-запросов. Локальное хранение ключа в Keychain само по себе не делает клиентское приложение полностью защищённым от извлечения ключа.

## Лицензия

Перед публикацией необходимо добавить файл `LICENSE` и выбрать условия распространения проекта. Например, MIT License подойдёт, если автор хочет разрешить свободное использование, изменение и распространение кода с сохранением уведомления об авторских правах.

---

# English

**An experimental native GPT client for iPhone, built with Swift and UIKit.**

OpenGPT-iOS is an open-source iOS application project designed to communicate with models through the OpenAI API. The project aims to support older Apple devices, including iPhones running iOS 15.

The project is currently under development. Bug fixes, ideas, and community contributions are welcome!

## Features and Project Status

- Native Swift / UIKit application.
- OpenAI API integration.
- IPA builds using GitHub Actions.
- ARM64 architecture.
- Current minimum iOS deployment target: 12.0.
- Application settings and API key storage are implemented.

**Areas that need improvement:**
- Add a proper application icon.
- Test the application on different iOS versions.
- Improve the user interface and API error handling.
- Improve model selection.
- Test and expand image support.
- Develop the agent system.
- Optimize performance on older iPhones.

## Installing on iPhone

To install the IPA, you need:
- An iPhone or iPad running a compatible iOS version.
- TrollStore installed.
- An IPA file from the repository's Releases section.

### Installation Guide

1. Open the Releases section of this repository.
2. Download `OpenGPT-unsigned.ipa`.
3. Open TrollStore.
4. Tap `+` or select the IPA installation option.
5. Select the downloaded IPA file.
6. Wait for the installation to finish.

This is an experimental unsigned build intended for installation through TrollStore. Successful installation and operation are not guaranteed on every device.

## Building the Application

The application is built using GitHub Actions on macOS with Xcode.

### Option 1. Build Using GitHub Actions

1. Fork this repository.
2. Open the Actions tab.
3. Select the `Build OpenGPT IPA` workflow.
4. Click `Run workflow`.
5. Wait for the build to finish.
6. Open the completed workflow run.
7. Download the `OpenGPT-unsigned-IPA` artifact.
8. Extract the archive to get `OpenGPT-unsigned.ipa`.

The workflow also runs automatically whenever changes are pushed to the `main` branch.

### Option 2. Build Locally on macOS

Requirements:
- macOS;
- Xcode;
- Git.

Run the following command from the project root:

```bash
xcodebuild \
  -project OpenGPT.xcodeproj \
  -scheme OpenGPT \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  ARCHS=arm64 \
  ONLY_ACTIVE_ARCH=NO \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  clean build
```

Linux does not provide Xcode natively. Linux users can build the application through GitHub Actions instead.

## Configuring the OpenAI API

The application requires your own OpenAI API key.

1. Create an API key at https://platform.openai.com/api-keys
2. Open the application.
3. Navigate to Settings.
4. Enter your API key.
5. Select a model available to your API account, if model selection is provided.

**Important:**
- ChatGPT Free and Plus subscriptions do not include free API credits.
- API usage may incur additional costs.
- Every user should use their own API key.
- Never publish your API key in Issues, Pull Requests, screenshots, or source code.

## Contributing

Everyone is welcome to contribute to OpenGPT-iOS.

You can help by:
- Fixing bugs.
- Improving the design.
- Adding new features.
- Optimizing performance.
- Testing the application on different devices.
- Adding support for new OpenAI API capabilities.
- Improving the agent system.
- Expanding image support.

### How to Submit a Contribution

1. Fork this repository.
2. Create a separate branch.
3. Make your changes.
4. Verify that the application builds successfully.
5. Submit a Pull Request describing your changes.

When reporting a bug, please create an Issue and include:
- Device model.
- iOS version.
- What happened.
- Steps to reproduce the issue.
- Build logs or screenshots, if available.

Never include API keys or other sensitive information.

## Project Structure

```text
OpenGPT-iOS/
├── .github/
│   └── workflows/
│       └── build-ipa.yml
├── OpenGPT.xcodeproj/
├── OpenGPT/
│   ├── AppDelegate.swift
│   ├── ChatViewController.swift
│   ├── DataStore.swift
│   ├── Info.plist
│   ├── KeychainStore.swift
│   ├── Models.swift
│   ├── OpenAIClient.swift
│   └── SettingsViewController.swift
├── .gitignore
├── BUILD_ON_LINUX_RU.md
└── build-unsigned-ipa.sh
```

## Known Limitations

The current build successfully completed GitHub Actions and passed the ARM64 architecture check. The `Info.plist` specifies iOS 12.0 as the minimum deployment target.

During testing on an iPhone 7, an application icon display issue was noticed. Full testing of application launch, all features, and API functionality has not yet been completed.

Please consider this project experimental.

## Security

Do not commit API keys to the repository. Do not use a shared developer API key for all users.

For a public application, a secure server-side API architecture should be considered separately. Storing an API key locally in the Keychain does not make a client application completely protected against key extraction.

## License

Before publishing, add a `LICENSE` file and choose the terms under which the project will be distributed. For example, the MIT License is suitable if you want to allow free use, modification, and distribution of the code while preserving the copyright notice.
