@echo off
setlocal
title Practica 6 - Elegir habitacion
echo.
echo   1   Salon          (LivingRoom)
echo   2   Dormitorio     (Bedroom)
echo   3   Sala de juegos (GameRoom)
echo   4   Salir
echo.
echo Cierra antes el editor de Practica6 si ya esta abierto.
choice /C 1234 /N /M "Selecciona la habitacion [1-4]: "
if errorlevel 4 exit /b 0
if errorlevel 3 (
    set "XR_SALA=GameRoom"
) else if errorlevel 2 (
    set "XR_SALA=Bedroom"
) else if errorlevel 1 (
    set "XR_SALA=LivingRoom"
) else (
    exit /b 0
)
if not exist "%~dp0meta_xr_simulator_windows_81.0.0.865.254\synthetic_env_server~\synth_env_server.exe" (
    echo Falta el servidor de entornos del simulador v81. Consulta README.MD.
    pause
    exit /b 1
)
echo Iniciando %XR_SALA%...
call "%~dp0LanzarConSimulador.bat"
exit /b %errorlevel%
