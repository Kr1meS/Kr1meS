# Руководство по настройке Marzban iOS Dashboard

Это пошаговое руководство поможет вам настроить и запустить iOS приложение Marzban Dashboard.

## Требования

- macOS (для Xcode)
- Xcode 14.0 или новее
- Apple ID (бесплатный аккаунт для тестирования на симуляторе)
- Платный Apple Developer Account (только для VPN функций и реальных устройств)

## Шаг 1: Создание Xcode проекта

1. Откройте Xcode
2. Выберите **File → New → Project**
3. Выберите **iOS → App**
4. Настройте проект:
   - **Product Name**: `MarzbanApp`
   - **Team**: Выберите ваш Apple ID
   - **Organization Identifier**: `com.yourname` (или любой другой)
   - **Bundle Identifier**: `com.yourname.MarzbanApp`
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Storage**: None
   - **Include Tests**: Можете оставить галочки
5. Сохраните проект в любую папку

## Шаг 2: Копирование файлов

После клонирования репозитория:

```bash
# Перейдите в папку проекта Xcode, который вы создали
cd /path/to/your/MarzbanApp

# Удалите стандартные файлы, которые Xcode создал
rm -rf MarzbanApp/*

# Скопируйте все файлы из репозитория
cp -r /path/to/cloned/repo/MarzbanApp/* MarzbanApp/
```

## Шаг 3: Структура файлов в Xcode

Откройте проект в Xcode и убедитесь, что структура папок выглядит так:

```
MarzbanApp/
├── App/
│   ├── MarzbanApp.swift
│   ├── ContentView.swift
│   └── AppState.swift
├── Core/
│   ├── Networking/
│   │   └── MarzbanAPI.swift
│   ├── Storage/
│   │   └── KeychainManager.swift
│   └── VPN/
│       └── VPNManager.swift
├── Models/
│   ├── User.swift
│   ├── AuthToken.swift
│   └── SystemStats.swift
├── ViewModels/
│   ├── AuthViewModel.swift
│   └── AdminViewModel.swift
├── Views/
│   ├── Auth/
│   │   └── LoginView.swift
│   ├── Client/
│   │   └── ClientDashboardView.swift
│   ├── Admin/
│   │   ├── AdminDashboardView.swift
│   │   ├── UserDetailView.swift
│   │   └── CreateUserView.swift
│   └── Components/
│       ├── AnimatedGradientBackground.swift
│       ├── GlassCard.swift
│       ├── GlassButton.swift
│       └── GlassTextField.swift
└── Resources/
```

Если структура отличается:
1. В Xcode, правой кнопкой мыши по папке `MarzbanApp`
2. Выберите **Add Files to "MarzbanApp"...**
3. Выберите все папки и файлы из репозитория
4. Убедитесь, что галочка **Copy items if needed** установлена
5. Нажмите **Add**

## Шаг 4: Настройка Info.plist

1. В Xcode откройте **Info.plist** (в папке MarzbanApp)
2. Если файла нет, скопируйте его из репозитория
3. Убедитесь, что следующие ключи присутствуют:

```xml
<key>UIUserInterfaceStyle</key>
<string>Dark</string>

<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <false/>
    <key>NSAllowsLocalNetworking</key>
    <true/>
</dict>
```

## Шаг 5: Настройка Target

1. Выберите проект в навигаторе (синяя иконка в верху)
2. Во вкладке **General**:
   - **Display Name**: `Marzban`
   - **Bundle Identifier**: убедитесь что уникальный
   - **Version**: `0.1.0`
   - **Build**: `1`
   - **Minimum Deployments**: `iOS 15.0`
   - **Supported Destinations**: iPhone, iPad

3. Во вкладке **Signing & Capabilities**:
   - **Team**: Выберите ваш Apple ID
   - **Signing Certificate**: Автоматически
   - Убедитесь что **Automatically manage signing** включен

## Шаг 6: Сборка проекта

1. Выберите симулятор: **iPhone 14 Pro** (или любой iOS 15+)
2. Нажмите **⌘ + B** для сборки
3. Исправьте возможные ошибки:

