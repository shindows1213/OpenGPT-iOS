# Как получить IPA, если у тебя Linux и уже установлен TrollStore

## Почему IPA нельзя собрать прямо в Linux

Этот проект — нативное приложение UIKit. Для сборки нужны Xcode и iOS SDK от Apple; обычный Linux Swift toolchain не содержит UIKit и iOS SDK. Поэтому исходники можно хранить и редактировать на Linux, но компиляцию выполняем на macOS runner в GitHub Actions. Для этого не нужен твой Mac и не нужна обычная Apple-подпись: workflow собирает arm64 `.app` без code signing и упаковывает его в IPA для TrollStore.

## Один раз настроить сборку

1. Создай новый пустой репозиторий на GitHub.
2. Распакуй `OpenGPT-iOS-project.zip` на Linux.
3. В терминале перейди в папку проекта и отправь его в новый репозиторий (замени URL на свой):

   ```bash
   cd OpenGPT-iOS
   git init
   git add .
   git commit -m "Initial OpenGPT iOS project"
   git branch -M main
   git remote add origin https://github.com/USERNAME/REPOSITORY.git
   git push -u origin main
   ```

   В корне репозитория должны оказаться `OpenGPT.xcodeproj`, папка `OpenGPT` и `.github/workflows/build-ipa.yml`.
4. Открой вкладку **Actions** репозитория и разреши GitHub Actions, если GitHub попросит.
5. Запусти workflow **Build OpenGPT IPA** через **Run workflow**. Также workflow запускается автоматически при push в `main`.
6. Дождись зелёного статуса и скачай артефакт **OpenGPT-unsigned-IPA**. Это ZIP-архив артефакта, внутри которого лежит `OpenGPT-unsigned.ipa`.

## Передать IPA с Linux на iPhone

Самый простой вариант без кабеля — локальная Wi-Fi сеть:

1. Распакуй скачанный GitHub artifact на Linux, чтобы получить `OpenGPT-unsigned.ipa`.
2. Открой терминал в каталоге с IPA и выполни:

   ```bash
   python3 -m http.server 8000 --bind 0.0.0.0
   ```

3. Узнай локальный IP компьютера:

   ```bash
   hostname -I
   ```

4. Подключи iPhone и Linux к одной Wi-Fi сети. На iPhone открой Safari и перейди по адресу `http://IP_ТВОЕГО_LINUX:8000/OpenGPT-unsigned.ipa`.
5. Сохрани файл в «Файлы» → «Загрузки».

Если локальная сеть запрещает соединения между устройствами, используй LocalSend или USB-флешку с Lightning-переходником.

## Установить через TrollStore

1. Открой TrollStore.
2. Перейди в раздел **Apps** и нажми `+`.
3. Выбери **Install IPA File**.
4. Выбери `OpenGPT-unsigned.ipa` из приложения «Файлы» → «Загрузки».
5. Нажми Install и дождись завершения.

Filza для установки не обязательна. Её можно использовать для перемещения/просмотра файла, но устанавливать IPA лучше непосредственно через TrollStore. Не запускай установку этого файла через обычный установщик Filza.

## После установки

1. Открой OpenGPT.
2. Перейди в настройки и вставь свой OpenAI API key.
3. Оставь модель `gpt-6.2-sol` или укажи другую модель, доступную твоему API-проекту.
4. Отправь короткий тестовый запрос.

Ключ не вшит в IPA. Он сохраняется локально в Keychain на устройстве. API оплачивается отдельно от подписки ChatGPT.
