<p align="center">
  <img src="assets/banner.jpg" alt="HyperOS CN to RU — Universal RRO Localization Module" width="100%" />
</p>

<h1 align="center">HyperOS CN → RU (Universal RRO)</h1>

<p align="center">
  <strong>Универсальный KernelSU / APatch / Magisk модуль полной русификации китайских прошивок Xiaomi / Redmi / POCO HyperOS 2 / 3 / 4 (CN ROM)</strong><br />
  <sub>72 нативных RRO-оверлея • Без подмены системных APK • Встроенный WebUI</sub>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/HyperOS-2%20%7C%203%20%7C%204%20CN-1F6FEB?style=flat-square" alt="HyperOS 2/3/4 CN" />
  <img src="https://img.shields.io/badge/Android-12%20--%2017-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Android 12-17" />
  <img src="https://img.shields.io/badge/Root-KernelSU%20%7C%20APatch%20%7C%20Magisk-8957E5?style=flat-square" alt="KernelSU / APatch / Magisk" />
  <img src="https://img.shields.io/badge/RRO%20Overlays-72%20APKs-F97316?style=flat-square" alt="72 RRO Overlays" />
  <img src="https://img.shields.io/badge/License-MIT-blue?style=flat-square" alt="MIT License" />
</p>

---

## Что это такое

На китайских прошивках **Xiaomi / Redmi / POCO HyperOS CN** нет системного русского языка. Переключение локали через SetEdit переводит лишь часть интерфейса, оставляя меню, шторку, безопасность и системные диалоги на английском или с китайскими иероглифами.

**HyperOS CN → RU** решает эту проблему через **72 подписанных нативных Android RRO-оверлея** (`/system/product/overlay/*.apk`) без подмены системных APK и без риска сломать OTA / подписи системы.

### Ключевые особенности

- **Универсальность для любых Xiaomi / Redmi / POCO на CN ROM:** работает на **HyperOS 2, 3 и 4** (Android 12–17) без адаптации под конкретную модель. Android `idmap2` сопоставляет ресурсы строго по имени ключа и безопасно пропускает отсутствующие строки или приложения.
- **Полное покрытие системы (72 RRO-пакета):**
  - **77 070** переведённых строк, **2 807** плюралов, **1 016** текстовых массивов.
  - Фреймворк и система: `framework-res` (`android`), `framework-ext-res` (`com.miui.rom`), `miuisystem`, `Settings` (12 000+ строк), `MiuiSystemUI`, `PermissionController`, `MiuiPackageInstaller`.
  - Фирменные сервисы и приложения: `SecurityCenter`, `PowerKeeper`, `ThemeManager`, `Gallery`, `MediaEditor`, `Camera`, `Contacts`, `InCallUI`, `Mms`, `Calendar`, `DeskClock`, `Notes`, `Calculator`, `Weather`, `Recorder`, `FileExplorer`, `Updater`, `MiuiHome`, `MiuiAod`, `MiuiBluetooth`, `MiShare`, `MiLinkService`, `FindDevice`, `PersonalAssistant` и др.
  - Дополнительные строки для **HyperOS 4 CN**: `PowerKeeper`, BLE Audio / Auracast, обновлённый установщик пакетов.
- **Защита от Force Close (вылетов):** все ресурсы прошли автоматическую валидацию XML и проверку совпадения `printf`-спецификаторов (`%s`, `%d`, `%1$s`) с реальными системными APK HyperOS 4 CN (отсеяно 215 несовпадающих форматных строк). Из оверлеев исключены `dimens.xml` и технические массивы.
- **Умный откат локали (`ru-RU,en-US`):** непереведённые китайские/сторонние элементы отображаются на английском, а не иероглифами.
- **Готово с первой перезагрузки + WebUI:** при установке модуль сохраняет исходную локаль и заранее выставляет `ru-RU,en-US`. Встроенный **KernelSU / APatch WebUI** позволяет переключать язык (`ru-RU` / `en-US` / `zh-CN`), проверять статус каждого из 72 оверлеев и перезагружать устройство в один тап.

