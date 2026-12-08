@echo off
setlocal
cd /d "%~dp0"
where flutter >nul 2>&1
if errorlevel 1 (
  echo No se encontro Flutter. Instala o configura Flutter y vuelve a intentarlo.
  pause
  exit /b 1
)
if not exist android\app\src\main\AndroidManifest.xml (
  if exist _android_base (
    echo Ya existe _android_base de un intento anterior. Revisa esa carpeta antes de continuar.
    pause
    exit /b 1
  )
  call flutter create --platforms=android --project-name que_cocino --org pe.quecocino --no-pub _android_base
  if errorlevel 1 goto error
  xcopy /E /I /Y _android_base\android android >nul
  if errorlevel 1 goto error
  copy /Y _android_base\.metadata .metadata >nul
  rd /S /Q _android_base
)
copy /Y tools\AndroidManifest.xml android\app\src\main\AndroidManifest.xml >nul
if errorlevel 1 goto error
xcopy /E /I /Y tools\icons android\app\src\main\res >nul
if errorlevel 1 goto error
call flutter pub get
if errorlevel 1 goto error
echo.
echo Proyecto Android preparado. Ahora abre esta carpeta en VS Code.
echo Ejecuta flutter analyze, flutter test y flutter build apk --debug.
pause
exit /b 0
:error
echo No se completo la preparacion. Revisa los mensajes anteriores.
pause
exit /b 1
