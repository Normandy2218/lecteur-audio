@echo off
REM ============================================================
REM  Melodia - compile et ouvre l'app dans Chrome
REM  Double-clique sur ce fichier pour lancer l'application.
REM ============================================================
cd /d "%~dp0"

set FLUTTER_TOOL=C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe --packages=C:\src\flutter\packages\flutter_tools\.dart_tool\package_config.json C:\src\flutter\bin\cache\flutter_tools.snapshot

REM --no-version-check : evite le blocage silencieux quand Flutter
REM essaie de contacter GitHub avec une connexion lente.
REM --no-web-resources-cdn : utilise CanvasKit en local au lieu de
REM le telecharger depuis Google a chaque ouverture.
echo Compilation de Melodia pour le web...
%FLUTTER_TOOL% --no-version-check build web --no-pub --no-web-resources-cdn --no-wasm-dry-run
if errorlevel 1 (
  echo.
  echo ERREUR pendant la compilation. Lis les messages ci-dessus.
  pause
  exit /b 1
)

echo.
echo Ouverture de http://localhost:8080 dans Chrome...
echo Laisse cette fenetre ouverte. Ferme-la pour arreter l'app.
start "" chrome http://localhost:8080
C:\Users\NORMANDY\AppData\Local\Programs\Python\Python314\python.exe -m http.server 8080 --bind 127.0.0.1 --directory build\web
