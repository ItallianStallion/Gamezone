# Реальні демонстраційні дані каталогу GameZone.
# Назви, бренди, характеристики та орієнтовні ціни (₴) відповідають реальним моделям.
# Фото лежать у db/seed_images (джерела — Wikimedia Commons, див. SOURCES.md).

puts "== GameZone seeds =="

def seed_user!(email, name, role: "customer")
  user = User.find_or_initialize_by(email: email)
  user.name = name
  user.role = role
  user.password = "gamezone123" if user.new_record?
  user.save!
  user
end

admin  = seed_user!("admin@gamezone.local", "Адміністратор", role: "admin")
buyer  = seed_user!("buyer@gamezone.local", "Тестовий покупець")
olena  = seed_user!("olena@example.com", "Олена Коваль")
andrii = seed_user!("andrii@example.com", "Андрій Мельник")
sofia  = seed_user!("sofia@example.com", "Софія Бондар")
dmytro = seed_user!("dmytro@example.com", "Дмитро Шевченко")

# Прибираємо старі вигадані товари, якщо база вже містила демо-наповнення.
Product.where(brand: %w[NovaKey Voltix Arcline]).find_each(&:destroy)
Product.where(name: "dfdfdsf").find_each(&:destroy)

category_names = ["Клавіатури", "Миші", "Гарнітури", "Геймпади", "Монітори", "Крісла"]
categories = category_names.index_with { |name| Category.find_or_create_by!(name: name) }

# Підкатегорії для демонстрації власної логіки (батьківська категорія)
subcategory_names = {
  "Клавіатури" => ["Механічні", "Мембранні", "TKL"],
  "Миші"       => ["Бездротові", "Дротові", "Для FPS"],
  "Гарнітури"  => ["Накладні", "Бездротові гарнітури", "Ігрові", "Провідні гарнітури"],
  "Геймпади"   => ["Для PC", "Xbox", "PlayStation", "Для Switch"],
  "Монітори"   => ["144 Гц", "165 Гц", "QHD"],
  "Крісла"     => ["Екошкіра", "Тканина", "З RGB"]
}
subcategories = {}
subcategory_names.each do |parent_name, names|
  parent = categories.fetch(parent_name)
  names.each do |name|
    subcategory = Category.find_or_create_by!(name: name, parent: parent)
    subcategories[name] = subcategory
  end
end

# Прибираємо застарілі однойменні підкатегорії від попередніх версій seed
Category.where(name: "Дротові").where.not(id: subcategories["Дротові"].id).destroy_all

# Який товар до якої підкатегорії належить
product_subcategories = {
  "Keychron K8 Pro"              => "TKL",
  "Logitech G Pro TKL"           => "TKL",
  "Razer BlackWidow V4 X"        => "Механічні",
  "Logitech G502 X Plus"         => "Бездротові",
  "Razer DeathAdder V2"          => "Для FPS",
  "SteelSeries Rival 3"          => "Дротові",
  "Corsair Void Pro RGB"         => "Бездротові гарнітури",
  "HyperX Cloud III"             => "Накладні",
  "SteelSeries Arctis Nova 7"    => "Бездротові гарнітури",
  "Xbox Wireless Controller"     => "Xbox",
  "Sony DualSense"               => "PlayStation",
  "8BitDo Ultimate C"            => "Для PC",
  "Samsung Odyssey G5 27\""      => "165 Гц",
  "LG UltraGear 27GN800"         => "144 Гц",
  "ASUS ROG Strix XG32VQR"       => "QHD",
  "DXRacer Formula Series"       => "Екошкіра",
  "HyperX Blast Gaming Chair"    => "З RGB",
  "Secretlab Titan Evo 2022"     => "Тканина",
  "Keychron K4"                  => "Механічні",
  "Razer Ornata Chroma"          => "Мембранні",
  "Logitech MX Master 3S"        => "Бездротові",
  "Afterglow AGU.1 Wireless"     => "Бездротові гарнітури",
  "Qcyber Dragon"                => "Ігрові",
  "Nintendo Switch Pro Controller" => "Для Switch",
  "Hori Super Famicom Controller" => "Для Switch",
  "Logitech PC Headset 960 USB"  => "Провідні гарнітури",
  "Sony PS4 Wireless Headset"    => "Бездротові гарнітури",
  "Gigabyte AORUS Gaming Chair"  => "Екошкіра"
}

