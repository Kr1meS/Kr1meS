# Marzban iOS Dashboard

<div align="center">

  **Современное iOS-приложение для управления Marzban VPN панелью**

  [![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org)
  [![iOS](https://img.shields.io/badge/iOS-15.0+-blue.svg)](https://www.apple.com/ios/)
  [![SwiftUI](https://img.shields.io/badge/SwiftUI-3.0-green.svg)](https://developer.apple.com/xcode/swiftui/)
  [![License](https://img.shields.io/badge/License-MIT-purple.svg)](LICENSE)

</div>

## Описание

Marzban iOS Dashboard - это элегантное и функциональное приложение для iOS, созданное для управления [Marzban](https://github.com/Gozargah/Marzban) VPN панелью. Приложение предлагает два режима работы:

- **Клиентский режим**: Простое подключение VPN и мониторинг использования трафика
- **Админский режим**: Полное управление пользователями, конфигурациями и мониторинг системы

### Основные возможности

- Liquid Glass дизайн (glassmorphism стиль)
- Аутентификация с безопасным хранением в Keychain
- Управление пользователями (создание, редактирование, удаление)
- Мониторинг системных ресурсов сервера
- Статистика использования трафика
- VPN подключение (базовая реализация)
- Темная тема с анимированным градиентным фоном
- Haptic feedback для улучшенного UX

## Скриншоты

> Скриншоты будут добавлены после компиляции приложения

## Требования

- iOS 15.0+
- Xcode 14.0+
- Swift 5.9+
- Развернутый Marzban сервер с доступным API

## Установка

### 1. Клонирование репозитория

\`\`\`bash
git clone https://github.com/Kr1meS/marzban-ios-dashboard.git
cd marzban-ios-dashboard
\`\`\`

### 2. Открытие в Xcode

Так как это Swift Package структура, вам нужно создать Xcode проект:

1. Откройте Xcode
2. File → New → Project
3. Выберите "iOS" → "App"
4. Назовите проект "MarzbanApp"
5. Выберите:
   - Interface: SwiftUI
   - Language: Swift
   - Minimum Deployment: iOS 15.0

6. Скопируйте все файлы из папки `MarzbanApp/` в созданный проект

### 3. Конфигурация проекта

#### Info.plist

Добавьте следующие ключи в Info.plist:

\`\`\`xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
<key>UIUserInterfaceStyle</key>
<string>Dark</string>
\`\`\`

#### Capabilities (опционально для VPN)

Для полной функциональности VPN:

1. Signing & Capabilities → + Capability
2. Добавьте "Personal VPN"
3. Добавьте "Network Extensions"

**Примечание**: VPN функционал в текущей версии реализован как заглушка. Для полноценной работы требуется:
- Платный Apple Developer Account
- Настройка VPN профилей
- Интеграция VPN протоколов (WireGuard, V2Ray, etc.)

## Архитектура

Проект использует MVVM (Model-View-ViewModel) архитектуру:

\`\`\`
MarzbanApp/
├── App/                    # Точка входа приложения
│   ├── MarzbanApp.swift   # @main
│   ├── ContentView.swift  # Root view
│   └── AppState.swift     # Глобальное состояние
├── Core/                   # Базовая функциональность
│   ├── Networking/        # API клиент
│   ├── Storage/           # Keychain, UserDefaults
│   └── VPN/               # VPN менеджер
├── Models/                # Модели данных
│   ├── User.swift
│   ├── AuthToken.swift
│   └── SystemStats.swift
├── ViewModels/            # Бизнес-логика
│   ├── AuthViewModel.swift
│   └── AdminViewModel.swift
├── Views/                 # UI компоненты
│   ├── Auth/             # Экраны аутентификации
│   ├── Client/           # Клиентский режим
│   ├── Admin/            # Админский режим
│   └── Components/       # Переиспользуемые UI
└── Resources/            # Ресурсы (Assets, Fonts)
\`\`\`

## Использование

### Первый запуск

1. Запустите приложение
2. Введите данные вашего Marzban сервера:
   - **Server URL**: `https://your-marzban-server.com`
   - **Username**: Ваш админ логин
   - **Password**: Ваш админ пароль
3. Нажмите "Login"

### Клиентский режим

- Просмотр статистики использования трафика
- Подключение/отключение VPN
- Мониторинг статуса подписки
- Просмотр скорости загрузки/выгрузки

### Админский режим

- Создание новых пользователей
- Редактирование существующих пользователей
- Удаление пользователей
- Мониторинг системных ресурсов (CPU, RAM, Network)
- Просмотр всех пользователей и их статистики

### Переключение между режимами

Нажмите на меню (три точки) в правом верхнем углу → "Client Mode" или "Admin Mode"

## API Endpoints

Приложение использует следующие Marzban API endpoints:

| Endpoint | Метод | Описание |
|----------|-------|----------|
| `/api/admin/token` | POST | Аутентификация |
| `/api/user/me` | GET | Текущий пользователь |
| `/api/users` | GET | Список пользователей |
| `/api/user/{username}` | GET | Данные пользователя |
| `/api/user` | POST | Создать пользователя |
| `/api/user/{username}` | PUT | Обновить пользователя |
| `/api/user/{username}` | DELETE | Удалить пользователя |
| `/api/system` | GET | Системная статистика |

## Roadmap

Подробный план разработки доступен в [ROADMAP.md](ROADMAP.md)

### Version 0.1 - Foundation ✅
- [x] Структура проекта
- [x] MVVM архитектура
- [x] API клиент
- [x] Liquid Glass UI компоненты

### Version 0.2 - Authentication ✅
- [x] Экран входа
- [x] Keychain интеграция
- [x] Автологин

### Version 0.3 - Client Mode ✅
- [x] Dashboard клиента
- [x] VPN connection UI
- [x] Статистика трафика

### Version 0.4 - Admin Mode ✅
- [x] Admin dashboard
- [x] Список пользователей
- [x] Создание/редактирование/удаление пользователей

### Version 0.5 - Planned
- [ ] Реальная VPN интеграция
- [ ] Push уведомления
- [ ] Графики статистики
- [ ] Экспорт данных

## Известные ограничения

1. **VPN функционал**: Текущая реализация VPN - это заглушка. Для полноценной работы требуется:
   - Интеграция с NetworkExtension
   - Парсинг конфигураций (VMess, VLESS, Trojan, etc.)
   - Платный Apple Developer Account

2. **Тестирование**: Приложение требует реальный Marzban сервер для тестирования

3. **Локализация**: Пока поддерживается только английский язык (русский в планах)

## Вклад в проект

Вклад приветствуется! Пожалуйста:

1. Fork проект
2. Создайте feature branch (`git checkout -b feature/amazing-feature`)
3. Commit изменения (`git commit -m 'Add amazing feature'`)
4. Push в branch (`git push origin feature/amazing-feature`)
5. Откройте Pull Request

## Безопасность

- Все токены хранятся в iOS Keychain
- HTTPS обязателен для production
- Пароли никогда не сохраняются в открытом виде
- Биометрическая аутентификация (планируется в v0.5)

## Лицензия

Этот проект распространяется под лицензией MIT. См. файл [LICENSE](LICENSE) для подробностей.

## Связь

- GitHub: [@Kr1meS](https://github.com/Kr1meS)
- Issues: [GitHub Issues](https://github.com/Kr1meS/marzban-ios-dashboard/issues)

## Благодарности

- [Marzban](https://github.com/Gozargah/Marzban) - Отличная VPN панель управления
- Apple для SwiftUI и великолепных инструментов разработки
- Сообщество iOS разработчиков

---

**Сделано с ❤️ для Marzban сообщества**
