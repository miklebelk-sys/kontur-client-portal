@echo off
chcp 65001 >nul
cd /d "%~dp0"

if exist "runtime\portal.sqlite3" goto start

echo Первый запуск: задайте учебный пароль от 10 символов для client-a, client-b и operator.
echo Символы при вводе скрыты. Пароль не сохраняется в открытом виде.
docker compose run --rm --entrypoint python portal bootstrap.py
if errorlevel 1 goto end

:start
docker compose up -d --build
if errorlevel 1 goto end

echo.
echo Портал:   http://127.0.0.1:8775/
echo Оператор: http://127.0.0.1:8775/operator
echo Остановка: docker compose down
:end
pause
