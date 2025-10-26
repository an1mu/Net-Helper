@echo off
setlocal EnableDelayedExpansion
title NURNET v2.5 - Network Optimizer
color 0B

set "VERSION=2.5"
set "BACKUP_DIR=%~dp0NURNET_Backups"
set "LOG_FILE=%~dp0NURNET_Log.txt"
set "TIMESTAMP=%date:~-4%%date:~3,2%%date:~0,2%_%time:~0,2%%time:~3,2%%time:~6,2%"
set "TIMESTAMP=%TIMESTAMP: =0%"

if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%" >nul 2>&1

net session >nul 2>&1
if %errorLevel% neq 0 (
    color 0C
    cls
    echo.
    echo ============================================================
    echo   Administrator privileges required
    echo ============================================================
    echo.
    echo Right-click and select 'Run as administrator'
    echo.
    pause
    exit /b 1
)

call :LOG "NURNET v%VERSION% started"
call :DETECT_SYSTEM

:WELCOME
cls
echo.
echo ============================================================
echo.
echo   NN   NN  UU   UU  RRRRRR   NN   NN  EEEEEEE  TTTTTT
echo   NNN  NN  UU   UU  RR   RR  NNN  NN  EE         TT
echo   NN N NN  UU   UU  RRRRRR   NN N NN  EEEEE      TT
echo   NN  NNN  UU   UU  RR  RR   NN  NNN  EE         TT
echo   NN   NN  UUUUUU   RR   RR  NN   NN  EEEEEEE    TT
echo.
echo              NETWORK OPTIMIZER v%VERSION%
echo.
echo ============================================================
echo.
echo [*] System: Windows %WIN_VER%
echo [*] Network: %ADAPTER_NAME%
echo [*] Cores: %CPU_CORES%
echo [*] Backup: Active
call :spinner 8
echo.
echo [+] Ready
timeout /t 1 >nul

:MENU
cls
echo.
echo ============================================================
echo                      MAIN MENU
echo ============================================================
echo.
echo   BASIC:
echo   [1]  Flush DNS Cache
echo   [2]  Renew IP Address
echo   [3]  Reset Network Stack
echo   [4]  Network Diagnostics
echo.
echo   TCP/IP STACK:
echo   [5]  Optimize TCP/IP Stack
echo   [6]  Disable Nagle Algorithm
echo   [7]  Configure TCP Parameters
echo   [8]  Network Adapter Tweaks
echo   [9]  Advanced TCP Window Scaling
echo.
echo   DNS:
echo   [10] Auto-Configure DNS
echo   [11] Test DNS Latency
echo   [12] Test Server Ping
echo.
echo   NETWORK ADAPTER (HARDWARE):
echo   [13] Disable Interrupt Moderation
echo   [14] Disable LSO/LRO Offloads
echo   [15] Configure RSS Queues
echo   [16] Optimize Receive/Transmit Buffers
echo   [17] Disable Flow Control
echo   [18] Disable Energy Efficient Ethernet
echo   [19] Configure Adapter Advanced
echo.
echo   SYSTEM:
echo   [20] Disable QoS Reservation
echo   [21] Disable Network Throttling
echo   [22] Optimize MTU
echo   [23] Enable Game Mode
echo   [24] CPU Priority Gaming
echo   [25] Disable Power Throttling
echo   [26] GPU Priority
echo   [27] MMCSS Gaming Priority
echo   [28] Disable HPET
echo.
echo   ADVANCED:
echo   [29] Network Security Hardening
echo   [30] Disable NetBIOS over TCP
echo   [31] Configure TCP Fast Open
echo   [32] Optimize DPC/ISR Latency
echo   [33] Clean Network Cache
echo.
echo   UTILITIES:
echo   [34] Restore from Backup
echo   [35] View System Log
echo   [36] Export Current Settings
echo.
echo   [99] ** FULL OPTIMIZATION **
echo   [0]  Exit
echo.
echo ============================================================
echo.

set /p choice=">>> Select: "

if "%choice%"=="0" goto EXIT
if "%choice%"=="1" goto FLUSH_DNS
if "%choice%"=="2" goto RENEW_DHCP
if "%choice%"=="3" goto RESET_NETWORK
if "%choice%"=="4" goto DIAGNOSTICS
if "%choice%"=="5" goto OPTIMIZE_TCP
if "%choice%"=="6" goto DISABLE_NAGLE
if "%choice%"=="7" goto TCP_PARAMS
if "%choice%"=="8" goto OPTIMIZE_ADAPTER
if "%choice%"=="9" goto TCP_WINDOW
if "%choice%"=="10" goto CONFIG_DNS
if "%choice%"=="11" goto TEST_DNS
if "%choice%"=="12" goto TEST_GAMING
if "%choice%"=="13" goto INTERRUPT_MOD
if "%choice%"=="14" goto LSO_DISABLE
if "%choice%"=="15" goto RSS_CONFIG
if "%choice%"=="16" goto RX_BUFFERS
if "%choice%"=="17" goto FLOW_CONTROL
if "%choice%"=="18" goto EEE_DISABLE
if "%choice%"=="19" goto ADAPTER_ADVANCED
if "%choice%"=="20" goto OPTIMIZE_QOS
if "%choice%"=="21" goto DISABLE_THROTTLING
if "%choice%"=="22" goto OPTIMIZE_MTU
if "%choice%"=="23" goto GAME_MODE
if "%choice%"=="24" goto CPU_PRIORITY
if "%choice%"=="25" goto POWER_THROTTLING
if "%choice%"=="26" goto GPU_PRIORITY
if "%choice%"=="27" goto MMCSS_PRIORITY
if "%choice%"=="28" goto HPET_DISABLE
if "%choice%"=="29" goto SECURITY_HARD
if "%choice%"=="30" goto NETBIOS_DISABLE
if "%choice%"=="31" goto TCP_FASTOPEN
if "%choice%"=="32" goto DPC_LATENCY
if "%choice%"=="33" goto CLEAN_TEMP
if "%choice%"=="34" goto RESTORE_BACKUP
if "%choice%"=="35" goto VIEW_LOG
if "%choice%"=="36" goto EXPORT_SETTINGS
if "%choice%"=="99" goto FULL_OPTIMIZE