products = [
  {
    name: "Keychron K8 Pro", brand: "Keychron", category: "Клавіатури",
    price: 4299, stock: 12, image: "keychron-k8-pro.jpg",
    description: "Бездротова механічна клавіатура формату TKL (87 клавіш) з hot-swap перемикачами, " \
                 "підсвіткою та підтримкою macOS і Windows. Підключається через Bluetooth 5.1, USB-C " \
                 "або 2,4 ГГц адаптер.",
    specs: {
      "Тип" => "Механічна, TKL (87 клавіш)",
      "Перемикачі" => "Gateron Brown, hot-swap",
      "Підключення" => "Bluetooth 5.1 / USB-C / 2,4 ГГц",
      "Підсвітка" => "Біла, 14 режимів",
      "Сумісність" => "Windows / macOS / Linux"
    }
  },
  {
    name: "Logitech G Pro TKL", brand: "Logitech", category: "Клавіатури",
    price: 3999, stock: 9, image: "logitech-g-pro-tkl.jpg",
    description: "Компактна ігрова клавіатура TKL з перемикачами GX Brown, металевим верхом і знімним " \
                 "кабелем USB-C. Без RGB — акцент на швидкості, точності та надійності.",
    specs: {
      "Тип" => "Механічна, TKL",
      "Перемикачі" => "Logitech GX Brown",
      "Підключення" => "USB-C (знімний кабель)",
      "Підсвітка" => "Біла",
      "Сумісність" => "Windows / macOS"
    }
  },
  {
    name: "Razer BlackWidow V4 X", brand: "Razer", category: "Клавіатури",
    price: 5499, stock: 7, image: "razer-blackwidow-v4-x.jpg",
    description: "Механічна клавіатура з перемикачами Razer Green, RGB-підсвіткою Chroma та шістьма " \
                 "макроклавішами. Металева основа та підставка для зап'ястя в комплекті.",
    specs: {
      "Тип" => "Механічна, full-size",
      "Перемикачі" => "Razer Green",
      "Підключення" => "USB-A",
      "Підсвітка" => "Razer Chroma RGB",
      "Додатково" => "6 макроклавіш, підставка для зап'ястя"
    }
  },
  {
    name: "Logitech G502 X Plus", brand: "Logitech", category: "Миші",
    price: 6499, stock: 8, image: "logitech-g502-x-plus.jpg",
    description: "Бездротова ігрова миша з сенсором HERO 25K, гібридними перемикачами LIGHTFORCE та " \
                 "RGB-підсвіткою. 13 програмованих кнопок і до 120 годин автономної роботи.",
    specs: {
      "Сенсор" => "HERO 25K, 25 600 DPI",
      "Підключення" => "Lightspeed 2,4 ГГц / USB-C",
      "Кнопки" => "13 програмованих",
      "Автономність" => "до 120 год",
      "Вага" => "106 г"
    }
  },
  {
    name: "Razer DeathAdder V2", brand: "Razer", category: "Миші",
    price: 2999, stock: 15, image: "razer-deathadder-v2.jpg",
    description: "Ергономічна миша з оптичним сенсором Focus+ 20K і оптичними перемикачами Razer. " \
                 "Легка конструкція та гнучкий кабель Speedflex.",
    specs: {
      "Сенсор" => "Razer Focus+ 20K, 20 000 DPI",
      "Підключення" => "USB-A",
      "Кнопки" => "8",
      "Вага" => "82 г",
      "Особливості" => "Оптичні перемикачі"
    }
  },
  {
    name: "SteelSeries Rival 3", brand: "SteelSeries", category: "Миші",
    price: 1799, stock: 20, image: "steelseries-rival-3.jpg",
    description: "Легка ігрова миша з сенсором TrueMove Core, роздільною RGB-підсвіткою та надійними " \
                 "перемикачами на 60 млн натискань.",
    specs: {
      "Сенсор" => "TrueMove Core, 8 500 DPI",
      "Підключення" => "USB-A",
      "Кнопки" => "6",
      "Вага" => "77 г",
      "Підсвітка" => "3 зони RGB"
    }
  },
  {
    name: "Corsair Void Pro RGB", brand: "Corsair", category: "Гарнітури",
    price: 3299, stock: 10, image: "corsair-void-pro-rgb.jpg",
    description: "Бездротова гарнітура з Dolby Headphone 7.1, мікрофоном із шумозаглушенням і RGB-підсвіткою. " \
                 "М'які амбушури розраховані на тривалі ігрові сесії.",
    specs: {
      "Тип" => "Накладні, закриті",
      "Підключення" => "USB wireless",
      "Звук" => "Dolby 7.1",
      "Мікрофон" => "Знімний, з шумозаглушенням",
      "Автономність" => "до 16 год"
    }
  },
  {
    name: "HyperX Cloud III", brand: "HyperX", category: "Гарнітури",
    price: 3799, stock: 14, image: "hyperx-cloud-iii.jpg",
    description: "Провідна гарнітура з 53-мм драйверами, пам'яттю форми та знімним мікрофоном. Сумісна з PC, " \
                 "PS5, Xbox і мобільними пристроями.",
    specs: {
      "Тип" => "Накладні, закриті",
      "Драйвери" => "53 мм",
      "Підключення" => "USB-C / 3,5 мм",
      "Мікрофон" => "Знімний",
      "Сумісність" => "PC / PS5 / Xbox / Switch"
    }
  },
  {
    name: "SteelSeries Arctis Nova 7", brand: "SteelSeries", category: "Гарнітури",
    price: 6299, stock: 6, image: "steelseries-arctis-nova-7.jpg",
    description: "Бездротова гарнітура з 360° Spatial Audio, двома способами підключення та часом роботи до " \
                 "38 годин. Мікрофон ClearCast Gen 2 із шумозаглушенням.",
    specs: {
      "Тип" => "Накладні, закриті",
      "Підключення" => "2,4 ГГц / Bluetooth",
      "Звук" => "360° Spatial Audio",
      "Мікрофон" => "ClearCast Gen 2",
      "Автономність" => "до 38 год"
    }
  },
  {
    name: "Xbox Wireless Controller", brand: "Microsoft", category: "Геймпади",
    price: 2499, stock: 18, image: "xbox-wireless-controller.jpg",
    description: "Бездротовий контролер Xbox Series X|S з гібридним D-pad, текстурованими рукоятками та " \
                 "підтримкою Bluetooth. Працює з Xbox, Windows, Android та iOS.",
    specs: {
      "Підключення" => "Xbox Wireless / Bluetooth / USB-C",
      "Сумісність" => "Xbox Series X|S, Xbox One, Windows, Android, iOS",
      "Живлення" => "2 батарейки AA",
      "Особливості" => "Гібридний D-pad, кнопка Share"
    }
  },
  {
    name: "Sony DualSense", brand: "Sony", category: "Геймпади",
    price: 2899, stock: 11, image: "sony-dualsense.jpg",
    description: "Контролер для PlayStation 5 з адаптивними тригерами, тактильним відгуком і вбудованим " \
                 "мікрофоном. Також працює з PC через USB або Bluetooth.",
    specs: {
      "Підключення" => "Bluetooth / USB-C",
      "Сумісність" => "PS5, Windows",
      "Живлення" => "Вбудований акумулятор",
      "Особливості" => "Адаптивні тригери, haptic feedback"
    }
  },
  {
    name: "8BitDo Ultimate C", brand: "8BitDo", category: "Геймпади",
    price: 1699, stock: 22, image: "8bitdo-ultimate-c.jpg",
    description: "Бездротовий контролер із зарядною підставкою, Hall Effect стіками та підтримкою Switch, " \
                 "Windows і Android. Компактний і зручний для щоденних ігор.",
    specs: {
      "Підключення" => "2,4 ГГц / Bluetooth / USB-C",
      "Сумісність" => "Switch, Windows, Android",
      "Стіки" => "Hall Effect",
      "Живлення" => "Вбудований акумулятор",
      "Додатково" => "Зарядна підставка"
    }
  },
  {
    name: "Samsung Odyssey G5 27\"", brand: "Samsung", category: "Монітори",
    price: 9999, stock: 5, image: "samsung-odyssey-g5.jpg",
    description: "27-дюймовий вигнутий ігровий монітор із роздільною здатністю QHD, частотою 165 Гц і " \
                 "підтримкою AMD FreeSync Premium. Матриця VA з часом відгуку 1 мс.",
    specs: {
      "Діагональ" => "27\"",
      "Роздільна здатність" => "2560×1440 (QHD)",
      "Частота" => "165 Гц",
      "Матриця" => "VA, 1 мс",
      "Роз'єми" => "HDMI 2.0, DisplayPort 1.4"
    }
  },
  {
    name: "LG UltraGear 27GN800", brand: "LG", category: "Монітори",
    price: 11999, stock: 4, image: "lg-ultragear-27gn800.jpg",
    description: "27-дюймовий IPS-монітор із QHD, частотою 144 Гц і Nano IPS. Підтримка NVIDIA G-Sync " \
                 "Compatible та AMD FreeSync, ергономічна підставка.",
    specs: {
      "Діагональ" => "27\"",
      "Роздільна здатність" => "2560×1440 (QHD)",
      "Частота" => "144 Гц",
      "Матриця" => "Nano IPS, 1 мс",
      "Синхронізація" => "G-Sync Compatible / FreeSync"
    }
  },
  {
    name: "ASUS ROG Strix XG32VQR", brand: "ASUS", category: "Монітори",
    price: 18999, stock: 3, image: "asus-rog-strix-xg32vqr.jpg",
    description: "31,5-дюймовий вигнутий монітор QHD з частотою 144 Гц, HDR400 і підсвіткою Aura Sync. " \
                 "Підходить для кіберспорту та занурювальних ігор.",
    specs: {
      "Діагональ" => "31,5\"",
      "Роздільна здатність" => "2560×1440 (QHD)",
      "Частота" => "144 Гц",
      "Матриця" => "VA, 4 мс",
      "Особливості" => "HDR400, Aura Sync"
    }
  },
  {
    name: "DXRacer Formula Series", brand: "DXRacer", category: "Крісла",
    price: 8999, stock: 6, image: "dxracer-formula.jpg",
    description: "Ігрове крісло з високою спинкою, регульованими підлокітниками та підтримкою попереку. " \
                 "Коліщатка 50 мм і газліфт класу 4.",
    specs: {
      "Матеріал" => "Екошкіра / дихаюча тканина",
      "Максимальне навантаження" => "120 кг",
      "Регулювання" => "Висота, підлокітники, нахил",
      "Коліщатка" => "50 мм",
      "Гарантія" => "24 міс"
    }
  },
  {
    name: "HyperX Blast Gaming Chair", brand: "HyperX", category: "Крісла",
    price: 10499, stock: 4, image: "hyperx-blast-chair.jpg",
    description: "Ергономічне ігрове крісло з RGB-підсвіткою, підтримкою попереку та шиї. Спинка " \
                 "регулюється до 155°, підлокітники м'які та регульовані.",
    specs: {
      "Матеріал" => "Екошкіра",
      "Максимальне навантаження" => "130 кг",
      "Регулювання" => "Висота, нахил до 155°, підлокітники",
      "Підсвітка" => "RGB",
      "Гарантія" => "24 міс"
    }
  },
  {
    name: "Secretlab Titan Evo 2022", brand: "Secretlab", category: "Крісла",
    price: 16999, stock: 3, image: "secretlab-titan-evo.jpg",
    description: "Преміальне ігрове крісло з підтримкою попереку, магнітними подушками та тканиною " \
                 "SoftWeave. Розмір R для зросту 170–190 см.",
    specs: {
      "Матеріал" => "SoftWeave Plus",
      "Розмір" => "Regular (R)",
      "Максимальне навантаження" => "130 кг",
      "Регулювання" => "4D підлокітники, нахил, поперек",
      "Гарантія" => "60 міс"
    }
  },
  {
    name: "Keychron K4", brand: "Keychron", category: "Клавіатури",
    price: 3599, stock: 10, image: "keychron-k4.jpg",
    description: "Компактна 96% механічна клавіатура на 100 клавіш із Bluetooth і USB-C. Hot-swap " \
                 "перемикачі, RGB-підсвітка та алюмінієва рамка.",
    specs: {
      "Тип" => "Механічна, 96%",
      "Клавіші" => "100, hot-swap",
      "Перемикачі" => "Gateron Brown",
      "Підключення" => "Bluetooth 5.1 / USB-C",
      "Підсвітка" => "RGB"
    }
  },
  {
    name: "Razer Ornata Chroma", brand: "Razer", category: "Клавіатури",
    price: 2799, stock: 13, image: "razer-ornata-chroma.jpg",
    description: "Гібридна клавіатура з м'якими механо-мембранними перемикачами та підсвіткою Razer " \
                 "Chroma. У комплекті зручна підставка для зап'ястя.",
    specs: {
      "Тип" => "Гібридна, full-size",
      "Перемикачі" => "Razer Mecha-Membrane",
      "Підключення" => "USB-A",
      "Підсвітка" => "Razer Chroma RGB",
      "Додатково" => "Підставка для зап'ястя"
    }
  },
  {
    name: "Logitech MX Master 3S", brand: "Logitech", category: "Миші",
    price: 4299, stock: 11, image: "logitech-mx-master-3s.jpg",
    images: ["logitech-mx-master-3s.jpg", "logitech-mx-master-3s-angle.jpg"],
    description: "Ергономічна бездротова миша з сенсором 8K DPI, тихими кліками QuietClick і " \
                 "підтримкою Logitech Flow. Працює практично на будь-якій поверхні.",
    specs: {
      "Сенсор" => "8 000 DPI",
      "Підключення" => "Bluetooth / Logitech Bolt / USB-C",
      "Кнопки" => "7",
      "Автономність" => "до 70 днів",
      "Особливості" => "Logitech Flow, тихі кліки"
    }
  },
  {
    name: "Afterglow AGU.1 Wireless", brand: "Afterglow", category: "Гарнітури",
    price: 2299, stock: 9, image: "afterglow-agu1.jpg",
    description: "Бездротова ігрова гарнітура для PC та консолей із 40-мм драйверами, знімним " \
                 "мікрофоном і RGB-підсвіткою. Легка та зручна для тривалих сесій.",
    specs: {
      "Тип" => "Накладні, закриті",
      "Драйвери" => "40 мм",
      "Підключення" => "2,4 ГГц / 3,5 мм",
      "Мікрофон" => "Знімний",
      "Сумісність" => "PC / Xbox / PlayStation"
    }
  },
  {
    name: "Qcyber Dragon", brand: "Qcyber", category: "Гарнітури",
    price: 1999, stock: 16, image: "qcyber-dragon.jpg",
    description: "Ігрова гарнітура з яскравим дизайном і об'ємним звуком. М'які амбушури та " \
                 "регульоване оголов'я.",
    specs: {
      "Тип" => "Накладні, закриті",
      "Підключення" => "USB / 3,5 мм",
      "Звук" => "Віртуальний 7.1",
      "Мікрофон" => "Вбудований",
      "Підсвітка" => "RGB"
    }
  },
  {
    name: "Nintendo Switch Pro Controller", brand: "Nintendo", category: "Геймпади",
    price: 2699, stock: 12, image: "nintendo-switch-pro.jpg",
    description: "Офіційний бездротовий геймпад для Nintendo Switch із HD-вібрацією, кнопками " \
                 "amiibo та підтримкою PC.",
    specs: {
      "Підключення" => "Bluetooth / USB-C",
      "Сумісність" => "Nintendo Switch, Windows",
      "Живлення" => "Вбудований акумулятор",
      "Особливості" => "HD-вібрація, підтримка amiibo"
    }
  },
  {
    name: "Hori Super Famicom Controller", brand: "Hori", category: "Геймпади",
    price: 1499, stock: 14, image: "hori-super-famicom.jpg",
    description: "Ліцензований геймпад у стилі класичного Super Famicom для Nintendo Switch. " \
                 "Підключається кабелем і працює без батарейок.",
    specs: {
      "Підключення" => "USB",
      "Сумісність" => "Nintendo Switch",
      "Живлення" => "Від консолі",
      "Особливості" => "Класичний дизайн, турбо-режим"
    }
  },
  {
    name: "Logitech PC Headset 960 USB", brand: "Logitech", category: "Гарнітури",
    price: 1299, stock: 20, image: "logitech-pc-headset-960.jpg",
    description: "Проста надійна гарнітура з USB-підключенням і регульованим мікрофоном. " \
                 "Підходить для дзвінків, навчання та ігор.",
    specs: {
      "Тип" => "Накладні",
      "Підключення" => "USB-A",
      "Мікрофон" => "Регульований",
      "Сумісність" => "Windows / macOS",
      "Додатково" => "Регулятор гучності на кабелі"
    }
  },
  {
    name: "Sony PS4 Wireless Headset", brand: "Sony", category: "Гарнітури",
    price: 2499, stock: 8, image: "ps4-headset.jpg",
    description: "Бездротова гарнітура для PlayStation 4 із віртуальним об'ємним звуком 7.1 і " \
                 "прихованим мікрофоном. Підходить і для PC.",
    specs: {
      "Тип" => "Накладні, закриті",
      "Підключення" => "USB wireless / 3,5 мм",
      "Звук" => "Віртуальний 7.1",
      "Мікрофон" => "Прихований",
      "Автономність" => "до 12 год"
    }
  },
  {
    name: "Gigabyte AORUS Gaming Chair", brand: "Gigabyte", category: "Крісла",
    price: 11999, stock: 5, image: "aorus-chair.jpg",
    description: "Ігрове крісло AORUS із екошкіри з високою спинкою, підтримкою попереку та " \
                 "4D-підлокітниками. Яскравий дизайн для геймерського сетапу.",
    specs: {
      "Матеріал" => "Екошкіра",
      "Максимальне навантаження" => "130 кг",
      "Регулювання" => "4D підлокітники, нахил",
      "Коліщатка" => "60 мм",
      "Гарантія" => "24 міс"
    }
  }
]

