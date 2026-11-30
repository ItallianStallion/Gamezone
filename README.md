# GameZone

Навчальний інтернет-магазин ігрової периферії на Ruby on Rails: каталог товарів,
фільтри, кошик, замовлення, відгуки, звернення та адмін-панель.

## Стек

- Ruby 3.2.3, Rails 7.1.6
- PostgreSQL 18 (Active Record, `jsonb` для характеристик товару)
- Active Storage (фото товарів)
- Bootstrap + власні стилі (`cssbundling-rails`)
- Importmap, Turbo, Stimulus
- bcrypt, Kaminari, rails-i18n (українська локаль)

## Швидкий старт

```bash
# 1. PostgreSQL: роль і права на створення БД
sudo -u postgres psql -c "CREATE ROLE gamezone LOGIN PASSWORD 'gamezone' CREATEDB;"

# 2. Залежності
bundle install

# 3. База, схема та реальні демо-дані
bin/rails db:prepare
bin/rails db:seed

# 4. Запуск
bin/dev
```

За замовчуванням застосунок підключається до `127.0.0.1:5432` з користувачем
`gamezone` / паролем `gamezone`. Для іншого середовища задайте змінні:

```
PGHOST=... PGPORT=5432 PGUSER=... PGPASSWORD=... PGDATABASE=gamezone_development
```

## Демо-акаунти

| Роль | E-mail | Пароль |
|------|--------|--------|
| Адміністратор | `admin@gamezone.local` | `gamezone123` |
| Покупець | `buyer@gamezone.local` | `gamezone123` |

Додатково створюються покупці `olena@example.com`, `andrii@example.com`,
`sofia@example.com`, `dmytro@example.com` (той самий пароль) для демонстрації
відгуків.

## Дані та фото

`db/seeds.rb` створює 6 категорій, 18 реальних моделей товарів (Keychron,
Logitech, Razer, SteelSeries, Corsair, HyperX, Sony, Microsoft, 8BitDo, Samsung,
LG, ASUS, DXRacer, Secretlab), 18 відгуків, 3 замовлення та 2 звернення.
Скрипт ідемпотентний: повторний `db:seed` не створює дублікатів.

Фото лежать у `db/seed_images/` (1200×900 JPEG) і прикріплюються через Active
Storage. Джерела та ліцензії — у `db/seed_images/SOURCES.md` (Wikimedia Commons).
Перед реальною публікацією замініть ілюстрації на фото постачальника.

## Що вже працює

- Каталог: пошук за назвою/брендом/описом, фільтри за категорією, брендом і ціною,
  сортування, пагінація.
- Кошик для гостя та покупця; після входу гостьовий кошик зливається з акаунтом.
- Оформлення замовлення в транзакції з перевіркою та списанням залишку.
- Відгуки з оцінкою 1–5, один відгук на товар від користувача, модерація.
- Адмін-панель: категорії, товари (з кількома фото), замовлення, відгуки, звернення.
- CSRF-захист, `has_secure_password`, розмежування ролей на рівні контролера.
- Обмеження цілісності PostgreSQL: `CHECK` для цін/кількості/рейтингу, унікальні
  індекси кошика, `jsonb` + GIN-індекс для характеристик.

## Резервні копії

Перед переходом на PostgreSQL створено бекап робочої версії:

```
~/gamezone-rails-project/backups/gamezone-pre-postgres-<дата>.tar.gz
~/gamezone-rails-project/backups/development.sqlite3.<дата>.bak
```

Копії також збережено в `C:\Users\User\Documents\gamezone-backups`.

## Подальші ідеї

- Повернення залишку на склад під час скасування замовлення.
- Завантаження кількох фото з видаленням окремих зображень в адмінці.
- Сортування за рейтингом і кількістю відгуків.
- Тести (моделі, інтеграційні сценарії кошика й оформлення).