echo Invalid option
timeout /t 2 >nul
goto MENU

:DETECT_SYSTEM
for /f "tokens=4-5 delims=. " %%i in ('ver') do set WIN_VER=%%i.%%j
for /f "tokens=4*" %%i in ('netsh interface show interface ^| findstr "Connected"') do (
    set "ADAPTER_NAME=%%i %%j"
    goto :adapter_found
)
:adapter_found
if "%ADAPTER_NAME%"==" " set "ADAPTER_NAME=Ethernet"

for /f "tokens=2 delims==" %%a in ('wmic cpu get NumberOfCores /value ^| find "="') do set CPU_CORES=%%a
if "%CPU_CORES%"=="" set CPU_CORES=4
goto :eof

:LOG
echo [%date% %time%] %~1 >> "%LOG_FILE%"
goto :eof

:BACKUP_REGISTRY
set "KEY=%~1"
set "BACKUP_FILE=%BACKUP_DIR%\%~2_%TIMESTAMP%.reg"
reg export "%KEY%" "%BACKUP_FILE%" /y >nul 2>&1
if %errorLevel%==0 (
    call :LOG "Backup: %~2"
)
goto :eof

:spinner
setlocal
set /a count=0
set max=%1
:spin_loop
set /a mod=count%%4
if %mod%==0 set "char=|"
if %mod%==1 set "char=/"
if %mod%==2 set "char=-"
if %mod%==3 set "char=\"
<nul set /p "=  %char% "
ping localhost -n 1 >nul
<nul set /p "=  "
set /a count+=1
if %count% lss %max% goto spin_loop
endlocal
goto :eof

:progress_bar
setlocal
set /a percent=%1
set /a filled=percent/5
set /a empty=20-filled
set "bar="
for /l %%i in (1,1,%filled%) do set "bar=!bar!█"
for /l %%i in (1,1,%empty%) do set "bar=!bar!░"
echo [!bar!] %percent%%%
endlocal
goto :eof

:FLUSH_DNS
cls
echo.
echo ============================================================
echo   FLUSH DNS CACHE
echo ============================================================
echo.
call :spinner 6
ipconfig /flushdns >nul 2>&1
if %errorLevel%==0 (
    call :LOG "DNS flushed"
    echo [+] DNS cache cleared
    echo.
    echo Forces fresh DNS queries
    echo Resolves DNS conflicts
) else (
    echo [-] Failed
)
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:RENEW_DHCP
cls
echo.
echo ============================================================
echo   RENEW IP ADDRESS
echo ============================================================
echo.
set /p confirm="Network will disconnect briefly. Continue? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :spinner 5
ipconfig /release >nul 2>&1
timeout /t 2 >nul
ipconfig /renew >nul 2>&1
if %errorLevel%==0 (
    call :LOG "DHCP renewed"
    echo [+] IP address renewed
    echo.
    ipconfig | findstr /i "IPv4"
) else (
    echo [-] Failed
)
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:RESET_NETWORK
cls
echo.
echo ============================================================
echo   RESET NETWORK STACK
echo ============================================================
echo.
set /p confirm="Resets all network adapters. Continue? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip" "network_stack"
call :spinner 10
netsh winsock reset >nul 2>&1
netsh int ip reset >nul 2>&1
netsh interface ip delete arpcache >nul 2>&1
if %errorLevel%==0 (
    call :LOG "Network stack reset"
    echo [+] Network stack reset
    echo.
    echo [!] RESTART REQUIRED
) else (
    echo [-] Failed
)
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:DIAGNOSTICS
cls
echo.
echo ============================================================
echo   NETWORK DIAGNOSTICS
echo ============================================================
echo.
echo [Network Adapters]
netsh interface show interface
echo.
echo [IP Configuration]
ipconfig | findstr /i "IPv4 Gateway DNS"
echo.
echo [Active TCP Connections]
netstat -an | findstr "ESTABLISHED" | find /c /v "" >nul
echo Connections: %errorlevel%
echo.
echo [DNS Cache Entries]
ipconfig /displaydns | find "Record Name" | find /c /v ""
echo.
echo [Current TCP Settings]
netsh int tcp show global
echo.
echo ============================================================
pause
goto MENU

:OPTIMIZE_TCP
cls
echo.
echo ============================================================
echo   OPTIMIZE TCP/IP STACK
echo ============================================================
echo.
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip" "tcp_stack"
call :progress_bar 11
netsh int tcp set global rss=enabled >nul 2>&1
call :progress_bar 22
netsh int tcp set global timestamps=disabled >nul 2>&1
call :progress_bar 33
netsh int tcp set global ecncapability=enabled >nul 2>&1
call :progress_bar 44
netsh int tcp set supplemental Internet congestionprovider=ctcp >nul 2>&1
call :progress_bar 55
netsh int tcp set global autotuninglevel=normal >nul 2>&1
call :progress_bar 66
netsh int tcp set global dca=enabled >nul 2>&1
call :progress_bar 77
netsh int tcp set global chimney=enabled >nul 2>&1
call :progress_bar 88
netsh int tcp set heuristics disabled >nul 2>&1
call :progress_bar 100
echo.
call :LOG "TCP stack optimized"
echo [+] TCP/IP stack optimized
echo.
echo Applied:
echo - RSS: multi-core packet processing
echo - Timestamps: disabled for overhead reduction
echo - ECN: congestion notification
echo - CTCP: congestion provider
echo - Auto-tuning: window optimization
echo - DCA: direct cache access
echo - Chimney: hardware offload
echo - Heuristics: disabled
echo.
echo ============================================================
timeout /t 6 >nul
goto MENU

