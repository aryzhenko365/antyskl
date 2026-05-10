# Антисклерозник (Pascal) — офлайн довідник

Це маленький **офлайн** довідник-конспект з базових тем Паскалю. Проєкт зроблено на **FreePascal/Lazarus (LCL)**, тому він збирається і працює на **Windows** та **macOS**.

Головне: **контент вшитий у програму**, тому для запуску користувачу не потрібні додаткові файли поруч з `.exe/.app`. (Опціонально програма підхопить `assets/content.txt`, якщо ви хочете легко оновлювати текст без перекомпіляції.)

## Вимоги

- Lazarus IDE (включає FreePascal) **або** встановлений `lazbuild`.

## Запуск у Lazarus

1. Відкрийте файл `Antiskleroznik.lpi` у Lazarus.
2. Натисніть **Run** або **Build**.

## Збірка з консолі

### macOS / Linux

```bash
cd antiscleroznik
./build.sh
```

### Windows

Запустіть `build.bat` (потрібен `lazbuild` у PATH).

## macOS: зробити `.app` для запуску подвійним кліком

```bash
cd antiscleroznik
chmod +x package_macos_app.sh
./package_macos_app.sh
chmod +x make_dist_mac.sh
./make_dist_mac.sh
```

Отримаєте `dist/macOS/Antiskleroznik.app`.

## Як зробити, щоб “відкривалось на будь-якому ПК”

- **Для Windows**: зберіть `Antiskleroznik.exe` і поширюйте його (як правило, він запускається без встановлення).
- **Для macOS**: зберіть застосунок під macOS (Lazarus створить `.app` при відповідних налаштуваннях) і поширюйте підписаний/нотаризований білд за потреби.

## Папки видачі для “чайників”

- `dist/macOS/Antiskleroznik.app`
- `dist/Windows/Antiskleroznik.exe`

