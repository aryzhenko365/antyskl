dist/
  macOS/     -> сюда кладём Antiskleroznik.app (готовый для чайника)
  Windows/   -> сюда кладём Antiskleroznik.exe (готовый для чайника)

Как получить файлы:

macOS:
  1) Нужен Lazarus/FreePascal только на машине сборки (не у пользователя).
  2) Запустите в папке проекта:
       ./package_macos_app.sh
       ./make_dist_mac.sh
  3) Результат будет в dist/macOS/Antiskleroznik.app

Windows:
  1) Соберите проект на Windows (Lazarus/FreePascal только на машине сборки).
  2) Запустите make_dist_win.bat
  3) Результат будет в dist/Windows/Antiskleroznik.exe