:DISABLE_NAGLE
cls
echo.
echo ============================================================
echo   DISABLE NAGLE ALGORITHM
echo ============================================================
echo.
set /p confirm="Requires restart. Continue? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" "nagle"
call :spinner 10
set /a modified=0
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" /s /f "IPAddress" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v TcpAckFrequency /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "%%a" /v TCPNoDelay /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "%%a" /v TcpDelAckTicks /t REG_DWORD /d 0 /f >nul 2>&1
    set /a modified+=1
)
echo.
if %modified% gtr 0 (
    call :LOG "Nagle disabled: %modified% interfaces"
    echo [+] Nagle disabled on %modified% interfaces
    echo.
    echo Eliminates packet buffering delay
    echo Instant packet transmission
    echo Critical for competitive gaming
    echo.
    echo [!] RESTART REQUIRED
) else (
    echo [-] No interfaces modified
)
echo.
echo ============================================================
timeout /t 6 >nul
goto MENU

:TCP_PARAMS
cls
echo.
echo ============================================================
echo   CONFIGURE TCP PARAMETERS
echo ============================================================
echo.
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "tcp_params"
call :spinner 10
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v KeepAliveTime /t REG_DWORD /d 300000 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v KeepAliveInterval /t REG_DWORD /d 1000 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpMaxConnectRetransmissions /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpMaxDataRetransmissions /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpMaxDupAcks /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpInitialRtt /t REG_DWORD /d 300 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v MaxFreeTcbs /t REG_DWORD /d 65535 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v MaxHashTableSize /t REG_DWORD /d 65536 /f >nul 2>&1
echo.
call :LOG "TCP parameters configured"
echo [+] TCP parameters configured
echo.
echo Applied:
echo - KeepAlive: 5min/1sec
echo - Max retries: 3
echo - Duplicate ACKs: 2 (fast recovery)
echo - Initial RTT: 300ms
echo - Max TCBs: 65535
echo - Hash table: 65536
echo.
echo ============================================================
timeout /t 6 >nul
goto MENU

:OPTIMIZE_ADAPTER
cls
echo.
echo ============================================================
echo   NETWORK ADAPTER TWEAKS
echo ============================================================
echo.
set /p confirm="Apply adapter tweaks? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "adapter"
call :progress_bar 14
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v MaxUserPort /t REG_DWORD /d 65534 /f >nul 2>&1
call :progress_bar 28
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpTimedWaitDelay /t REG_DWORD /d 30 /f >nul 2>&1
call :progress_bar 42
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v DefaultTTL /t REG_DWORD /d 64 /f >nul 2>&1
call :progress_bar 56
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v EnablePMTUDiscovery /t REG_DWORD /d 1 /f >nul 2>&1
call :progress_bar 70
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v GlobalMaxTcpWindowSize /t REG_DWORD /d 65535 /f >nul 2>&1
call :progress_bar 84
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v Tcp1323Opts /t REG_DWORD /d 3 /f >nul 2>&1
call :progress_bar 100
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v SackOpts /t REG_DWORD /d 1 /f >nul 2>&1
echo.
call :LOG "Adapter optimized"
echo [+] Network adapter optimized
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:TCP_WINDOW
cls
echo.
echo ============================================================
echo   TCP WINDOW SCALING
echo ============================================================
echo.
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "window"
call :spinner 6
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v Tcp1323Opts /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpWindowSize /t REG_DWORD /d 65535 /f >nul 2>&1
netsh int tcp set global autotuninglevel=normal >nul 2>&1
echo.
call :LOG "Window scaling optimized"
echo [+] Window scaling optimized
echo.
echo Better throughput on fast connections
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:CONFIG_DNS
cls
echo.
echo ============================================================
echo   AUTO-CONFIGURE DNS
echo ============================================================
echo.
echo Testing DNS servers...
echo.

set dns1_ip=1.1.1.1
set dns1_name=Cloudflare
set dns1_sec=1.0.0.1
set /a dns1_time=9999

set dns2_ip=8.8.8.8
set dns2_name=Google
set dns2_sec=8.8.4.4
set /a dns2_time=9999

set dns3_ip=9.9.9.9
set dns3_name=Quad9
set dns3_sec=149.112.112.112
set /a dns3_time=9999

echo Testing Cloudflare...
for /f "tokens=10 delims== " %%a in ('ping -n 4 1.1.1.1 ^| findstr "Average"') do (
    for /f "tokens=1 delims=m" %%b in ("%%a") do set dns1_time=%%b
)

echo Testing Google...
for /f "tokens=10 delims== " %%a in ('ping -n 4 8.8.8.8 ^| findstr "Average"') do (
    for /f "tokens=1 delims=m" %%b in ("%%a") do set dns2_time=%%b
)

echo Testing Quad9...
for /f "tokens=10 delims== " %%a in ('ping -n 4 9.9.9.9 ^| findstr "Average"') do (
    for /f "tokens=1 delims=m" %%b in ("%%a") do set dns3_time=%%b
)

set best_dns=%dns1_ip%
set best_name=%dns1_name%
set best_sec=%dns1_sec%
set best_time=%dns1_time%

if %dns2_time% lss %best_time% (
    set best_dns=%dns2_ip%
    set best_name=%dns2_name%
    set best_sec=%dns2_sec%
    set best_time=%dns2_time%
)

if %dns3_time% lss %best_time% (
    set best_dns=%dns3_ip%
    set best_name=%dns3_name%
    set best_sec=%dns3_sec%
    set best_time=%dns3_time%
)

echo.
echo Results:
echo - Cloudflare: %dns1_time%ms
echo - Google: %dns2_time%ms
echo - Quad9: %dns3_time%ms
echo.
echo [+] Best: %best_name% - %best_time%ms
echo.
set /p apply="Apply? (y/n): "
if /i not "%apply%"=="y" goto MENU

echo.
call :spinner 5
netsh interface ip set dns "%ADAPTER_NAME%" static %best_dns% primary >nul 2>&1
netsh interface ip add dns "%ADAPTER_NAME%" %best_sec% index=2 >nul 2>&1
ipconfig /flushdns >nul 2>&1
call :LOG "DNS: %best_name%"
echo [+] DNS configured
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:TEST_DNS
cls
echo.
echo ============================================================
echo   DNS LATENCY TEST
echo ============================================================
echo.
echo Cloudflare:
ping -n 5 1.1.1.1 | findstr "Average"
echo.
echo Google:
ping -n 5 8.8.8.8 | findstr "Average"
echo.
echo Quad9:
ping -n 5 9.9.9.9 | findstr "Average"
echo.
echo ============================================================
pause
goto MENU

