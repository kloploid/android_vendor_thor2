# ALT AT-M140 (thor2): всё своё для GSI. Подключается из vendor/lineage-priv/keys/keys.mk (build.sh).
# Thor2SettingsProviderOverlay: без анимаций окон и переходов на новой установке (overlay/settingsprovider).
PRODUCT_PACKAGES += \
    ThorSubScreen \
    Thor2FrameworkOverlay \
    Thor2SystemUIOverlay \
    Thor2SettingsProviderOverlay \
    thor2-removed-packages \
    Thor2LineageOverlay

# Приложения NineTailsFlip (apps/: последние релизы с GitHub, apps/fetch.py). P9 и M9 — звонки и SMS
# по умолчанию (overlay/framework); L9 — единственный лаунчер (рабочий стол и «Недавние»,
# стоковый Launcher3QuickStep убран через overrides в apps/Android.bp).
PRODUCT_PACKAGES += \
    NineTG9 \
    NineG9 \
    NineL9 \
    NineC9 \
    NineP9 \
    NineM9 \
    NineK9 \
    NineW9 \
    NineR9

# Их стоковые аналоги (Contacts, Dialer, Messaging, Etar, Glimpse, LatinIME, DeskClock) убраны через overrides в
# apps/Android.bp. Разрешения приложения Nine получают без вопросов (default-permissions), TG9 — вне
# оптимизации батареи (sysconfig); их слушатели уведомлений включены с первой загрузки, G9 — галерея
# (overlay/framework).
PRODUCT_PACKAGES += \
    default-permissions-nine.xml \
    sysconfig-nine.xml

# Загрузочная анимация в стиле Nine (bootanimation/make.py) вместо лайнежевской: модуль Lineage
# bootanimation.zip (и ссылка bootanimation-dark.zip) берёт готовый файл вместо своего (путь от корня).
TARGET_BOOTANIMATION := vendor/thor2/bootanimation/bootanimation.zip

# Первая настройка в стиле Nine вместо LineageSetupWizard (apps/Android.bp: overrides). Шрифт и
# полосу подсказок, выбранные в ней, подхватывают все приложения Nine (nine-core SetupChoices);
# клавиатурой она с первого экрана делает K9 (NineK9).
PRODUCT_PACKAGES += \
    NineSetup

# Настройки в стиле Nine (settings9) открываются вместо стоковых: значок, шестерёнка в шторке и все
# android.settings.* из приложений. Стоковые Settings остаются для системных диалогов (сопряжение
# Bluetooth, FallbackHome, подтверждение PIN) и ещё не перенесённых страниц, без значка.
PRODUCT_PACKAGES += \
    NineSettings

# Экран блокировки в стиле Nine (lock9) поверх keyguard: PIN проверяет сам, через LockSettingsService,
# а keyguard снимает SystemUI по его сигналу (patches/frameworks_base 0006). «Домой» на нём ничего
# не делает (0007, по ro.config.thor2_lockscreen). Всё, что открыло бы стоковый keyguard или bouncer
# («Домой» над камерой, requestDismissKeyguard из приложения поверх блокировки), открывает его (0009).
# Без него — обычный экран блокировки.
PRODUCT_PACKAGES += \
    NineLock

PRODUCT_SYSTEM_PROPERTIES += \
    ro.config.thor2_lockscreen=io.github.ninetailsflip.lock

PRODUCT_COPY_FILES += \
    vendor/thor2/keylayout/mtk-kpd.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/mtk-kpd.kl \
    vendor/thor2/keylayout/mtk-pmic-keys.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/mtk-pmic-keys.kl \
    vendor/thor2/keychars/mtk-kpd.kcm:$(TARGET_COPY_OUT_SYSTEM)/usr/keychars/mtk-kpd.kcm

# Крестовина доходит до панелей инструментов (ViewGroup.touchscreenBlocksFocus, патч frameworks_base 0003).
# ro.config.* читают все приложения (config_prop).
PRODUCT_SYSTEM_PROPERTIES += \
    ro.config.thor2_keypad_focus=true

# «Недавние» (долгая левая софт-клавиша) открывают экран L9 (patches/frameworks_base 0005); тот же
# компонент — config_recentsComponentName (overlay/framework).
PRODUCT_SYSTEM_PROPERTIES += \
    ro.config.thor2_recents=io.github.ninetailsflip.l9/life.furrer.l9.RecentsActivity

# Шторка: уведомления и быстрые настройки — экран Settings (settings9), а не панель SystemUI, которой
# без сенсора не пользоваться. Его открывают долгое «Домой» и expand/togglePanel (frameworks_base 0010).
PRODUCT_SYSTEM_PROPERTIES += \
    ro.config.thor2_shade=io.github.ninetailsflip.settings/.ShadeActivity

# Статус-бар: строка Settings (StatusBarService) поверх строки SystemUI, всегда показана; система
# держит сервис запущенным, как SystemUI, а панель SystemUI не открывается никак (frameworks_base 0011).
PRODUCT_SYSTEM_PROPERTIES += \
    ro.config.thor2_statusbar=io.github.ninetailsflip.settings/.StatusBarService

# Меню питания (долгое нажатие красной клавиши): экран Settings (PowerMenuActivity) вместо диалога
# SystemUI, поверх экрана блокировки тоже (frameworks_base 0016). Громкость и предупреждение о
# низком заряде — тоже Settings; в SystemUI они выключены (overlay/systemui).
PRODUCT_SYSTEM_PROPERTIES += \
    ro.config.thor2_power_menu=io.github.ninetailsflip.settings/.PowerMenuActivity

# Тосты: текстовые тосты показывает Settings (панель внизу экрана), а не ToastUI SystemUI
# (frameworks_base 0017; ToastUI выключен в overlay/systemui). Контроллер громкости — у Settings,
# и SettingsLib в SystemUI его больше не забирает при старте (frameworks_base 0018).
PRODUCT_SYSTEM_PROPERTIES += \
    ro.config.thor2_toasts=io.github.ninetailsflip.settings \
    ro.config.thor2_volume=io.github.ninetailsflip.settings
