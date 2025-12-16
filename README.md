# Омский теннис Presale - Tournament Showcase

Демонстрационный проект для показа функционала турниров.

## Запуск

### iOS
```bash
fvm flutter run
```

### Android
```bash
# Для запуска на подключенном устройстве/эмуляторе
fvm flutter run

# Для сборки APK (debug)
fvm flutter build apk --debug

# Для сборки APK (release)
fvm flutter build apk --release

# Для сборки App Bundle (для Google Play)
fvm flutter build appbundle --release
```

## Требования

- Flutter 3.24.4 (управляется через FVM)
- Android SDK 35+ (для Android)
- Xcode (для iOS)

## Настройка Android

Проект настроен с:
- Application ID: `com.omsktennis.omsk_tennis_presale`
- Min SDK: 21 (для поддержки уведомлений)
- Разрешения для локальных уведомлений настроены (Android и iOS)

