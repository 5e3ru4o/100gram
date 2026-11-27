# 100 грамм

Неофициальный клиент Telegram для iOS на основе [Swiftgram](https://github.com/Swiftgram/Telegram-iOS),
который, в свою очередь, основан на [официальном Telegram-iOS](https://github.com/TelegramMessenger/Telegram-iOS).
Исходный код распространяется на условиях лицензии исходного проекта (GPL): код «100 грамм» должен оставаться открытым,
а указания авторства Telegram и Swiftgram в файлах — на месте.

- Название для пользователей: **100 грамм** / **100gram**
- Техническое имя в коде: **Gram100** (имена модулей Swift и идентификаторы не могут начинаться с цифры)

## Как устроен репозиторий

| Что | Где | Зачем |
|---|---|---|
| `origin` | github.com/5e3ru4o/100gram | наш код, сюда пушим |
| `swiftgram` | github.com/Swiftgram/Telegram-iOS | обновления Swiftgram (только чтение) |
| `telegram` | github.com/TelegramMessenger/Telegram-iOS | официальные обновления (только чтение) |
| ветка `swiftgram-base` | — | точная копия Swiftgram, **руками не трогаем** |
| ветка `main` | — | 100 грамм = Swiftgram + наши изменения |
| папка `Gram100/` | — | всё наше: модули, конфиги, скрипты, документация |

## Обновление

```sh
Gram100/scripts/update.sh          # подтянуть Swiftgram, влить в main, обновить сабмодули
git push origin main swiftgram-base
```

Скрипт также показывает, на сколько коммитов официальный Telegram опережает Swiftgram. Срочный фикс из Telegram
можно забрать точечно: `git cherry-pick <коммит>`.

## Правила, чтобы обновления проходили без боли

1. **Новая функция — новый модуль в `Gram100/`**, по образцу модулей в папке `Swiftgram/`
   (например, `Gram100/G100Settings/BUILD` + исходники). В чужие файлы — только точечное подключение.
2. **Каждую правку в коде Telegram или Swiftgram помечаем** комментарием `// MARK: 100gram`
   (Swiftgram делает так же — `// MARK: Swiftgram`). Так конфликты при слиянии сразу видно.
3. **Функцию Swiftgram не удаляем, а выключаем** (настройкой или флагом): удалённый код постоянно конфликтует с обновлениями.
4. **Ничего не коммитим в ветку `swiftgram-base`.**

## Первая сборка (симулятор / свой iPhone)

Нужны Mac, Xcode версии из `versions.json` и аккаунт Apple Developer (для iPhone; для симулятора — не обязательно).

1. Получи `api_id` и `api_hash` на https://my.telegram.org/apps (чужие использовать нельзя).
2. Скопируй конфиг: `cp Gram100/config/development.example.json Gram100/config/development.json`
   и заполни его. Для `bundle_id` сгенерируй строку: `openssl rand -hex 8`.
   Файл `development.json` в git не попадёт.
3. Создай в Xcode пустой проект с именем **Gram100** и Organization Identifier `org.<твоя строка>` —
   так Xcode сам создаст профили подписи. Team ID: «Связка ключей» → сертификат Apple Development → Organizational Unit.
4. Сгенерируй проект:

```sh
python3 build-system/Make/Make.py \
  --cacheDir="$HOME/telegram-bazel-cache" \
  generateProject \
  --configurationPath=Gram100/config/development.json \
  --xcodeManagedCodesigning
```

   Только для симулятора можно добавить `--disableProvisioningProfiles`.
   Если версия Xcode отличается от `versions.json` — флаг `--overrideXcodeVersion`.

## Ребрендинг — что сделать

- [ ] Название приложения и расширений → «100 грамм»
- [ ] Иконки приложения
- [ ] `bundle_id`, собственная `app_specific_url_scheme` вместо `tg` (чтобы не перехватывать ссылки официального приложения)
- [ ] Ссылки «О приложении», поддержка, политика конфиденциальности
- [ ] **Сервисы Swiftgram.** Модули `Swiftgram/SGAPI`, `SGIAP`, `SGPayWall`, `SGConfig` и параметр `sg_config`
      связаны с серверами и платной подпиской Swiftgram Pro. Решить: выключить, оставить или заменить своими.
- [ ] Указание в описании, что приложение неофициальное и основано на Telegram и Swiftgram