### Возможные ошибки при сборке:

#### Ошибка: "Missing imports"
- Убедитесь что все файлы добавлены в Target
- Правой кнопкой по файлу → **Target Membership** → поставьте галочку

#### Ошибка: "Cannot find type in scope"
- Все модели должны быть в Target
- Проверьте что структура соответствует описанной выше

## Шаг 7: Запуск приложения

1. Нажмите **⌘ + R** или кнопку **Play**
2. Приложение запустится в симуляторе
3. Вы увидите экран входа с Liquid Glass дизайном

## Шаг 8: Подключение к Marzban серверу

### Подготовка сервера

Убедитесь что ваш Marzban сервер:
1. Доступен по HTTPS (или HTTP для тестирования)
2. API доступен по адресу: `https://your-server.com/api`
3. У вас есть админские credentials

### Настройка в приложении

1. Введите **Server URL**: `https://your-marzban-server.com`
   - НЕ добавляйте `/api` в конце
   - Пример: `https://marzban.example.com`

2. Введите **Username**: ваш админ логин
3. Введите **Password**: ваш админ пароль
4. Нажмите **Login**

### Для локального тестирования

Если сервер на localhost:

1. В Info.plist измените:
```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>  <!-- Изменить на true -->
</dict>
```

2. Используйте IP вашего компьютера вместо localhost:
   - Найдите IP: **System Preferences → Network**
   - Пример: `http://192.168.1.100:8000`

## Шаг 9: Тестирование функций

### Клиентский режим:
1. После входа вы увидите Dashboard клиента
2. Проверьте статистику трафика
3. Попробуйте кнопку Connect (VPN пока симуляция)

### Админский режим:
1. Нажмите меню (три точки) → **Admin Mode**
2. Просмотрите список пользователей
3. Создайте тестового пользователя
4. Просмотрите детали пользователя

## Шаг 10: Сборка на реальном устройстве

### Требования:
- iPhone с iOS 15+
- Lightning/USB-C кабель
- Доверенный компьютер в настройках iPhone

### Процесс:
1. Подключите iPhone к Mac
2. Выберите устройство вместо симулятора
3. При первой сборке:
   - Xcode попросит зарегистрировать устройство
   - Согласитесь
4. Нажмите **⌘ + R**
5. На iPhone:
   - **Settings → General → VPN & Device Management**
   - Доверьте вашему Apple ID
6. Запустите приложение

## Проблемы и решения

### Проблема: "Failed to register bundle identifier"
**Решение**: Измените Bundle Identifier на уникальный (добавьте цифры или свои инициалы)

### Проблема: "Signing certificate not found"
**Решение**:
1. Xcode → Preferences → Accounts
2. Добавьте ваш Apple ID
3. Нажмите **Manage Certificates → + → iOS Development**

### Проблема: "Unable to install app"
**Решение**:
1. Удалите приложение с устройства
2. Очистите build: **Product → Clean Build Folder** (⇧⌘K)
3. Пересоберите

### Проблема: API не отвечает
**Решение**:
1. Проверьте доступность сервера в браузере
2. Проверьте что используется правильный протокол (http/https)
3. Проверьте firewall на сервере
4. Для локального сервера - используйте IP вместо localhost

### Проблема: VPN не подключается
**Решение**:
Это нормально! Текущая версия использует симуляцию VPN. Для реальной работы нужно:
1. Платный Apple Developer Account
2. Добавить **Personal VPN** capability
3. Реализовать NetworkExtension

## Следующие шаги

1. Протестируйте все функции приложения
2. Настройте ваш Marzban сервер
3. Изучите код для понимания работы
4. Начните кастомизацию под свои нужды
5. Изучите ROADMAP.md для планов развития

## Полезные ссылки

- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [Marzban Documentation](https://github.com/Gozargah/Marzban)
- [iOS App Distribution Guide](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases)

## Поддержка

Если у вас возникли проблемы:
1. Проверьте Issues в репозитории
2. Создайте новый Issue с подробным описанием
3. Приложите скриншоты ошибок из Xcode

---

Удачи в разработке! 🚀