products.each do |data|
  product = Product.find_or_initialize_by(name: data[:name])
  product.assign_attributes(
    category: subcategories[product_subcategories[data[:name]]] || categories.fetch(data[:category]),
    brand: data[:brand],
    price: data[:price],
    stock: data[:stock],
    description: data[:description],
    specs: data[:specs]
  )
  product.save!

  Array(data[:images] || data[:image]).each do |file_name|
    next if product.images.blobs.exists?(filename: file_name)

    image_path = Rails.root.join("db", "seed_images", file_name)
    next unless File.exist?(image_path)

    File.open(image_path, "rb") do |io|
      product.images.attach(io: io, filename: file_name, content_type: "image/jpeg")
    end
  end
end

reviews = [
  [buyer,  "Keychron K8 Pro",             5, "Дуже приємний звук і якісна збірка. Hot-swap реально працює, замінив перемикачі за 10 хвилин."],
  [buyer,  "Logitech G502 X Plus",        5, "Ідеальна миша для великої руки. Бездротове з'єднання стабільне, батарея тримається довго."],
  [buyer,  "SteelSeries Arctis Nova 7",   5, "Звук чудовий, мікрофон чистий. Два режими підключення дуже зручні для PC і телефона."],
  [buyer,  "Sony DualSense",              4, "Брав для PC — працює через Steam без проблем. Адаптивні тригери в підтримуваних іграх це щось."],
  [olena,  "Samsung Odyssey G5 27\"",     4, "Класна картинка і плавність у шутерах. Вигнутий екран звикаєш швидко, підставка стійка."],
  [olena,  "DXRacer Formula Series",      5, "Зручно сидіти по 6–8 годин. Спинка добре підтримує поперек, матеріал не париться."],
  [olena,  "HyperX Cloud III",            4, "Мікрофон чіткий, звук збалансований. Трохи тисне на окуляри, але загалом дуже добре."],
  [andrii, "Razer BlackWidow V4 X",       4, "Клавіші приємні, RGB яскраве. Софт Razer іноді глючить, але сама клавіатура супер."],
  [andrii, "Razer DeathAdder V2",         5, "Класика для великої руки. Легка, точна, кліки швидкі. За свою ціну — найкращий вибір."],
  [andrii, "Xbox Wireless Controller",    5, "Ідеально для PC і Xbox. Тримається впевнено, Bluetooth без затримок, батарейки вистачає надовго."],
  [andrii, "Secretlab Titan Evo 2022",    5, "Дорого, але того варте. Поперек і подушки на магнітах — топ. Зібралося за 20 хвилин."],
  [sofia,  "LG UltraGear 27GN800",        4, "IPS-матриця дуже гарна, кольори соковиті. 144 Гц помітно одразу, ніжок регулюється зручно."],
  [sofia,  "HyperX Blast Gaming Chair",   4, "Крісло зручне, підсвітка виглядає ефектно. Сподобалося, що спинка розкладається майже горизонтально."],
  [sofia,  "8BitDo Ultimate C",           5, "За свої гроші — просто знахідка. Hall Effect стіки не дрейфують, підставка для зарядки зручна."],
  [dmytro, "Corsair Void Pro RGB",        4, "Звук об'ємний, мікрофон добре відсікає шум. Амбушури м'які, але літнім часом трохи теплі."],
  [dmytro, "SteelSeries Rival 3",         4, "Легка і точна миша. Для CS2 і Valorant вистачає з головою, софт простий."],
  [dmytro, "ASUS ROG Strix XG32VQR",      5, "Великий, яскравий і швидкий монітор. HDR додає атмосфери, підсвітка Aura Sync синхронізується з іншими пристроями."],
  [dmytro, "Logitech G Pro TKL",          5, "Компактна, надійна і без зайвого. Перемикачі GX Brown приємні і для ігор, і для набору тексту."],
  [buyer,  "Keychron K4",                 4, "Чудова компактна клавіатура: 96% формат економить місце, а hot-swap дозволяє міняти перемикачі."],
  [buyer,  "Logitech MX Master 3S",       5, "Бра для роботи й ігор одночасно. Тиші кліки приємні, колесо швидко гортає довгі сторінки."],
  [olena,  "Afterglow AGU.1 Wireless",    4, "Легка гарнітура, мікрофон знімається. Підключила до PC і консолі — працює без налаштувань."],
  [andrii, "Nintendo Switch Pro Controller", 5, "Оригінальний геймпад: зручно лежить у руках, HD-вібрація і підтримка amiibo. На PC теж працює."],
  [dmytro, "Gigabyte AORUS Gaming Chair", 4, "Хороша збірка і зручні 4D-підлокітники. Виглядає ефектно у сетапі з підсвіткою."]
]