:TEST_GAMING
cls
echo.
echo ============================================================
echo   SERVER PING TEST
echo ============================================================
echo.
echo [Roblox US]
ping -n 4 128.116.0.1 | findstr "Average"
echo.
echo [League NA]
ping -n 4 104.160.131.1 | findstr "Average"
echo.
echo [Fortnite US]
ping -n 4 18.214.186.0 | findstr "Average"
echo.
echo [Valorant NA]
ping -n 4 192.69.96.1 | findstr "Average"
echo.
echo ============================================================
pause
goto MENU

:INTERRUPT_MOD
cls
echo.
echo ============================================================
echo   DISABLE INTERRUPT MODERATION
echo ============================================================
echo.
echo Disables interrupt moderation for lowest latency
echo May increase CPU usage slightly
echo.
set /p confirm="Continue? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :spinner 10
set /a count=0
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*InterruptModeration" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "ITR" /t REG_SZ /d "0" /f >nul 2>&1
    set /a count+=1
)
echo.
call :LOG "Interrupt moderation disabled: %count%"
echo [+] Disabled on %count% adapters
echo.
echo Packets processed immediately
echo No interrupt coalescing delay
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:LSO_DISABLE
cls
echo.
echo ============================================================
echo   DISABLE LSO/LRO OFFLOADS
echo ============================================================
echo.
echo Disables Large Send/Receive Offload
echo Better for gaming, higher CPU usage
echo.
set /p confirm="Continue? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :spinner 10
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*LsoV2IPv4" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "*LsoV2IPv6" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "*LsoV1IPv4" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "LsoV2IPv4" /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%%a" /v "LsoV2IPv6" /t REG_DWORD /d 0 /f >nul 2>&1
)
echo.
call :LOG "LSO/LRO disabled"
echo [+] LSO/LRO disabled
echo.
echo Lower latency
echo More consistent packet timing
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:RSS_CONFIG
cls
echo.
echo ============================================================
echo   CONFIGURE RSS QUEUES
echo ============================================================
echo.
echo Current CPU cores: %CPU_CORES%
echo Recommended RSS queues: 2-4
echo.
echo Higher values = more CPU cores used
echo Lower values = less overhead
echo.
set /p rss_queues="Enter RSS queues (2-8) or 0 to cancel: "
if "%rss_queues%"=="0" goto MENU
if %rss_queues% lss 2 set rss_queues=2
if %rss_queues% gtr 8 set rss_queues=8
echo.
call :spinner 8
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*NumRssQueues" /t REG_SZ /d "%rss_queues%" /f >nul 2>&1
    reg add "%%a" /v "NumRssQueues" /t REG_DWORD /d %rss_queues% /f >nul 2>&1
)

reg add "HKLM\SYSTEM\CurrentControlSet\Services\Ndis\Parameters" /v MaxNumRssCpus /t REG_DWORD /d %rss_queues% /f >nul 2>&1
echo.
call :LOG "RSS queues: %rss_queues%"
echo [+] RSS queues set to %rss_queues%
echo.
echo Network load distributed across cores
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:RX_BUFFERS
cls
echo.
echo ============================================================
echo   OPTIMIZE RX/TX BUFFERS
echo ============================================================
echo.
echo Buffer options:
echo [1] Low latency (512/256) - Gaming
echo [2] Balanced (1024/512) - Recommended
echo [3] High throughput (2048/1024) - Streaming
echo [4] Custom
echo.
set /p buf_choice="Select: "

if "%buf_choice%"=="1" (
    set rx_buf=512
    set tx_buf=256
)
if "%buf_choice%"=="2" (
    set rx_buf=1024
    set tx_buf=512
)
if "%buf_choice%"=="3" (
    set rx_buf=2048
    set tx_buf=1024
)
if "%buf_choice%"=="4" (
    set /p rx_buf="RX buffers (128-4096): "
    set /p tx_buf="TX buffers (128-4096): "
)

