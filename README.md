# Лабораторна робота 3-5. Верстка інтерфейсу за макетом у Flutter. Розробка багатоекранного застосунку «Кав'ярня «Зерно»»

**Виконав:** Шипкін Д. А., група ІПЗ-42  
**Назва проєкту:** `coffee_shypkin`  
**Рівень виконання:** середній, достатній, високий (усі рівні)  
**SDK:** Flutter 3.50.1 (stable), Dart 3.14.0, пакет `material_ui` (`package:material_ui/material_ui.dart`)

## Опис застосунку

Багатоекранний мобільний застосунок меню кав'ярні **«Кав'ярня «Зерно»»** із кошиком замовлень та оформленням покупки. Реалізовано всі вимоги трьох рівнів складності:

- **Середній рівень:** налаштування середовища (Git, Flutter SDK, Android SDK, Android Studio, емулятор `Pixel_API_36`), підключення `material_ui`, екран «Меню» з блоком привітання та сіткою карток товарів, екран «Деталі товару» з передаванням товару через конструктор та навігацією (`Navigator.push` / `Navigator.pop`).
- **Достатній рівень:** вибір кількості товару (`StatefulWidget`, `setState`), додавання до кошика з повідомленням `SnackBar`, екран «Кошик» (`ListView.builder`, видалення свайпом `Dismissible`, підсумкова сума `RichText`), фільтр категорій (`Wrap`, `ChoiceChip`), лічильник товарів у `AppBar` (`Badge`), тема застосунку (`ThemeData`, `ColorScheme.fromSeed(#6D4C41)`), спільна анімація `Hero`.
- **Високий рівень:** екран «Оформлення замовлення» (`Form`, `TextFormField` із валідацією імені та телефону `+380XXXXXXXXX`, перемикач доставки `SwitchListTile`, анімоване повідомлення `AnimatedContainer`), адаптивна сітка (`MediaQuery`: 2 стовпці у портретній орієнтації, 3 — в альбомній при ширині `> 600 dp`), власні зображення товарів (`assets/images/`, `Image.asset`), семантичні описи (`Semantics`, `tooltip`), дослідження дерева віджетів у Flutter Inspector.

## Структура проєкту

```text
coffee_shypkin/
├── assets/
│   └── images/
│       ├── americano.png
│       ├── cappuccino.png
│       ├── cheesecake.png
│       ├── croissant.png
│       ├── latte.png
│       └── tea.png
├── lib/
│   ├── main.dart
│   ├── cart.dart
│   ├── models/
│   │   └── product.dart
│   └── screens/
│       ├── menu_screen.dart
│       ├── details_screen.dart
│       ├── cart_screen.dart
│       └── checkout_screen.dart
├── screenshots/
│   ├── 01_flutter_doctor.png
│   ├── ...
│   └── 12_flutter_inspector.png
├── test/
│   └── widget_test.dart
├── pubspec.yaml
└── README.md
```

## Дерева віджетів екранів

### 1. Екран «Меню» (`MenuScreen`) та картка `ProductCard`

```text
Scaffold
├── appBar: AppBar
│   ├── title: Text("Кав'ярня «Зерно»")
│   └── actions: [IconButton(tooltip: "Кошик") -> Badge -> Icon(shopping_cart)]
└── body: Column
    ├── Container (блок привітання, primaryContainer, radius 12)
    │   └── Column
    │       ├── Text("Доброго дня!", style: titleLarge)
    │       ├── SizedBox(height: 4)
    │       └── Text("Виконав: Шипкін Д. А., гр. ІПЗ-42")
    ├── Padding -> Wrap -> ChoiceChip × 4 ("Усі", "Кава", "Десерти", "Напої")
    └── Expanded -> GridView.builder (2 або 3 стовпці за MediaQuery)
        └── ProductCard × N
            └── Semantics(button: true)
                └── GestureDetector
                    └── Card(radius: 12)
                        └── Column
                            ├── Expanded -> Hero(tag: "product-${id}") -> Container -> Image.asset
                            └── Padding -> Column
                                ├── Text(name, 16 sp)
                                ├── SizedBox(height: 4)
                                └── Text("${price} грн", 16 sp bold)
```

### 2. Екран «Деталі товару» (`DetailsScreen`)

```text
Scaffold
├── appBar: AppBar(title: Text(product.name))
└── body: ListView(padding: 16)
    ├── Hero(tag: "product-${id}") -> Container(height: 220, radius: 12) -> Image.asset
    ├── SizedBox(height: 16)
    ├── Text(product.name, style: headlineSmall)
    ├── SizedBox(height: 8)
    ├── RichText("Ціна: " + "${product.price} грн" bold)
    ├── SizedBox(height: 12)
    ├── Text(product.description, 16 sp)
    ├── SizedBox(height: 24)
    ├── Row(spaceBetween)
    │   ├── Text("Кількість", 16 sp)
    │   └── Row
    │       ├── IconButton.outlined(Icons.remove, tooltip)
    │       ├── Padding -> Text("$_quantity", 20 sp)
    │       └── IconButton.outlined(Icons.add, tooltip)
    ├── SizedBox(height: 24)
    └── ElevatedButton.icon(Icons.add_shopping_cart, "Додати за ${sum} грн")
```

