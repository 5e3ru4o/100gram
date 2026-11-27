#!/usr/bin/env bash
# Обновление «100 грамм» свежим Swiftgram (и проверка, насколько Telegram ушёл вперёд).
# Запуск:  Gram100/scripts/update.sh
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

say() { printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }
warn() { printf '\n\033[1;33m!!  %s\033[0m\n' "$*"; }

if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  warn "Есть незакоммиченные изменения. Закоммить их или спрячь (git stash), потом запусти снова."
  exit 1
fi

say "Получаю обновления Swiftgram и Telegram"
git fetch swiftgram
git fetch telegram

git checkout -q main

old="$(git rev-parse swiftgram-base)"
new="$(git rev-parse swiftgram/master)"
if [ "$old" = "$new" ]; then
  say "Swiftgram без изменений."
else
  if ! git merge-base --is-ancestor "$old" "$new"; then
    warn "История Swiftgram переписана (force-push). Проверь вручную: git log swiftgram-base..swiftgram/master"
    exit 1
  fi
  say "Новых коммитов в Swiftgram: $(git rev-list --count "$old..$new")"
  git branch -f swiftgram-base "$new"

  say "Вливаю Swiftgram в main"
  if ! git merge --no-edit -m "Merge Swiftgram $(git log -1 --format=%s swiftgram-base | cut -c1-60)" swiftgram-base; then
    warn "Конфликты. Список: git status"
    warn "Исправь файлы, затем: git add <файлы> && git commit"
    warn "Отменить слияние целиком: git merge --abort"
    exit 1
  fi
fi

say "Обновляю сабмодули"
git submodule sync --recursive
git submodule update --init --recursive --jobs 8

ahead="$(git rev-list --count swiftgram-base..telegram/master || echo '?')"
say "Официальный Telegram впереди Swiftgram на $ahead коммит(ов)."
if [ "$ahead" != "0" ]; then
  echo "    Посмотреть: git log --oneline swiftgram-base..telegram/master"
  echo "    Забрать один фикс: git cherry-pick <коммит>"
fi

say "Отправить на GitHub: git push origin main swiftgram-base"