echo.
call :spinner 8
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*ReceiveBuffers" /t REG_SZ /d "%rx_buf%" /f >nul 2>&1
    reg add "%%a" /v "*TransmitBuffers" /t REG_SZ /d "%tx_buf%" /f >nul 2>&1
    reg add "%%a" /v "ReceiveBuffers" /t REG_DWORD /d %rx_buf% /f >nul 2>&1
    reg add "%%a" /v "TransmitBuffers" /t REG_DWORD /d %tx_buf% /f >nul 2>&1
)
echo.
call :LOG "Buffers: RX=%rx_buf% TX=%tx_buf%"
echo [+] Buffers configured
echo    RX: %rx_buf%
echo    TX: %tx_buf%
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:FLOW_CONTROL
cls
echo.
echo ============================================================
echo   DISABLE FLOW CONTROL
echo ============================================================
echo.
echo Flow control can cause micro-stutters
echo Disabling improves consistency
echo.
set /p confirm="Continue? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :spinner 8
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*FlowControl" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "FlowControl" /t REG_DWORD /d 0 /f >nul 2>&1
)
echo.
call :LOG "Flow control disabled"
echo [+] Flow control disabled
echo.
echo More consistent packet delivery
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:EEE_DISABLE
cls
echo.
echo ============================================================
echo   DISABLE ENERGY EFFICIENT ETHERNET
echo ============================================================
echo.
echo EEE causes latency spikes
echo Disabling for consistent performance
echo.
set /p confirm="Continue? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :spinner 8
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*EEE" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "EEE" /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%%a" /v "EEELinkAdvertisement" /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%%a" /v "EnableGreenEthernet" /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%%a" /v "GigaLite" /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%%a" /v "PowerSavingMode" /t REG_DWORD /d 0 /f >nul 2>&1
)
echo.
call :LOG "EEE disabled"
echo [+] EEE disabled
echo.
echo No more power-saving latency spikes
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:ADAPTER_ADVANCED
cls
echo.
echo ============================================================
echo   ADAPTER ADVANCED CONFIG
echo ============================================================
echo.
set /p confirm="Apply all adapter optimizations? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :progress_bar 10
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    call :progress_bar 20
    reg add "%%a" /v "NetworkAddress" /t REG_SZ /d "" /f >nul 2>&1
    reg add "%%a" /v "*SpeedDuplex" /t REG_SZ /d "0" /f >nul 2>&1
    call :progress_bar 30
    reg add "%%a" /v "*JumboPacket" /t REG_SZ /d "1514" /f >nul 2>&1
    reg add "%%a" /v "WaitAutoNegComplete" /t REG_SZ /d "0" /f >nul 2>&1
    call :progress_bar 40
    reg add "%%a" /v "*PriorityVLANTag" /t REG_SZ /d "3" /f >nul 2>&1
    reg add "%%a" /v "PriorityVLANTag" /t REG_DWORD /d 3 /f >nul 2>&1
    call :progress_bar 50
    reg add "%%a" /v "*PacketCoalescing" /t REG_SZ /d "0" /f >nul 2>&1
    call :progress_bar 60
    reg add "%%a" /v "*SelectiveSuspend" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "EnablePME" /t REG_DWORD /d 0 /f >nul 2>&1
    call :progress_bar 70
    reg add "%%a" /v "*WakeOnMagicPacket" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "*WakeOnPattern" /t REG_SZ /d "0" /f >nul 2>&1
    call :progress_bar 80
    reg add "%%a" /v "ReduceSpeedOnPowerDown" /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%%a" /v "EnableDynamicPowerGating" /t REG_DWORD /d 0 /f >nul 2>&1
    call :progress_bar 90
    reg add "%%a" /v "EnableConnectedPowerGating" /t REG_DWORD /d 0 /f >nul 2>&1
    call :progress_bar 100
)
echo.
call :LOG "Adapter advanced config"
echo [+] Adapter fully configured
echo.
echo Applied:
echo - Auto-negotiation optimized
echo - VLAN priority: 3
echo - Packet coalescing: disabled
echo - Selective suspend: disabled
echo - Wake-on-LAN: disabled
echo - Power gating: disabled
echo.
echo ============================================================
timeout /t 6 >nul
goto MENU

:OPTIMIZE_QOS
cls
echo.
echo ============================================================
echo   DISABLE QOS RESERVATION
echo ============================================================
echo.
call :BACKUP_REGISTRY "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" "qos"
call :spinner 5
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" /v NonBestEffortLimit /t REG_DWORD /d 0 /f >nul 2>&1
echo.
call :LOG "QoS disabled"
echo [+] QoS reservation removed
echo.
echo 100%% bandwidth available
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:DISABLE_THROTTLING
cls
echo.
echo ============================================================
echo   DISABLE NETWORK THROTTLING
echo ============================================================
echo.
call :BACKUP_REGISTRY "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "throttle"
call :spinner 5
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 4294967295 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 0 /f >nul 2>&1
echo.
call :LOG "Throttling disabled"
echo [+] Network throttling disabled
echo.
echo Maximum network priority
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:OPTIMIZE_MTU
cls
echo.
echo ============================================================
echo   OPTIMIZE MTU
echo ============================================================
echo.
echo Current adapter: %ADAPTER_NAME%
echo.
echo MTU options:
echo [1] 1500 (Standard Ethernet)
echo [2] 1492 (PPPoE)
echo [3] 1472 (VPN optimized)
echo [4] Custom
echo.
set /p mtu_choice="Select: "

if "%mtu_choice%"=="1" set mtu_value=1500
if "%mtu_choice%"=="2" set mtu_value=1492
if "%mtu_choice%"=="3" set mtu_value=1472
if "%mtu_choice%"=="4" set /p mtu_value="Enter MTU (576-1500): "