---

## Зависимости

- **Magisk / APatch / KernelSU v1.x:** дополнительные модули не требуются.
- **KernelSU v3.x (обязательно!):** начиная с v3, KernelSU не монтирует `system/` и `product/` без метамодуля. Перед установкой русификатора обязательно установите официальный метамодуль:
  - **[meta-overlayfs (KernelSU-Modules-Repo/meta-overlayfs)](https://github.com/KernelSU-Modules-Repo/meta-overlayfs/releases/latest)** — скачайте последний `.zip`, прошейте в KernelSU и перезагрузите устройство **до** установки `HyperOS-CN-to-RU` (иначе в статусе будет `Active overlays: 0/0`).

---

## Установка

1. *(Только для KernelSU v3+)* Убедитесь, что уже установлен **[meta-overlayfs](https://github.com/KernelSU-Modules-Repo/meta-overlayfs/releases/latest)** и выполнена перезагрузка после его установки.
2. Скачайте актуальный архив `HyperOS-CN-to-RU-v1.0.zip` со страницы **[Releases](../../releases)**.
3. Откройте **KernelSU**, **APatch** или **Magisk** → **Модули** → **Установить из хранилища**.
4. Выберите скачанный ZIP-архив и дождитесь окончания установки.
5. Перезагрузите смартфон *(на KernelSU v3+ с `late-load` рутом достаточно **мягкой перезагрузки / Soft Reboot** в KernelSU Manager)*.
6. *(Опционально)* Откройте **WebUI модуля** в KernelSU / APatch, чтобы проверить активные оверлеи или сменить язык.

### Удаление и откат
Отключите или удалите модуль в менеджере Root и перезагрузите устройство. Скрипт `uninstall.sh` отключит оверлеи, очистит их кэш `resource-cache` и вернёт вашу исходную локаль — система останется полностью стоковой.

---

## Ограничения RRO (что важно знать)

Нативные RRO-оверлеи переводят все стандартные Android-ресурсы (`res/values-ru`), но технически не могут переводить:
- серверный онлайн-контент (ленты GetApps, китайский магазин тем, Xiaomi Cloud CN, онлайн-виджеты);
- строки, зашитые внутри нативных бинарников (например, Flutter/Rust-экраны нового лаунчера `com.miui.home` и Галереи `com.miui.gallery 5.4+` в HyperOS 4).

> **Примечание для HyperOS 4 CN (арабский в Галерее):** новая Flutter-Галерея `5.4.x` в китайской HyperOS 4 не содержит русского языка внутри `libapp.so`, из-за чего Flutter откатывается на первый язык по алфавиту (`ar` — арабский). Чтобы переключить Галерею на английский, оставив всю систему на русском, выполните от root:
> ```bash
> cmd locale set-app-locales com.miui.gallery --locales en-US && am force-stop com.miui.gallery
> ```

Для всех остальных экранов системы, настроек, шторки и встроенных приложений работает полный перевод.

---

## Благодарности и источники (Credits)

Огромная благодарность авторам и переводчикам, чья работа легла в основу этого модуля:

- **База русских XML-переводов:** [Xiaomi.eu — `ingbrzy/HyperOS-XML-1.0-RUSSIAN`](https://github.com/ingbrzy/HyperOS-XML-1.0-RUSSIAN) — основная база русскоязычной локализации HyperOS / MIUI.
- **Команда Xiaomi.eu и контрибьюторы переводов:** за многолетнюю поддержку и актуализацию русского языка в прошивках Xiaomi.
- **KernelSU / APatch / Magisk:** за модульную систему и WebUI API.

---

## Лицензия

Скрипты модуля, WebUI и структура проекта распространяются по лицензии [MIT](LICENSE). Права на исходные переводы XML принадлежат авторам репозитория `ingbrzy/HyperOS-XML-1.0-RUSSIAN` (Xiaomi.eu).