### 3. Екран «Кошик» (`CartScreen`)

```text
Scaffold
├── appBar: AppBar(title: Text("Кошик"))
├── body: (cart.items.isEmpty)
│   ? Center -> Text("Кошик порожній")
│   : ListView.builder(padding: 16)
│       └── Dismissible(key: ValueKey(id), direction: endToStart)
│           ├── background: Container(red.shade100) -> Icon(Icons.delete)
│           └── child: Card -> ListTile
│               ├── leading: CircleAvatar -> ClipOval -> Image.asset
│               ├── title: Text(product.name)
│               ├── subtitle: Text("${quantity} × ${price} грн")
│               └── trailing: Text("${sum} грн", bold)
└── bottomNavigationBar: SafeArea -> Padding(16) -> Row
    ├── Expanded -> RichText("Разом: " + "${cart.total} грн" bold)
    └── ElevatedButton("Оформити")
```

### 4. Екран «Оформлення замовлення» (`CheckoutScreen`)

```text
Scaffold
├── appBar: AppBar(title: Text("Оформлення"))
└── body: Form(key: _formKey)
    └── ListView(padding: 16)
        ├── TextFormField(label: "Ім'я", validator: не порожнє)
        ├── SizedBox(height: 16)
        ├── TextFormField(label: "Телефон", hint: "+380XXXXXXXXX", validator: RegExp)
        ├── SwitchListTile(title: "Доставка")
        ├── SizedBox(height: 8)
        ├── ElevatedButton("Підтвердити · ${cart.total} грн")
        ├── SizedBox(height: 24)
        └── AnimatedContainer(height: _done ? 64 : 0, duration: 400ms, green.shade100)
            └── Text("Замовлення прийнято!", 18 sp)
```

## Джерела зображень

Усі зображення товарів у каталозі `assets/images/` (`cappuccino.png`, `latte.png`, `americano.png`, `croissant.png`, `cheesecake.png`, `tea.png`) є оригінальними студійними ілюстраціями, згенерованими спеціально для цієї навчальної роботи за допомогою Google Gemini Image Generation (вільне використання у навчальному проєкті без обмежень авторських прав третіх осіб).

## Скріншоти

1. Результат `flutter doctor` із позначками ✓ для Flutter, Android toolchain та налаштуванням Android Studio (`android-studio-dir`) і емулятора `Pixel_API_36`  
*(Примітка: у Flutter 3.50.1 окремий валідатор Android Studio вилучено з `flutter doctor`, його шлях підтверджується через `flutter config --list` та JDK у `Android toolchain`.)*  
![Результат flutter doctor](screenshots/01_flutter_doctor.png)

2. Вікно Android Studio з відкритим проєктом `coffee_shypkin` і запущеним емулятором `Pixel_API_36`  
![Android Studio та емулятор](screenshots/02_android_studio.png)

3. Екран «Меню» з блоком «Виконав: Шипкін Д. А., гр. ІПЗ-42» та власними зображеннями товарів  
![Екран Меню](screenshots/03_menu.png)

4. Екран «Деталі товару» (Капучино, обрано кількість 2, автоматично перерахована сума на кнопці — 130 грн)  
![Екран Деталі товару](screenshots/04_details.png)

5. Екран «Меню» після додавання товару: видно повідомлення `SnackBar` («Капучино × 2 додано до кошика») і лічильник `2` на іконці кошика (`Badge`)  
![Екран Меню після додавання товару](screenshots/05_menu_added.png)

6. Екран «Меню» з вибраним фільтром категорії «Десерти» (`ChoiceChip`)  
![Екран Меню з фільтром категорії](screenshots/06_menu_filter.png)

7. Екран «Кошик» із трьома різними товарами (Капучино × 2, Круасан × 1, Чізкейк × 1) і загальною сумою 275 грн  
![Екран Кошик](screenshots/07_cart.png)

8. Екран «Кошик» після видалення позиції «Чізкейк» свайпом ліворуч (`Dismissible`) — сума перерахована до 185 грн  
![Екран Кошик після видалення свайпом](screenshots/08_cart_dismissed.png)

9. Екран «Оформлення замовлення» — форма з повідомленнями про помилки валідації порожніх полів («Введіть ім'я», «Формат: +380XXXXXXXXX»)  
![Форма оформлення з помилками валідації](screenshots/09_checkout_validation.png)

10. Екран «Оформлення замовлення» — успішне підтвердження з увімкненою доставкою та анімованим повідомленням «Замовлення прийнято!» (`AnimatedContainer`)  
![Успішне оформлення замовлення](screenshots/10_checkout_success.png)

11. Екран «Меню» в альбомній орієнтації (адаптивна сітка у 3 стовпці за `MediaQuery`) з власними зображеннями товарів  
![Екран Меню в альбомній орієнтації](screenshots/11_menu_landscape.png)

12. Панель Flutter Inspector із деревом віджетів екрана «Меню» та вибраним віджетом `ProductCard`  
![Flutter Inspector дерево віджетів](screenshots/12_flutter_inspector.png)