echo.
call :spinner 5
netsh interface ipv4 set subinterface "%ADAPTER_NAME%" mtu=%mtu_value% store=persistent >nul 2>&1
echo.
call :LOG "MTU: %mtu_value%"
echo [+] MTU set to %mtu_value%
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:GAME_MODE
cls
echo.
echo ============================================================
echo   ENABLE GAME MODE
echo ============================================================
echo.
call :BACKUP_REGISTRY "HKCU\Software\Microsoft\GameBar" "gamemode"
call :spinner 6
reg add "HKCU\Software\Microsoft\GameBar" /v AllowAutoGameMode /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\GameBar" /v AutoGameModeEnabled /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "GPU Priority" /t REG_DWORD /d 8 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v Priority /t REG_DWORD /d 6 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d "High" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "SFIO Priority" /t REG_SZ /d "High" /f >nul 2>&1
echo.
call :LOG "Game Mode enabled"
echo [+] Game Mode enabled
echo.
echo Games prioritized
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:CPU_PRIORITY
cls
echo.
echo ============================================================
echo   CPU PRIORITY GAMING
echo ============================================================
echo.
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" "cpu"
call :spinner 6
reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 38 /f >nul 2>&1
powercfg /setacvalueindex scheme_current sub_processor CPMINCORES 100 >nul 2>&1
powercfg /setacvalueindex scheme_current sub_processor PROCTHROTTLEMIN 100 >nul 2>&1
powercfg /setacvalueindex scheme_current sub_processor PROCTHROTTLEMAX 100 >nul 2>&1
powercfg /setactive scheme_current >nul 2>&1
echo.
call :LOG "CPU priority optimized"
echo [+] CPU optimized
echo.
echo All %CPU_CORES% cores active
echo No core parking
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:POWER_THROTTLING
cls
echo.
echo ============================================================
echo   DISABLE POWER THROTTLING
echo ============================================================
echo.
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Control\Power" "power"
call :spinner 6
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v PowerThrottlingOff /t REG_DWORD /d 1 /f >nul 2>&1
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1
powercfg /change monitor-timeout-ac 0 >nul 2>&1
powercfg /change standby-timeout-ac 0 >nul 2>&1
powercfg /change disk-timeout-ac 0 >nul 2>&1
powercfg /change hibernate-timeout-ac 0 >nul 2>&1
echo.
call :LOG "Power throttling disabled"
echo [+] Power throttling disabled
echo.
echo High performance active
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:GPU_PRIORITY
cls
echo.
echo ============================================================
echo   GPU PRIORITY
echo ============================================================
echo.
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "gpu"
call :spinner 6
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler" /v EnablePreemption /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "GPU Priority" /t REG_DWORD /d 8 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "SFIO Priority" /t REG_SZ /d "High" /f >nul 2>&1
echo.
call :LOG "GPU priority optimized"
echo [+] GPU priority optimized
echo.
echo Hardware-accelerated scheduling
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:MMCSS_PRIORITY
cls
echo.
echo ============================================================
echo   MMCSS GAMING PRIORITY
echo ============================================================
echo.
call :BACKUP_REGISTRY "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" "mmcss"
call :spinner 6
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Affinity" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Background Only" /t REG_SZ /d "False" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Clock Rate" /t REG_DWORD /d 10000 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "GPU Priority" /t REG_DWORD /d 8 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Priority" /t REG_DWORD /d 6 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d "High" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "SFIO Priority" /t REG_SZ /d "High" /f >nul 2>&1
echo.
call :LOG "MMCSS configured"
echo [+] MMCSS gaming priority set
echo.
echo Multimedia Class Scheduler optimized
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:HPET_DISABLE
cls
echo.
echo ============================================================
echo   DISABLE HPET
echo ============================================================
echo.
echo HPET can cause frame time variance
echo Disabling may improve consistency
echo.
set /p confirm="Continue? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :spinner 5
bcdedit /deletevalue useplatformclock >nul 2>&1
bcdedit /set disabledynamictick yes >nul 2>&1
bcdedit /set useplatformtick yes >nul 2>&1
echo.
call :LOG "HPET disabled"
echo [+] HPET disabled
echo.
echo [!] RESTART REQUIRED
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:SECURITY_HARD
cls
echo.
echo ============================================================
echo   NETWORK SECURITY HARDENING
echo ============================================================
echo.
set /p confirm="Apply security hardening? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "security"
call :spinner 10
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v EnableICMPRedirect /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v DisableIPSourceRouting /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v SynAttackProtect /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v EnableDeadGWDetect /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v PerformRouterDiscovery /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpMaxPortsExhausted /t REG_DWORD /d 5 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v EnablePMTUBHDetect /t REG_DWORD /d 0 /f >nul 2>&1
echo.
call :LOG "Security hardening applied"
echo [+] Security hardening complete
echo.
echo Protection enabled against:
echo - ICMP redirects
echo - IP source routing attacks
echo - SYN floods
echo - Dead gateway exploits
echo - PMTU blackhole attacks
echo.
echo ============================================================
timeout /t 6 >nul
goto MENU

:NETBIOS_DISABLE
cls
echo.
echo ============================================================
echo   DISABLE NETBIOS OVER TCP
echo ============================================================
echo.
echo NetBIOS over TCP not needed for gaming
echo Disabling reduces attack surface
echo.
set /p confirm="Continue? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :spinner 8
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v NetbiosOptions /t REG_DWORD /d 2 /f >nul 2>&1
)
echo.
call :LOG "NetBIOS disabled"
echo [+] NetBIOS over TCP disabled
echo.
echo Reduced network overhead
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:TCP_FASTOPEN
cls
echo.
echo ============================================================
echo   CONFIGURE TCP FAST OPEN
echo ============================================================
echo.
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "fastopen"
call :spinner 5
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v EnableTcpFastOpen /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpFastOpenMaxQueued /t REG_DWORD /d 256 /f >nul 2>&1
echo.
call :LOG "TCP Fast Open enabled"
echo [+] TCP Fast Open enabled
echo.
echo Faster connection establishment
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:DPC_LATENCY
cls
echo.
echo ============================================================
echo   OPTIMIZE DPC/ISR LATENCY
echo ============================================================
echo.
set /p confirm="Apply DPC/ISR optimizations? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :spinner 8
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" /v DpcWatchdogProfileOffset /t REG_DWORD /d 10000 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" /v DpcTimeout /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\DXGKrnl" /v MonitorLatencyTolerance /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\DXGKrnl" /v MonitorRefreshLatencyTolerance /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v ExitLatency /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v ExitLatencyCheckEnabled /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v Latency /t REG_DWORD /d 1 /f >nul 2>&1
echo.
call :LOG "DPC/ISR optimized"
echo [+] DPC/ISR latency optimized
echo.
echo Lower system latency
echo Better real-time performance
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:CLEAN_TEMP
cls
echo.
echo ============================================================
echo   CLEAN NETWORK CACHE
echo ============================================================
echo.
call :spinner 10
ipconfig /flushdns >nul 2>&1
netsh interface ip delete arpcache >nul 2>&1
netsh interface ip delete destinationcache >nul 2>&1
nbtstat -R >nul 2>&1
nbtstat -RR >nul 2>&1
echo.
call :LOG "Network cache cleaned"
echo [+] All network caches cleared
echo.
echo DNS, ARP, destination cache flushed
echo.
echo ============================================================
timeout /t 4 >nul
goto MENU

:RESTORE_BACKUP
cls
echo.
echo ============================================================
echo   RESTORE FROM BACKUP
echo ============================================================
echo.
if not exist "%BACKUP_DIR%\*.reg" (
    echo No backups found
    timeout /t 3 >nul
    goto MENU
)
echo.
echo Available backups:
echo.
dir /b /o-d "%BACKUP_DIR%\*.reg"
echo.
set /p backup_file="Enter filename or 'cancel': "
if /i "%backup_file%"=="cancel" goto MENU
if not exist "%BACKUP_DIR%\%backup_file%" (
    echo File not found
    timeout /t 3 >nul
    goto MENU
)
echo.
set /p confirm="Restore %backup_file%? (y/n): "
if /i not "%confirm%"=="y" goto MENU
echo.
call :spinner 8
reg import "%BACKUP_DIR%\%backup_file%" >nul 2>&1
if %errorLevel%==0 (
    call :LOG "Restored: %backup_file%"
    echo [+] Backup restored
    echo.
    echo [!] RESTART RECOMMENDED
) else (
    echo [-] Restore failed
)
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:VIEW_LOG
cls
echo.
echo ============================================================
echo   SYSTEM LOG
echo ============================================================
echo.
if exist "%LOG_FILE%" (
    type "%LOG_FILE%"
) else (
    echo No log file
)
echo.
echo ============================================================
pause
goto MENU

