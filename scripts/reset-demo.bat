@echo off
REM ============================================================
REM  SmartLunch : retour au jeu de donnees de demonstration propre
REM  1. Arrete le site en cours (si ouvert)
REM  2. reset-demo.sql : vide les commandes, credits, favoris,
REM     enfants, messages, menus, repas, allergies ; soldes a zero
REM  3. Demarre une fois l'application : le DbSeeder recree les
REM     allergies, les 15 repas et les menus du 16/11 au 18/12/2026
REM  4. seed-demo-data.sql : ajoute enfants, favoris, commandes,
REM     credits, messages et repas du menu du 15/12
REM
REM  Usage : double-cliquer sur ce fichier, ou le lancer depuis un
REM  terminal. Aucune donnee de compte (mot de passe) n'est ecrite ici.
REM ============================================================

setlocal enableextensions

set "REPO=%~dp0.."
set "PROJ=%REPO%\SmartLunch"
set "DB=aspnet-SmartLunch-a7f2591a-a196-45b3-ab7e-fc5a43b6c853"
set "SQLCMD=sqlcmd -S "(localdb)\mssqllocaldb" -d %DB% -E -b"

echo.
echo [1/4] Arret du site SmartLunch en cours (le cas echeant)...
taskkill /IM SmartLunch.exe /F >nul 2>&1
if errorlevel 1 (echo   Aucun site SmartLunch en cours.
) else (echo   Site arrete.
)

echo.
echo [2/4] Vide la base de demonstration (reset-demo.sql)...
%SQLCMD% -i "%REPO%\scripts\reset-demo.sql"
if errorlevel 1 (
  echo.
  echo !! Echec du script reset. Abandon.
  pause
  exit /b 1
)

echo.
echo [3/4] Demarrage de l'application (une fois) pour recreer menus et repas...
pushd "%PROJ%"
start "SmartLunch Seeder" /min cmd /c "dotnet run --launch-profile http"
popd

REM Attente que le site reponde sur http://localhost:5065 (max 90 s)
echo   En attente du demarrage sur http://localhost:5065 ...
set /a TRIES=0
:WAIT_LOOP
set /a TRIES+=1
powershell -NoProfile -Command "try { (Invoke-WebRequest -Uri 'http://localhost:5065' -UseBasicParsing -TimeoutSec 3).StatusCode | Out-Null; exit 0 } catch { exit 1 }"
if not errorlevel 1 goto READY
if %TRIES% GEQ 30 goto TIMEOUT
timeout /t 3 /nobreak >nul
goto WAIT_LOOP

:TIMEOUT
echo.
echo !! Le site n'a pas repondu dans les delais. On continue quand meme.
goto SEED

:READY
echo   Le site repond. Arret du processus de demarrage...
timeout /t 3 /nobreak >nul
taskkill /IM SmartLunch.exe /F >nul 2>&1
goto SEED

:SEED
echo.
echo [4/4] Ajout des donnees de demonstration (seed-demo-data.sql)...
%SQLCMD% -i "%REPO%\scripts\seed-demo-data.sql"
if errorlevel 1 (
  echo.
  echo !! Echec du script seed. Abandon.
  pause
  exit /b 1
)

echo.
echo ============================================================
echo  Base de demonstration remise a propre.
echo  Comptes de test conserves : admin / parent1 / parent2
echo  Mot de passe de test : Test123!
echo  Pour presenter : ouvrez le projet dans Visual Studio et F5,
echo  ou lancez : dotnet run --launch-profile http
echo ============================================================
echo.
pause
endlocal
