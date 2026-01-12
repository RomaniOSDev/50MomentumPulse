# Настройка Widget Extension

## Шаги для добавления виджетов в проект:

1. **Создать Widget Extension в Xcode:**
   - File → New → Target
   - Выбрать "Widget Extension"
   - Назвать: `MomentumPulseWidgets`
   - Убедиться, что включен "Include Configuration Intent" (опционально)

2. **Добавить файлы виджетов в Extension:**
   - Скопировать все файлы из папки `50MomentumPulse/Widgets/` в Widget Extension target
   - Скопировать `50MomentumPulse/Models/WidgetData.swift` в Widget Extension target
   - **ВАЖНО:** Добавить `50MomentumPulse/Extensions/Color+MP.swift` в оба targets (основное приложение И Widget Extension)
     - Выбрать файл в Project Navigator
     - В File Inspector (правая панель) отметить оба targets в разделе "Target Membership"
   - **КРИТИЧЕСКИ ВАЖНО:** 
     - Убедиться, что файлы из папки `Widgets/` добавлены ТОЛЬКО в Widget Extension target
     - НЕ добавлять файлы виджетов в основной app target (это вызовет конфликт @main)
     - В файле `MomentumPulseWidgets.swift` раскомментировать строку `@main` (убрать `//` перед `@main`)

3. **Настроить App Group для обмена данными:**
   - В Xcode: Project → Signing & Capabilities
   - Добавить App Group для основного приложения: `group.com.momentumpulse.shared`
   - Добавить тот же App Group для Widget Extension
   - Убедиться, что App Group совпадает в `WidgetData.swift`

4. **Настроить Info.plist для Widget Extension:**
   - Добавить `NSSupportsLiveActivities = NO` (если не используется Live Activities)

5. **Обновить Bundle Identifier:**
   - Widget Extension должен иметь Bundle ID: `com.yourcompany.50MomentumPulse.MomentumPulseWidgets`

## Структура виджетов:

- **EnergyCompassWidget** - показывает текущий Energy Score и рекомендацию
- **NextBestWindowWidget** - показывает лучшее время для следующей тренировки
- **RecoveryScoreWidget** - показывает Recovery Score и статус готовности

Все виджеты поддерживают размеры: Small и Medium.

## Примечания:

- Виджеты обновляются каждый час автоматически
- Данные берутся из `WidgetData`, который сохраняется при обновлении Dashboard
- Для работы виджетов необходимо, чтобы пользователь хотя бы раз открыл приложение и обновил данные