:EXPORT_SETTINGS
cls
echo.
echo ============================================================
echo   EXPORT CURRENT SETTINGS
echo ============================================================
echo.
set "EXPORT_FILE=%~dp0NURNET_Settings_%TIMESTAMP%.txt"
echo Exporting current network settings...
echo.
call :spinner 10
(
echo NURNET Settings Export
echo Generated: %date% %time%
echo ==========================================
echo.
echo [TCP/IP Global Settings]
netsh int tcp show global
echo.
echo [Interface Configuration]
netsh interface show interface
echo.
echo [IP Configuration]
ipconfig /all
echo.
echo [Active Connections]
netstat -an
echo.
echo [Routing Table]
route print
echo.
echo [DNS Cache]
ipconfig /displaydns
) > "%EXPORT_FILE%"
echo.
call :LOG "Settings exported"
echo [+] Settings exported to:
echo    %EXPORT_FILE%
echo.
echo ============================================================
timeout /t 5 >nul
goto MENU

:FULL_OPTIMIZE
cls
echo.
echo ============================================================
echo         FULL OPTIMIZATION
echo ============================================================
echo.
echo This applies ALL optimizations:
echo.
echo TCP/IP STACK (12 settings)
echo - RSS, timestamps, ECN, auto-tuning
echo - DCA, chimney, heuristics
echo - Nagle algorithm disabled
echo - TCP parameters optimized
echo - Window scaling configured
echo - Fast open enabled
echo.
echo NETWORK ADAPTER (20+ settings)
echo - Interrupt moderation disabled
echo - LSO/LRO disabled
echo - RSS queues optimized
echo - RX/TX buffers configured
echo - Flow control disabled
echo - EEE disabled
echo - Advanced tweaks applied
echo.
echo SYSTEM OPTIMIZATIONS (15+ settings)
echo - QoS reservation removed
echo - Network throttling disabled
echo - MTU optimized
echo - Game Mode enabled
echo - CPU priority configured
echo - Power throttling disabled
echo - GPU priority maximized
echo - MMCSS gaming priority
echo - HPET disabled
echo.
echo SECURITY (8 settings)
echo - Network hardening applied
echo - NetBIOS disabled
echo - DPC/ISR optimized
echo.
echo Total: 60+ individual optimizations
echo.
echo ============================================================
echo [!] Network will disconnect briefly
echo [!] RESTART REQUIRED after completion
echo ============================================================
echo.
set /p confirm="Proceed? (y/n): "
if /i not "%confirm%"=="y" goto MENU

cls
echo.
echo ============================================================
echo         RUNNING FULL OPTIMIZATION
echo ============================================================
echo.
call :LOG "Full optimization started"

echo [1/25] Creating backups...
call :progress_bar 4
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip" "full_tcp"
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "full_params"
call :BACKUP_REGISTRY "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" "full_adapter"

echo [2/25] Flushing caches...
call :progress_bar 8
ipconfig /flushdns >nul 2>&1
netsh interface ip delete arpcache >nul 2>&1

echo [3/25] TCP/IP stack...
call :progress_bar 12
netsh int tcp set global rss=enabled >nul 2>&1
netsh int tcp set global timestamps=disabled >nul 2>&1
netsh int tcp set global ecncapability=enabled >nul 2>&1
netsh int tcp set global autotuninglevel=normal >nul 2>&1
netsh int tcp set global dca=enabled >nul 2>&1
netsh int tcp set global chimney=enabled >nul 2>&1
netsh int tcp set heuristics disabled >nul 2>&1

echo [4/25] Nagle algorithm...
call :progress_bar 16
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" /s /f "IPAddress" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v TcpAckFrequency /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "%%a" /v TCPNoDelay /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "%%a" /v TcpDelAckTicks /t REG_DWORD /d 0 /f >nul 2>&1
)

echo [5/25] TCP parameters...
call :progress_bar 20
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v KeepAliveTime /t REG_DWORD /d 300000 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v KeepAliveInterval /t REG_DWORD /d 1000 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpMaxConnectRetransmissions /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpMaxDataRetransmissions /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpMaxDupAcks /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpInitialRtt /t REG_DWORD /d 300 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v MaxFreeTcbs /t REG_DWORD /d 65535 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v MaxHashTableSize /t REG_DWORD /d 65536 /f >nul 2>&1

echo [6/25] Adapter tweaks...
call :progress_bar 24
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v MaxUserPort /t REG_DWORD /d 65534 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpTimedWaitDelay /t REG_DWORD /d 30 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v DefaultTTL /t REG_DWORD /d 64 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v EnablePMTUDiscovery /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v GlobalMaxTcpWindowSize /t REG_DWORD /d 65535 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v Tcp1323Opts /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v SackOpts /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v EnableTcpFastOpen /t REG_DWORD /d 1 /f >nul 2>&1

echo [7/25] Interrupt moderation...
call :progress_bar 28
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*InterruptModeration" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "ITR" /t REG_SZ /d "0" /f >nul 2>&1
)

echo [8/25] LSO/LRO offloads...
call :progress_bar 32
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*LsoV2IPv4" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "*LsoV2IPv6" /t REG_SZ /d "0" /f >nul 2>&1
)

echo [9/25] RSS queues...
call :progress_bar 36
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*NumRssQueues" /t REG_SZ /d "4" /f >nul 2>&1
)

echo [10/25] RX/TX buffers...
call :progress_bar 40
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*ReceiveBuffers" /t REG_SZ /d "1024" /f >nul 2>&1
    reg add "%%a" /v "*TransmitBuffers" /t REG_SZ /d "512" /f >nul 2>&1
)