reviews.each do |user, product_name, rating, body|
  product = Product.find_by!(name: product_name)
  Review.find_or_create_by!(user: user, product: product) do |review|
    review.rating = rating
    review.body = body
    review.visible = true
  end
end

if Order.count.zero?
  create_order = lambda do |user, status, delivery, payment, address, items|
    order = user.orders.build(
      status: status,
      delivery_method: delivery,
      payment_method: payment,
      delivery_address: address
    )
    total = 0
    items.each do |product_name, quantity|
      product = Product.find_by!(name: product_name)
      order.order_items.build(product: product, product_name: product.name,
                              quantity: quantity, unit_price: product.price)
      total += product.price * quantity
    end
    order.total = total
    order.save!
  end

  create_order.call(buyer, "виконане", "кур'єр", "онлайн", "Київ, вул. Хрещатик, 22",
                    [["Keychron K8 Pro", 1], ["SteelSeries Rival 3", 1]])
  create_order.call(andrii, "відправлене", "відділення", "післяплата", "Львів, відділення №12",
                    [["Razer DeathAdder V2", 1], ["Xbox Wireless Controller", 2]])
  create_order.call(olena, "нове", "самовивіз", "онлайн", nil,
                    [["Samsung Odyssey G5 27\"", 1]])
end

[
  ["olena@example.com", "Питання щодо доставки", "Добрий день! Чи можна забрати замовлення у суботу?"],
  ["dmytro@example.com", "Гарантія на монітор", "Цікавить гарантійний строк на ASUS ROG Strix XG32VQR."]
].each do |email, subject, body|
  ContactMessage.find_or_create_by!(email: email, subject: subject) do |message|
    message.name = User.find_by(email: email)&.name || "Гість"
    message.body = body
    message.processed = false
  end
end

puts "Користувачів: #{User.count}, категорій: #{Category.count} (підкатегорій: #{Category.where.not(parent_id: nil).count}), товарів: #{Product.count}"
puts "Відгуків: #{Review.count}, замовлень: #{Order.count}, звернень: #{ContactMessage.count}"
puts "Фото товарів: #{ActiveStorage::Attachment.where(name: 'images').count}"
puts "Адмін: admin@gamezone.local / gamezone123"
puts "Покупець: buyer@gamezone.local / gamezone123"
puts "Seed готово."
