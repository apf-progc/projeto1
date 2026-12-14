@echo off
echo ============================================================
echo   Instalador do Servico Windows MySQL84 (Oracle MySQL 8.4)
echo   Execute este arquivo clicando com o botao direito:
echo   "Executar como administrador"
echo ============================================================
echo.

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERRO] Execute este script como Administrador.
    pause
    exit /b 1
)

echo Parando eventual instancia manual do MySQL 8.4...
"C:\Program Files\MySQL\MySQL Server 8.4\bin\mysqladmin.exe" -u root shutdown >nul 2>&1
timeout /t 2 /nobreak >nul

echo Registrando o servico MySQL84...
"C:\Program Files\MySQL\MySQL Server 8.4\bin\mysqld.exe" --install MySQL84 --defaults-file="C:\ProgramData\MySQL\MySQL Server 8.4\my.ini"

echo Iniciando o servico MySQL84...
net start MySQL84

echo.
echo Concluido! O servico MySQL84 agora iniciara automaticamente com o Windows.
pause