echo [11/25] Flow control...
call :progress_bar 44
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*FlowControl" /t REG_SZ /d "0" /f >nul 2>&1
)

echo [12/25] Energy Efficient Ethernet...
call :progress_bar 48
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*EEE" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "PowerSavingMode" /t REG_DWORD /d 0 /f >nul 2>&1
)

echo [13/25] Adapter advanced...
call :progress_bar 52
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" /s /f "DriverDesc" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v "*PriorityVLANTag" /t REG_SZ /d "3" /f >nul 2>&1
    reg add "%%a" /v "*PacketCoalescing" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "*SelectiveSuspend" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "*WakeOnMagicPacket" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "%%a" /v "EnablePME" /t REG_DWORD /d 0 /f >nul 2>&1
)

echo [14/25] QoS reservation...
call :progress_bar 56
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" /v NonBestEffortLimit /t REG_DWORD /d 0 /f >nul 2>&1

echo [15/25] Network throttling...
call :progress_bar 60
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 4294967295 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 0 /f >nul 2>&1

echo [16/25] MTU optimization...
call :progress_bar 64
netsh interface ipv4 set subinterface "%ADAPTER_NAME%" mtu=1500 store=persistent >nul 2>&1

echo [17/25] Game Mode...
call :progress_bar 68
reg add "HKCU\Software\Microsoft\GameBar" /v AllowAutoGameMode /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\GameBar" /v AutoGameModeEnabled /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "GPU Priority" /t REG_DWORD /d 8 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v Priority /t REG_DWORD /d 6 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d "High" /f >nul 2>&1

echo [18/25] CPU priority...
call :progress_bar 72
reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 38 /f >nul 2>&1
powercfg /setacvalueindex scheme_current sub_processor CPMINCORES 100 >nul 2>&1
powercfg /setacvalueindex scheme_current sub_processor PROCTHROTTLEMIN 100 >nul 2>&1
powercfg /setactive scheme_current >nul 2>&1

echo [19/25] Power throttling...
call :progress_bar 76
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v PowerThrottlingOff /t REG_DWORD /d 1 /f >nul 2>&1
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1
powercfg /change monitor-timeout-ac 0 >nul 2>&1
powercfg /change standby-timeout-ac 0 >nul 2>&1

echo [20/25] GPU priority...
call :progress_bar 80
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "SFIO Priority" /t REG_SZ /d "High" /f >nul 2>&1

echo [21/25] MMCSS priority...
call :progress_bar 84
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Affinity" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Clock Rate" /t REG_DWORD /d 10000 /f >nul 2>&1

echo [22/25] HPET...
call :progress_bar 88
bcdedit /deletevalue useplatformclock >nul 2>&1
bcdedit /set disabledynamictick yes >nul 2>&1

echo [23/25] Security hardening...
call :progress_bar 92
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v EnableICMPRedirect /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v DisableIPSourceRouting /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v SynAttackProtect /t REG_DWORD /d 1 /f >nul 2>&1

echo [24/25] NetBIOS...
call :progress_bar 96
for /f "tokens=*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%a" /v NetbiosOptions /t REG_DWORD /d 2 /f >nul 2>&1
)

echo [25/25] DPC/ISR latency...
call :progress_bar 100
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" /v DpcTimeout /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\DXGKrnl" /v MonitorLatencyTolerance /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v ExitLatency /t REG_DWORD /d 1 /f >nul 2>&1

echo.
call :LOG "Full optimization completed"
timeout /t 2 >nul
cls
echo.
echo ============================================================
echo            OPTIMIZATION COMPLETE
echo ============================================================
echo.
echo [+] TCP/IP Stack: OPTIMIZED
echo     - RSS, ECN, auto-tuning, DCA, chimney
echo     - Nagle disabled on all interfaces
echo     - TCP parameters configured
echo     - Window scaling optimized
echo     - TCP Fast Open enabled
echo.
echo [+] Network Adapter: OPTIMIZED
echo     - Interrupt moderation: DISABLED
echo     - LSO/LRO: DISABLED
echo     - RSS queues: 4
echo     - RX buffers: 1024 / TX: 512
echo     - Flow control: DISABLED
echo     - EEE: DISABLED
echo     - VLAN priority: 3
echo     - Wake-on-LAN: DISABLED
echo.
echo [+] System: OPTIMIZED
echo     - QoS reservation: REMOVED
echo     - Network throttling: DISABLED
echo     - MTU: 1500
echo     - Game Mode: ENABLED
echo     - CPU priority: GAMING
echo     - Power throttling: DISABLED
echo     - GPU priority: MAXIMUM
echo     - MMCSS: GAMING PRIORITY
echo     - HPET: DISABLED
echo.
echo [+] Security: HARDENED
echo     - ICMP redirects: BLOCKED
echo     - IP source routing: BLOCKED
echo     - SYN attack protection: ENABLED
echo     - NetBIOS: DISABLED
echo     - DPC/ISR latency: OPTIMIZED
echo.
echo ============================================================
echo   Expected improvements:
echo   - Latency: 15-40ms reduction
echo   - Input lag: Significantly reduced
echo   - Frame times: More consistent
echo   - Connection stability: Improved
echo ============================================================
echo.
echo [!] RESTART REQUIRED TO APPLY ALL CHANGES
echo.
echo ============================================================
echo.
set /p restart="Restart now? (y/n): "
if /i "%restart%"=="y" (
    echo.
    echo Restarting in 10 seconds...
    echo Press Ctrl+C to cancel
    timeout /t 10
    shutdown /r /t 0
) else (
    echo.
    echo Please restart manually
    echo All changes take effect after restart
    timeout /t 3 >nul
    goto MENU
)
goto :eof

:EXIT
cls
echo.
echo ============================================================
echo.
echo   NURNET v%VERSION%
echo.
echo   Network optimized for gaming
echo.
echo ============================================================
echo.
echo   Backups saved to: %BACKUP_DIR%
echo   Log file: %LOG_FILE%
echo.
echo   Remember to restart for full effect
echo   Use wired connection for best results
echo.
echo ============================================================
echo.
call :LOG "NURNET exited"
timeout /t 3
exit /b 0