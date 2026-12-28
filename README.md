# windbg-js

Набор инструментов для WinDbg/cdb и WinDbgX: расширения, JavaScript-скрипты и
генератор тестовых дампов памяти.

## Быстрая установка

Готовые сборки уже лежат в репозитории — собирать ничего не нужно.
Склонируйте репозиторий (`git clone https://github.com/bx1506/windbg-js.git`) или скачайте ZIP.
В примерах ниже замените `C:\windbg-js` на путь к репозиторию. Команды вводятся в окне **Command** WinDbgX при открытом дампе или остановленной цели.

### MemView (UI-расширение)

Закройте WinDbgX и выполните из корня репозитория:

```bat
memview\bin\install.cmd
```

Запустите WinDbgX. Открытие: **View → MemView** или команда `.memview` (каждый вызов открывает новую вкладку **MemView**).

### dumpinfo (расширение)

Загрузите DLL под разрядность цели (`x64`, `x86` или `arm64`):

```text
.load C:\windbg-js\dumpinfo\bin\x86\dumpinfo.dll
```

Проверка:

```text
!dumpinfo info
!dumpinfo map,modules,threads,process
```

### JS-скрипт walk.js

Загрузите скрипт и назначьте удобный алиас:

```text
.scriptload C:\windbg-js\js\walk.js
dx @$js1 = @$scriptContents
as cmd dx @$js1.cmd
```

Теперь команды вызываются просто через `cmd ("...")`:

```text
cmd ("list 0x015306c8 -v")
cmd ("tree 0x0152d370")
cmd ("heap -v")
cmd ("mem -v 00aff5e0")
```

**Пробел после имени алиаса обязателен** (это правило WinDbg для любых алиасов): пишите `cmd ("...")`; без пробела алиас не срабатывает.
После перезагрузки скрипта (`.scriptunload` → `.scriptload`) повторите `dx @$js1 = @$scriptContents`.
Скрипт при необходимости сам подгрузит `dumpinfo.dll` из `ext\<arch>\` или `dumpinfo\bin\<arch>\`.

### Автозагрузка при старте WinDbgX

Чтобы не вводить команды каждый раз, откройте в WinDbgX **Settings → Debugging settings** (горячая клавиша `Ctrl+Alt+P`) и вставьте в поле **Startup script**:

```text
.scriptload C:\windbg-js\js\walk.js
dx @$js1 = @$scriptContents
as cmd dx @$js1.cmd
```

Строки выполняются автоматически при открытии дампа или запуске цели — каждая непустая строка является отдельной командой WinDbgX.

- `MemView` отдельной команды загрузки не требует: после `memview\bin\install.cmd` и перезапуска WinDbgX он доступен через **View → MemView** или `.memview`.
- `dumpinfo.dll` в startup script добавлять не обязательно: `walk.js` сам загрузит его из `ext\<arch>\` или `dumpinfo\bin\<arch>\` под разрядность цели. Если `dumpinfo` нужен без скрипта, загрузите его вручную: `.load C:\windbg-js\dumpinfo\bin\<arch>\dumpinfo.dll`.

Настройка хранится в `DbgX.xml` (например, `%LOCALAPPDATA%\Packages\Microsoft.WinDbg_8wekyb3d8bbwe\LocalCache\Local\DBG\DbgX.xml`, раздел `DebuggingSettings`, свойство `StartupScript`). После изменения Startup script перезапустите WinDbgX или откройте цель заново.

Подробности — в README проектов: [`dumpinfo/README.md`](dumpinfo/README.md), [`memview/README.md`](memview/README.md), [`js/README.md`](js/README.md).

## Проекты

| Папка | Назначение | Документация |
|---|---|---|
| [`dumpinfo/`](dumpinfo/README.md) | WinDbg/cdb extension `dumpinfo.dll`: данные user-mode minidump без символов ntdll/PDB | [`dumpinfo/README.md`](dumpinfo/README.md), [`dumpinfo/doc/dumpinfo.md`](dumpinfo/doc/dumpinfo.md) |
| [`memview/`](memview/README.md) | UI-расширение WinDbgX «Memory Viewer»: просмотр памяти указателями, значениями и строками | [`memview/README.md`](memview/README.md) |
| [`js/`](js/README.md) | JavaScript-скрипты для WinDbg/cdb: `walk.js` (контейнеры, хипы, карта памяти, поиск, `dumpinfo`) | [`js/README.md`](js/README.md), [`js/AGENTS.md`](js/AGENTS.md) |
| [`test/`](test/README.md) | C++-проект, создающий тестовые дампы памяти с контейнерами и разными видами куч | [`test/README.md`](test/README.md) |

Правила для AI-агентов, общие для всего репозитория, — в [`AGENTS.md`](AGENTS.md).
Правила и детали по JS-скриптам — в [`js/AGENTS.md`](js/AGENTS.md).

## Структура репозитория

```text
windbg-js/
├─ dumpinfo/       WinDbg/cdb extension dumpinfo.dll
│  ├─ bin/         готовые Release-DLL по архитектурам (x64, x86, arm64)
│  ├─ doc/         спецификация протокола dumpinfo
│  └─ src/
├─ memview/        UI-расширение WinDbgX «Memory Viewer»
│  ├─ bin/         готовая Release-DLL
│  └─ src/
├─ js/             JavaScript-скрипты WinDbg/cdb
│  ├─ walk.js
│  ├─ README.md    описание и использование скриптов
│  └─ AGENTS.md    детали API, устройство команд, известные грабли
├─ test/           генератор тестовых дампов
│  ├─ assets/      тестовый дамп (dump.7z)
│  ├─ bin/         готовые Release-exe (x64, x86)
│  └─ src/
└─ .tmp/           временные файлы сборки (игнорируется git)
```

## Сборка

Все проекты собираются только в конфигурации `Release`.

- Промежуточные и выходные файлы сборки складываются в `.tmp/<проект>/`
  (каталог игнорируется git).
- После сборки готовые Release-бинари копируются в `bin/` внутри проекта:
  - `dumpinfo` — `.tmp/dumpinfo/<arch>/` → `dumpinfo/bin/<arch>/dumpinfo.dll`;
  - `memview` — `.tmp/memview/` → `memview/bin/WinDbgMemViewer.dll`;
  - `test` — `.tmp/test/<arch>/` → `test/bin/<arch>/test.exe`;
  - `js` не собирается.

Команды и требования к окружению для каждого проекта — в его README.

## Лицензия

MIT, см. [LICENSE](LICENSE).
