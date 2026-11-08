#!/bin/sh

set -e

# === Версия утилиты ===
VERSION="2.1.0"
VERSION_DATE="08-NOV-2026"
BASE_URL="https://raw.githubusercontent.com/cbfst/pr-passwall/main/package"
API_URL="https://codeberg.org/api/v1/repos/cbfst/pr-passwall/contents/package"
SCRIPT_URL="https://raw.githubusercontent.com/cbfst/pr-passwall/main/autopasswall.sh"
IRON_URL="https://codeberg.org/cbfst/pr-ironupdate/raw/branch/main/ironupdate.sh"
CONF_LANG="/etc/passwall_mgr.lang"

RED_BG='\033[41;37;1m'
GREEN='\033[32m'
BLUE='\033[34m'
YELLOW='\033[33m'
RESET='\033[0m'

APP_LANG=""
[ -f "$CONF_LANG" ] && APP_LANG=$(tr -d '\r\n ' < "$CONF_LANG" 2>/dev/null)
APP_LANG=${APP_LANG:-en}

load_lang_strings() {
    case "$APP_LANG" in
        ru)
            T_TITLE="PassWall Tunnel v1 | Авто-Установщик"
            T_SUBTITLE="Для роутеров OpenWrt v22+ / GL.iNet"
            T_CHECK_ROOT="ОШИБКА: Запустите скрипт от пользователя root!"
            T_CHECK_SPACE="Проверка свободного места на /overlay..."
            T_SPACE_OK="Свободно на /overlay: %s КБ"
            T_SPACE_LOW="Критически мало места на /overlay (%s КБ). Требуется минимум 15 МБ."
            T_NET_CHECK="Проверка подключения к сети..."
            T_NET_OK="Сеть доступна"
            T_NET_FAIL="Ошибка: Нет доступа к интернету. Проверьте WAN и DNS."
            T_GL_DETECT="Обнаружен роутер GL.iNet — проверка IronUpdate..."
            T_GL_INSTALLED="IronUpdate установлен (%s)"
            T_GL_ACTIVE="IronUpdate активен (язык: %s)"
            T_GL_SKIP="Стандартный OpenWrt — IronUpdate не требуется."
            T_REPO_CHECK="Проверка доступности репозитория и пакетов перед установкой..."
            T_REPO_FAIL="Критическая ошибка: файл компонента '%s' недоступен для загрузки!"
            T_REPO_HINT="Проверьте подключение роутера к интернету (кабель WAN, SIM-карту, Wi-Fi), DNS или доступность серверов Codeberg."
            T_REPO_OK="Все необходимые компоненты проверены и доступны для загрузки"
            T_AUDIT_COMP="Установка проверенных компонентов..."
            T_UPDATING="Обновление списков пакетов репозиториев..."
            T_DEPS_INSTALL="Проверка базовых зависимостей..."
            T_DEPS_OK="Зависимости проверены"
            T_DOWNLOADING="Загрузка %s..."
            T_DOWNLOAD_FAIL="Не удалось скачать %s после 3 попыток"
            T_INSTALLING="Установка %s..."
            T_INSTALL_OK="%s успешно установлен"
            T_INSTALL_SKIP="%s уже установлен и актуален (v%s), пропуск"
            T_INSTALL_FORCE="Конфликт зависимостей для %s, установка с force-флагами..."
            T_INSTALL_FAIL="Критическая ошибка: не удалось установить %s"
            T_CONFIGURING="Применение конфигурации PassWall (Global Proxy, Iptables)..."
            T_CONF_OK="Конфигурация применена"
            T_FIX_APPLY="Применение системных исправлений (zram, watchdog, лимиты памяти Xray)..."
            T_FIX_OK="Системные исправления применены"
            T_CLEANUP="Очистка временных файлов инсталлятора..."
            T_MANAGER_INST="Установка команды управления 'passwall'..."
            T_MANAGER_OK="Команда 'passwall' зарегистрирована"
            T_SUCCESS="Установка и настройка PassWall Tunnel успешно завершена!"
            T_REBOOTING="Перезагрузка роутера через 10 секунд (Ctrl+C для отмены)..."
            T_ALL_OK="Все компоненты PassWall актуальны и работают."
            T_CONFLICT_FIX="Удаление старого пакета xray-core для исключения конфликтов..."
            TXT_SVC_STARTED="Служба PassWall запущена."
            TXT_SVC_STOPPED="Служба PassWall остановлена."
            TXT_SVC_RESTARTED="Служба PassWall перезапущена."
            TXT_SVC_RELOADED="Конфигурация перезагружена."
            TXT_SVC_ENABLED="Автозапуск при старте системы включен."
            TXT_SVC_DISABLED="Автозапуск при старте системы выключен."
            TXT_LOG_EMPTY="Лог-файл пуст или отсутствует."
            TXT_CHECK_START="Проверка обновлений в репозитории..."
            TXT_MGR_UPDATING="Обновление менеджера PassWall (%s -> %s)..."
            TXT_CHECK_PKG="Проверка %s: установлена v%s, в репозитории v%s"
            TXT_PKG_UPTODATE="%s актуален (v%s), пропуск"
            TXT_PKG_UPDATED="Обновлено: %s (v%s -> v%s)"
            TXT_PKG_FAILED="Ошибка установки: %s"
            TXT_UP_TO_DATE="Все компоненты имеют актуальные версии."
            TXT_STOPPING="Остановка PassWall..."
            TXT_REMOVING_UI="Удаление интерфейса PassWall..."
            TXT_PURGING_ALL="Полная очистка PassWall, ядер и конфигураций..."
            TXT_PURGE_DONE="PassWall и зависимые пакеты полностью удалены."
            TXT_REMOVE_DONE="Интерфейс PassWall удален."
            TXT_LANG_SET="Язык переключен на: %s"
            TXT_HELP_TITLE="Управление службой:"
            TXT_HELP_DIAG="Диагностика и логи:"
            TXT_HELP_CONF="Конфигурация (UCI):"
            TXT_HELP_MAINT="Обновление и обслуживание:"
            TXT_H_START="Запустить службу проксирования"
            TXT_H_STOP="Остановить службу проксирования"
            TXT_H_RESTART="Перезапустить службу и правила маршрутизации"
            TXT_H_RELOAD="Перезагрузить настройки без перезапуска демона"
            TXT_H_ENABLE="Включить автозапуск при загрузке роутера"
            TXT_H_DISABLE="Выключить автозапуск при загрузке роутера"
            TXT_H_LOG="Показать основной лог службы PassWall"
            TXT_H_CORE="Показать лог бэкенд-ядра (Xray / Sing-box)"
            TXT_H_LOGREAD="Фильтр системного журнала по событиям PassWall"
            TXT_H_CONFIG="Вывести полную конфигурацию UCI passwall"
            TXT_H_STATUS="Статус главного переключателя (enabled / disabled)"
            TXT_H_RAW="Вывести содержимое /etc/config/passwall напрямую"
            TXT_H_UPDATE="Обновить PassWall, ядра и сам менеджер"
            TXT_H_LANG="Сменить язык менеджера (ru, en, es, de)"
            TXT_H_REMOVE="Удалить только интерфейс PassWall"
            TXT_H_PURGE="Полностью удалить PassWall, ядра и конфигурации"
            TXT_H_MGR="Показать это меню управления"
            TXT_MGR_UPDATED="Менеджер PassWall обновлен до актуальной версии (%s)."
            ;;
        es)
            T_TITLE="PassWall Tunnel v1 | Auto-Instalador"
            T_SUBTITLE="Para routers OpenWrt v22+ / GL.iNet"
            T_CHECK_ROOT="¡ERROR: Ejecute este script como root!"
            T_CHECK_SPACE="Comprobando espacio libre en /overlay..."
            T_SPACE_OK="Espacio libre en /overlay: %s KB"
            T_SPACE_LOW="Espacio insuficiente en /overlay (%s KB). Se requieren al menos 15MB."
            T_NET_CHECK="Comprobando conexión a Internet..."
            T_NET_OK="Red disponible"
            T_NET_FAIL="Error: Sin conexión a Internet."
            T_GL_DETECT="Router GL.iNet detectado — comprobando IronUpdate..."
            T_GL_INSTALLED="IronUpdate instalado (%s)"
            T_GL_ACTIVE="IronUpdate activo (idioma: %s)"
            T_GL_SKIP="OpenWrt estándar — omitiendo IronUpdate."
            T_REPO_CHECK="Comprobando disponibilidad del repositorio y paquetes..."
            T_REPO_FAIL="Error crítico: ¡El archivo del componente '%s' no está disponible para descargar!"
            T_REPO_HINT="Compruebe la conexión a Internet del router (cable WAN, tarjeta SIM, Wi-Fi), DNS o el repositorio de Codeberg."
            T_REPO_OK="Todos los componentes necesarios están disponibles para descargar"
            T_AUDIT_COMP="Instalando componentes verificados..."
            T_UPDATING="Actualizando listas de paquetes..."
            T_DEPS_INSTALL="Comprobando dependencias del sistema..."
            T_DEPS_OK="Dependencias verificadas"
            T_DOWNLOADING="Descargando %s..."
            T_DOWNLOAD_FAIL="Fallo al descargar %s"
            T_INSTALLING="Instalando %s..."
            T_INSTALL_OK="%s instalado correctamente"
            T_INSTALL_SKIP="%s ya está instalado (v%s), omitiendo"
            T_INSTALL_FORCE="Conflicto de dependencias en %s, forzando instalación..."
            T_INSTALL_FAIL="Error crítico: No se pudo instalar %s"
            T_CONFIGURING="Aplicando configuración de PassWall (Global, Iptables)..."
            T_CONF_OK="Configuración aplicada"
            T_FIX_APPLY="Aplicando correcciones del sistema (zram, watchdog, límites de memoria de Xray)..."
            T_FIX_OK="Correcciones del sistema aplicadas"
            T_CLEANUP="Limpiando archivos temporales..."
            T_MANAGER_INST="Instalando gestor de comandos 'passwall'..."
            T_MANAGER_OK="Comando 'passwall' registrado"
            T_SUCCESS="¡Instalación y configuración de PassWall completada!"
            T_REBOOTING="Reiniciando el router en 10 segundos..."
            T_ALL_OK="Todos los componentes están actualizados."
            T_CONFLICT_FIX="Eliminando paquete obsoleto xray-core para evitar conflictos..."
            TXT_SVC_STARTED="Servicio PassWall iniciado."
            TXT_SVC_STOPPED="Servicio PassWall detenido."
            TXT_SVC_RESTARTED="Servicio PassWall reiniciado."
            TXT_SVC_RELOADED="Configuración recargada."
            TXT_SVC_ENABLED="Inicio automático activado."
            TXT_SVC_DISABLED="Inicio automático desactivado."
            TXT_LOG_EMPTY="El archivo de registro está vacío o no existe."
            TXT_CHECK_START="Comprobando actualizaciones en el repositorio..."
            TXT_MGR_UPDATING="Actualizando gestor PassWall (%s -> %s)..."
            TXT_CHECK_PKG="Comprobando %s: instalado v%s, disponible v%s"
            TXT_PKG_UPTODATE="%s está actualizado (v%s), omitiendo"
            TXT_PKG_UPDATED="Actualizado: %s (v%s -> v%s)"
            TXT_PKG_FAILED="Error al instalar: %s"
            TXT_UP_TO_DATE="Todos los componentes están actualizados."
            TXT_STOPPING="Deteniendo PassWall..."
            TXT_REMOVING_UI="Eliminando interfaz de PassWall..."
            TXT_PURGING_ALL="Eliminación completa de PassWall, núcleos y configuraciones..."
            TXT_PURGE_DONE="PassWall y paquetes dependientes eliminados por completo."
            TXT_REMOVE_DONE="Interfaz de PassWall eliminada."
            TXT_LANG_SET="Idioma cambiado a: %s"
            TXT_HELP_TITLE="Control del servicio:"
            TXT_HELP_DIAG="Diagnóstico y registros:"
            TXT_HELP_CONF="Configuración (UCI):"
            TXT_HELP_MAINT="Mantenimiento y actualización:"
            TXT_H_START="Iniciar servicio proxy de PassWall"
            TXT_H_STOP="Detener servicio proxy de PassWall"
            TXT_H_RESTART="Reiniciar servicio y reglas de enrutamiento"
            TXT_H_RELOAD="Recargar configuración sin reiniciar el demonio"
            TXT_H_ENABLE="Activar inicio automático al encender el router"
            TXT_H_DISABLE="Desactivar inicio automático"
            TXT_H_LOG="Mostrar registro principal del servicio PassWall"
            TXT_H_CORE="Mostrar registro del núcleo backend (Xray / Sing-box)"
            TXT_H_LOGREAD="Filtrar registro del sistema por eventos de PassWall"
            TXT_H_CONFIG="Mostrar configuración completa UCI de passwall"
            TXT_H_STATUS="Estado del interruptor principal (habilitado / deshabilitado)"
            TXT_H_RAW="Mostrar contenido directo de /etc/config/passwall"
            TXT_H_UPDATE="Actualizar PassWall, núcleos y gestor"
            TXT_H_LANG="Cambiar idioma del gestor (ru, en, es, de)"
            TXT_H_REMOVE="Eliminar solo la interfaz PassWall"
            TXT_H_PURGE="Purgar completamente PassWall, núcleos y configuraciones"
            TXT_H_MGR="Mostrar este menú de gestión"
            TXT_MGR_UPDATED="Gestor PassWall actualizado a la versión %s."
            ;;
        de)
            T_TITLE="PassWall Tunnel v1 | Auto-Installer"
            T_SUBTITLE="Für OpenWrt v22+ / GL.iNet Router"
            T_CHECK_ROOT="FEHLER: Führen Sie das Skript als root aus!"
            T_CHECK_SPACE="Prüfe freien Speicherplatz auf /overlay..."
            T_SPACE_OK="Freier Speicher auf /overlay: %s KB"
            T_SPACE_LOW="Kritisch: Zu wenig Speicherplatz auf /overlay (%s KB)."
            T_NET_CHECK="Prüfe Internetverbindung..."
            T_NET_OK="Netzwerk verfügbar"
            T_NET_FAIL="Fehler: Keine Internetverbindung vorhanden."
            T_GL_DETECT="GL.iNet-Router erkannt — prüfe IronUpdate..."
            T_GL_INSTALLED="IronUpdate installiert (%s)"
            T_GL_ACTIVE="IronUpdate aktiv (Sprache: %s)"
            T_GL_SKIP="Standard OpenWrt — IronUpdate wird übersprungen."
            T_REPO_CHECK="Prüfe Erreichbarkeit von Repository und Paketen..."
            T_REPO_FAIL="Kritischer Fehler: Komponentendatei '%s' ist nicht zum Download verfügbar!"
            T_REPO_HINT="Prüfen Sie die Internetverbindung des Routers (WAN-Kabel, SIM-Karte, WLAN), DNS oder Codeberg-Erreichbarkeit."
            T_REPO_OK="Alle benötigten Komponenten sind zum Download verfügbar"
            T_AUDIT_COMP="Installiere geprüfte Komponenten..."
            T_UPDATING="Aktualisiere Paketlisten..."
            T_DEPS_INSTALL="Prüfe Systemabhängigkeiten..."
            T_DEPS_OK="Abhängigkeiten geprüft"
            T_DOWNLOADING="Lade %s herunter..."
            T_DOWNLOAD_FAIL="Download von %s fehlgeschlagen"
            T_INSTALLING="Installiere %s..."
            T_INSTALL_OK="%s erfolgreich installiert"
            T_INSTALL_SKIP="%s ist bereits installiert (v%s), übersprungen"
            T_INSTALL_FORCE="Abhängigkeitskonflikt bei %s, erzwinge Installation..."
            T_INSTALL_FAIL="Kritischer Fehler: Installation von %s fehlgeschlagen"
            T_CONFIGURING="Wende PassWall-Konfiguration an (Global, Iptables)..."
            T_CONF_OK="Konfiguration angewendet"
            T_FIX_APPLY="Wende Systemkorrekturen an (zram, Watchdog, Xray-Speicherlimits)..."
            T_FIX_OK="Systemkorrekturen angewendet"
            T_CLEANUP="Bereinige temporäre Installationsdateien..."
            T_MANAGER_INST="Installiere 'passwall' Befehls-Manager..."
            T_MANAGER_OK="Befehl 'passwall' registriert"
            T_SUCCESS="PassWall Tunnel Setup erfolgreich abgeschlossen!"
            T_REBOOTING="Router-Neustart in 10 Sekunden..."
            T_ALL_OK="Alle Komponenten sind aktuell."
            T_CONFLICT_FIX="Entferne altes xray-core Paket zur Konfliktvermeidung..."
            TXT_SVC_STARTED="PassWall-Dienst gestartet."
            TXT_SVC_STOPPED="PassWall-Dienst gestoppt."
            TXT_SVC_RESTARTED="PassWall-Dienst neu gestartet."
            TXT_SVC_RELOADED="Konfiguration neu geladen."
            TXT_SVC_ENABLED="Autostart beim Booten aktiviert."
            TXT_SVC_DISABLED="Autostart beim Booten deaktiviert."
            TXT_LOG_EMPTY="Protokolldatei ist leer oder nicht vorhanden."
            TXT_CHECK_START="Prüfe Updates im Repository..."
            TXT_MGR_UPDATING="Aktualisiere PassWall-Manager (%s -> %s)..."
            TXT_CHECK_PKG="Prüfe %s: installiert v%s, im Repository v%s"
            TXT_PKG_UPTODATE="%s ist aktuell (v%s), übersprungen"
            TXT_PKG_UPDATED="Aktualisiert: %s (v%s -> v%s)"
            TXT_PKG_FAILED="Fehler beim Installieren von %s"
            TXT_UP_TO_DATE="Alle Komponenten sind auf dem neuesten Stand."
            TXT_STOPPING="PassWall wird gestoppt..."
            TXT_REMOVING_UI="PassWall-Oberfläche wird entfernt..."
            TXT_PURGING_ALL="Vollständige Entfernung von PassWall, Cores und Konfigurationen..."
            TXT_PURGE_DONE="PassWall und zugehörige Pakete vollständig entfernt."
            TXT_REMOVE_DONE="PassWall-Oberfläche entfernt."
            TXT_LANG_SET="Sprache geändert auf: %s"
            TXT_HELP_TITLE="Dienststeuerung:"
            TXT_HELP_DIAG="Diagnose & Protokolle:"
            TXT_HELP_CONF="Konfiguration (UCI):"
            TXT_HELP_MAINT="Wartung & Aktualisierung:"
            TXT_H_START="PassWall-Proxy-Dienst starten"
            TXT_H_STOP="PassWall-Proxy-Dienst stoppen"
            TXT_H_RESTART="Dienst und Routing-Regeln neu starten"
            TXT_H_RELOAD="Konfiguration neu laden ohne Daemon-Neustart"
            TXT_H_ENABLE="Autostart beim Systemstart aktivieren"
            TXT_H_DISABLE="Autostart beim Systemstart deaktivieren"
            TXT_H_LOG="Hauptprotokoll von PassWall anzeigen"
            TXT_H_CORE="Protokoll des Backend-Cores (Xray / Sing-box) anzeigen"
            TXT_H_LOGREAD="Systemprotokoll nach PassWall-Ereignissen filtern"
            TXT_H_CONFIG="Vollständige UCI-PassWall-Konfiguration ausgeben"
            TXT_H_STATUS="Status des Hauptschalters anzeigen (aktiv / inaktiv)"
            TXT_H_RAW="Inhalt von /etc/config/passwall direkt anzeigen"
            TXT_H_UPDATE="PassWall, Cores und den Manager aktualisieren"
            TXT_H_LANG="Sprache des Managers ändern (ru, en, es, de)"
            TXT_H_REMOVE="Nur PassWall-Oberfläche entfernen"
            TXT_H_PURGE="PassWall, Cores und Konfigurationen vollständig löschen"
            TXT_H_MGR="Dieses Menü anzeigen"
            TXT_MGR_UPDATED="PassWall-Manager wurde auf Version %s aktualisiert."
            ;;
        *)
            T_TITLE="PassWall Tunnel v1 | Auto-Installer"
            T_SUBTITLE="For OpenWrt v22+ / GL.iNet Routers"
            T_CHECK_ROOT="ERROR: Run this script as root!"
            T_CHECK_SPACE="Checking free space on /overlay..."
            T_SPACE_OK="Free overlay space: %s KB"
            T_SPACE_LOW="Critical: low space on /overlay (%s KB). At least 15MB required."
            T_NET_CHECK="Checking Internet connectivity..."
            T_NET_OK="Network is online"
            T_NET_FAIL="Error: No internet connection. Check WAN/DNS."
            T_GL_DETECT="GL.iNet router detected — verifying IronUpdate..."
            T_GL_INSTALLED="IronUpdate installed (%s)"
            T_GL_ACTIVE="IronUpdate is active (language: %s)"
            T_GL_SKIP="Standard OpenWrt environment — skipping IronUpdate."
            T_REPO_CHECK="Checking repository and package availability before setup..."
            T_REPO_FAIL="Critical error: component file '%s' is not available for download!"
            T_REPO_HINT="Check router Internet connection (WAN cable, SIM card, Wi-Fi), DNS, or Codeberg repository availability."
            T_REPO_OK="All required components are verified and available for download"
            T_AUDIT_COMP="Installing verified components..."
            T_UPDATING="Updating package lists..."
            T_DEPS_INSTALL="Verifying core dependencies..."
            T_DEPS_OK="Dependencies verified"
            T_DOWNLOADING="Downloading %s..."
            T_DOWNLOAD_FAIL="Failed to download %s after 3 attempts"
            T_INSTALLING="Installing %s..."
            T_INSTALL_OK="%s installed successfully"
            T_INSTALL_SKIP="%s is already installed (v%s), skipping"
            T_INSTALL_FORCE="Dependency conflict on %s, applying force flags..."
            T_INSTALL_FAIL="Critical error: Failed to install %s"
            T_CONFIGURING="Applying PassWall baseline configuration (Global mode, Iptables)..."
            T_CONF_OK="Configuration applied"
            T_FIX_APPLY="Applying system fixes (zram, watchdog, Xray memory limits)..."
            T_FIX_OK="System fixes applied"
            T_CLEANUP="Cleaning temporary installation files..."
            T_MANAGER_INST="Installing 'passwall' command manager..."
            T_MANAGER_OK="Registered 'passwall' command"
            T_SUCCESS="PassWall Tunnel setup completed successfully!"
            T_REBOOTING="Rebooting router in 10 seconds (Ctrl+C to abort)..."
            T_ALL_OK="All PassWall components are up to date."
            T_CONFLICT_FIX="Removing old legacy xray-core package to prevent conflicts..."
            TXT_SVC_STARTED="PassWall service started."
            TXT_SVC_STOPPED="PassWall service stopped."
            TXT_SVC_RESTARTED="PassWall service restarted."
            TXT_SVC_RELOADED="Configuration reloaded."
            TXT_SVC_ENABLED="Boot autostart enabled."
            TXT_SVC_DISABLED="Boot autostart disabled."
            TXT_LOG_EMPTY="Log file is empty or missing."
            TXT_CHECK_START="Checking remote repository for updates..."
            TXT_MGR_UPDATING="Updating PassWall Manager (%s -> %s)..."
            TXT_CHECK_PKG="Checking %s: installed v%s, available v%s"
            TXT_PKG_UPTODATE="%s is up to date (v%s), skipping"
            TXT_PKG_UPDATED="Updated: %s (v%s -> v%s)"
            TXT_PKG_FAILED="Failed to install: %s"
            TXT_UP_TO_DATE="All components are up to date."
            TXT_STOPPING="Stopping PassWall..."
            TXT_REMOVING_UI="Removing PassWall interface..."
            TXT_PURGING_ALL="Purging PassWall, cores and configurations..."
            TXT_PURGE_DONE="PassWall and all associated packages completely purged."
            TXT_REMOVE_DONE="PassWall interface removed."
            TXT_LANG_SET="Language set to: %s"
            TXT_HELP_TITLE="Service Controls:"
            TXT_HELP_DIAG="Diagnostics & Logs:"
            TXT_HELP_CONF="Configuration (UCI):"
            TXT_HELP_MAINT="Updates & Maintenance:"
            TXT_H_START="Start PassWall proxy service"
            TXT_H_STOP="Stop PassWall proxy service"
            TXT_H_RESTART="Restart PassWall service and routing rules"
            TXT_H_RELOAD="Reload configuration without restarting daemon"
            TXT_H_ENABLE="Enable autostart on system boot"
            TXT_H_DISABLE="Disable autostart on system boot"
            TXT_H_LOG="Display main PassWall service log"
            TXT_H_CORE="Display backend core (Xray / Sing-box) log"
            TXT_H_LOGREAD="Filter system log for PassWall events"
            TXT_H_CONFIG="Dump full UCI passwall configuration"
            TXT_H_STATUS="Show main switch state (enabled / disabled)"
            TXT_H_RAW="Show /etc/config/passwall file content"
            TXT_H_UPDATE="Check and update PassWall, cores and manager"
            TXT_H_LANG="Change CLI manager language (ru, en, es, de)"
            TXT_H_REMOVE="Remove PassWall interface only"
            TXT_H_PURGE="Completely purge PassWall, Cores and configurations"
            TXT_H_MGR="Show this management menu"
            TXT_MGR_UPDATED="PassWall manager updated to version %s."
            ;;
    esac
}

load_lang_strings

print_ok()   { printf "${GREEN}[OK]${RESET} %s\n" "$1"; }
print_err()  { printf "${RED_BG}[ERROR]${RESET} %s\n" "$1" >&2; }
print_info() { printf "${YELLOW}[...]${RESET} %s\n" "$1"; }
die()        { print_err "$1"; exit 1; }

banner() {
    printf "${BLUE}==============================================================================${RESET}\n"
    printf "${GREEN} CyberFantomo Security Technologies :: %s${RESET}\n" "$T_TITLE"
    printf "${YELLOW} Version: %s [%s] | %s${RESET}\n" "$VERSION" "$VERSION_DATE" "$T_SUBTITLE"
    printf "${BLUE}==============================================================================${RESET}\n"
    echo
}

safe_clean_tmp() {
    rm -f /tmp/*.ipk /tmp/*.tmp /tmp/cb_pkg.* /tmp/.probe.* 2>/dev/null || true
    sync
}

fetch_to() {
    URL="$1"; OUT="$2"
    ATTEMPTS=1
    while [ "$ATTEMPTS" -le 3 ]; do
        rm -f "$OUT"
        if command -v curl >/dev/null 2>&1; then
            curl -fsSLk --connect-timeout 10 --max-time 180 -o "$OUT" "$URL" 2>/dev/null
            [ -s "$OUT" ] && return 0
        fi
        if command -v uclient-fetch >/dev/null 2>&1; then
            uclient-fetch -4 -T 25 --no-check-certificate -q -O "$OUT" "$URL" 2>/dev/null
            [ -s "$OUT" ] && return 0
        fi
        if command -v wget >/dev/null 2>&1; then
            wget --no-check-certificate -q -O "$OUT" "$URL" 2>/dev/null
            [ -s "$OUT" ] && return 0
        fi
        ATTEMPTS=$((ATTEMPTS + 1))
        sleep 2
    done
    rm -f "$OUT"
    return 1
}

# Быстрая проверка доступности конкретного URL без повторного скачивания гигабайт
check_url_reachable() {
    URL="$1"
    if command -v curl >/dev/null 2>&1; then
        if curl -fsSLk -I --connect-timeout 6 --max-time 10 "$URL" 2>/dev/null | grep -qiE 'HTTP/.* (200|301|302)'; then
            return 0
        fi
        if curl -fsSLk -r 0-50 --connect-timeout 6 --max-time 10 -o /dev/null "$URL" 2>/dev/null; then
            return 0
        fi
    fi
    TMP_PROBE="/tmp/.probe.$$"
    rm -f "$TMP_PROBE"
    if fetch_to "$URL" "$TMP_PROBE"; then
        if [ -s "$TMP_PROBE" ]; then
            rm -f "$TMP_PROBE"
            return 0
        fi
    fi
    rm -f "$TMP_PROBE"
    return 1
}

is_glinet() {
    [ -f /etc/glversion ] && return 0
    [ -f /etc/config/glconfig ] && return 0
    grep -qi 'gl-inet\|gl\.inet' /etc/openwrt_release 2>/dev/null && return 0
    grep -qi 'GL-\|GL\.iNet' /tmp/sysinfo/model 2>/dev/null && return 0
    grep -qi 'gl-inet' /etc/opkg/distfeeds.conf 2>/dev/null && return 0
    return 1
}

pkg_installed() {
    opkg list-installed 2>/dev/null | awk -v p="$1" '$1 == p {found=1} END {exit !found}'
}

pkg_installed_ver() {
    opkg list-installed 2>/dev/null | awk -v p="$1" '$1 == p {print $3; exit}'
}

extract_version() {
    echo "$1" | grep -o '_[0-9][0-9a-zA-Z._-]*_' | head -n1 | tr -d '_'
}

# Поиск файла с кэшированием индекса API (чтобы не спамить Codeberg запросами)
get_latest_remote_pkg() {
    KEYWORD="$1"
    TMP_JSON="/tmp/cb_pkg.$$"
    if [ ! -s "$TMP_JSON" ]; then
        if ! fetch_to "$API_URL" "$TMP_JSON"; then
            rm -f "$TMP_JSON"
            return 1
        fi
    fi
    BEST_FILE=""
    MAX_V=""
    for F in $(grep -o '"name":"[^"]*"' "$TMP_JSON" | cut -d'"' -f4 | grep -i "$KEYWORD" | grep '\.ipk$'); do
        V=$(extract_version "$F")
        [ -z "$V" ] && continue
        if [ -z "$MAX_V" ]; then
            MAX_V="$V"; BEST_FILE="$F"
        else
            HIGHER=$(printf "%s\n%s\n" "$MAX_V" "$V" | sort -V | tail -n1)
            if [ "$V" = "$HIGHER" ] && [ "$V" != "$MAX_V" ]; then
                MAX_V="$V"; BEST_FILE="$F"
            fi
        fi
    done
    [ -n "$BEST_FILE" ] && echo "$BEST_FILE"
    return 0
}

pkg_name_from_file() {
    basename "$1" .ipk | sed 's/^22\.03-_//' | cut -d'_' -f1
}

opkg_install_ipk() {
    ARCH_FLAG=""
    opkg --help 2>&1 | grep -q 'force-architecture' && ARCH_FLAG="--force-architecture"
    OUT=$(IRON_WRAP=1 opkg install --force-overwrite "$1" 2>&1)
    RC=$?
    if [ $RC -ne 0 ]; then
        OUT=$(IRON_WRAP=1 opkg install --force-overwrite --force-depends $ARCH_FLAG "$1" 2>&1)
        RC=$?
    fi
    case "$OUT" in
        *"is up to date"*) return 2 ;;
    esac
    return $RC
}

remove_alternatives() {
    NEW_NAME="$1"
    KEYWORD="$2"
    for ALT in $(opkg list-installed 2>/dev/null | awk -v k="$KEYWORD" -v n="$NEW_NAME" '$1 ~ k && $1 != n && $1 !~ /i18n/ {print $1}'); do
        IRON_WRAP=1 opkg remove --force-depends "$ALT" >/dev/null 2>&1 || true
    done
}

CHANGES_MADE=0

install_smart_pkg() {
    KEYWORD="$1"
    FALLBACK_FILE="$2"
    DISPLAY_NAME="$3"

    FILE=""
    get_latest_remote_pkg "$KEYWORD" >/tmp/.lw.$$ 2>/dev/null && FILE=$(cat /tmp/.lw.$$)
    rm -f /tmp/.lw.$$
    [ -z "$FILE" ] && FILE="$FALLBACK_FILE"

    REMOTE_V=$(extract_version "$FILE" | tr -d '\r\n ')
    NEW_PKG_NAME=$(pkg_name_from_file "$FILE")
    LOCAL_V=$(pkg_installed_ver "$NEW_PKG_NAME" | tr -d '\r\n ')

    if [ -n "$LOCAL_V" ] && [ -n "$REMOTE_V" ]; then
        if [ "$LOCAL_V" = "$REMOTE_V" ]; then
            print_info "$(printf "$T_INSTALL_SKIP" "$DISPLAY_NAME" "$LOCAL_V")"
            return 0
        fi
        MAX_V=$(printf "%s\n%s\n" "$LOCAL_V" "$REMOTE_V" | sort -V | tail -n1)
        if [ "$LOCAL_V" = "$MAX_V" ]; then
            print_info "$(printf "$T_INSTALL_SKIP" "$DISPLAY_NAME" "$LOCAL_V")"
            return 0
        fi
    fi

    TARGET="/tmp/$FILE"
    if [ ! -s "$TARGET" ]; then
        print_info "$(printf "$T_DOWNLOADING" "$FILE")"
        if ! fetch_to "$BASE_URL/$FILE" "$TARGET"; then
            die "$(printf "$T_DOWNLOAD_FAIL" "$FILE")"
        fi
    fi

    print_info "$(printf "$T_INSTALLING" "$DISPLAY_NAME")"
    remove_alternatives "$NEW_PKG_NAME" "$KEYWORD"
    set +e
    opkg_install_ipk "$TARGET"
    IRC=$?
    set -e
    rm -f "$TARGET"

    if [ $IRC -eq 2 ]; then
        print_info "$(printf "$T_INSTALL_SKIP" "$DISPLAY_NAME" "$REMOTE_V")"
        return 0
    fi
    if [ $IRC -eq 0 ]; then
        print_ok "$(printf "$T_INSTALL_OK" "$DISPLAY_NAME")"
        CHANGES_MADE=1
        return 0
    fi
    die "$(printf "$T_INSTALL_FAIL" "$DISPLAY_NAME")"
}

# ==============================================================================
# SYSTEM FIXES  (applied on install and on update)
# ==============================================================================

# --- plain setup (no patching of package files) ------------------------------
setup_resilience() {
    # swap via zram (128MB RAM devices -> prevents OOM kills of the proxy core)
    if ! opkg list-installed 2>/dev/null | grep -q '^zram-swap '; then
        opkg install kmod-zram zram-swap >/dev/null 2>&1 || true
    fi
    if [ -x /etc/init.d/zram ]; then
        FM=$(uci -q get system.@system[0].zram_size_mb 2>/dev/null) || true
        [ "$FM" = "128" ] || { uci -q set system.@system[0].zram_size_mb=128; uci -q commit system; } || true
        [ -L /etc/rc.d/S15zram ] || /etc/init.d/zram enable >/dev/null 2>&1 || true
        CUR=$(awk '/zram/{print $3}' /proc/swaps 2>/dev/null)
        if [ "${CUR:-0}" -lt 120000 ] 2>/dev/null; then
            /etc/init.d/zram stop  >/dev/null 2>&1 || true
            sleep 1
            /etc/init.d/zram start >/dev/null 2>&1 || true
            sleep 1
        fi
    fi

    # make the kernel actually use the swap
    grep -q 'vm.swappiness' /etc/sysctl.conf 2>/dev/null || echo 'vm.swappiness=100' >> /etc/sysctl.conf
    sysctl -w vm.swappiness=100 >/dev/null 2>&1 || true

    # helper modules used by the transparent proxy
    if ! opkg list-installed 2>/dev/null | grep -q '^iptables-mod-socket '; then
        opkg install iptables-mod-socket iptables-mod-iprange >/dev/null 2>&1 || true
    fi

    # debounced restart helper (used by the hotplug patch below)
    cat > /usr/bin/pw-restart.sh <<'EOS' || true
#!/bin/sh
STAMP=/var/run/passwall.last_restart
NOW=$(date +%s); LAST=$(cat "$STAMP" 2>/dev/null || echo 0)
[ $((NOW - LAST)) -lt 45 ] && exit 0
echo "$NOW" > "$STAMP"
/etc/init.d/passwall restart >/dev/null 2>&1 &
EOS
    chmod +x /usr/bin/pw-restart.sh 2>/dev/null || true

    # health watchdog: full passwall restart (rebuilds iptables), not a bare respawn
    cat > /usr/bin/psw-watchdog.sh <<'EOS' || true
#!/bin/sh
# PassWall watchdog (autopasswall >= 2.1.0)
# Restarts passwall only when the proxy core is gone or the tunnel has really
# been down for several minutes. A slow mobile link drops single probes all the
# time; restarting on two misses turned that into a restart storm.
LOG=/root/passwall-watchdog.log
UP=$(awk '{print int($1)}' /proc/uptime 2>/dev/null || echo 9999)
[ "$UP" -lt 180 ] && exit 0
[ "$(uci -q get passwall.@global[0].enabled 2>/dev/null)" = "1" ] || exit 0
[ -n "$(uci -q get passwall.@global[0].node 2>/dev/null)" ] || exit 0

# no uplink -> do NOT restart passwall, just keep the gate closed
if ! ip route show default 2>/dev/null | grep -q .; then
	echo "$(date '+%F %T') no uplink (no default route) -> not restarting passwall" >> "$LOG"
	[ -x /usr/share/passwall-gate.sh ] && /usr/share/passwall-gate.sh close >/dev/null 2>&1
	exit 0
fi

TIMEOUT=${PSW_WD_TIMEOUT:-12}
LIMIT=${PSW_WD_STRIKES:-4}
COOLDOWN_PROBE=${PSW_WD_COOLDOWN:-900}
COOLDOWN_CORE=${PSW_WD_CORE_COOLDOWN:-90}
PROBE1=${PSW_WD_URL:-https://www.google.com/generate_204}
PROBE2=${PSW_WD_URL2:-https://www.gstatic.com/generate_204}
STRIKES=/tmp/psw_watchdog.strikes
STAMP=/var/run/passwall.last_restart
NOW=$(date +%s); LAST=$(cat "$STAMP" 2>/dev/null || echo 0)
forced=0; cooldown=$COOLDOWN_CORE

probe_ok() {
	for u in "$PROBE1" "$PROBE2"; do
		[ -n "$u" ] || continue
		curl -s -o /dev/null --connect-timeout "$TIMEOUT" -m "$TIMEOUT" \
			-x socks5h://127.0.0.1:1070 "$u?cb=$NOW" >/dev/null 2>&1 && return 0
	done
	return 1
}

core=0
pgrep -f "/tmp/etc/passwall/bin/xray" >/dev/null 2>&1 && core=1
pgrep -f "/tmp/etc/passwall/bin/sing-box" >/dev/null 2>&1 && core=1
if [ "$core" = 0 ]; then
	forced=1; msg="proxy core not running"
elif ! probe_ok; then
	s=$(cat "$STRIKES" 2>/dev/null || echo 0); s=$((s+1)); echo "$s" > "$STRIKES"
	msg="probe FAIL (strike $s/$LIMIT)"
	if [ "$s" -ge "$LIMIT" ]; then forced=1; cooldown=$COOLDOWN_PROBE; fi
else
	echo 0 > "$STRIKES"; msg="probe ok"
fi

if [ "$forced" = 1 ]; then
	if [ $((NOW - LAST)) -lt "$cooldown" ]; then
		echo "$(date '+%F %T') $msg -> skip (cooldown)" >> "$LOG"
		exit 0
	fi
	echo "$NOW" > "$STAMP"
	echo "$(date '+%F %T') $msg -> RESTART" >> "$LOG"
	[ -x /usr/share/passwall-gate.sh ] && /usr/share/passwall-gate.sh close >/dev/null 2>&1
	/etc/init.d/passwall restart >/dev/null 2>&1
	echo 0 > "$STRIKES"
else
	echo "$(date '+%F %T') $msg" >> "$LOG"
fi

tail -n 300 "$LOG" > "$LOG.tmp" 2>/dev/null && mv "$LOG.tmp" "$LOG"
exit 0
EOS
    chmod +x /usr/bin/psw-watchdog.sh 2>/dev/null || true

    # schedule the watchdog + periodic zram compaction
    touch /etc/crontabs/root 2>/dev/null || true
    grep -q 'psw-watchdog' /etc/crontabs/root || echo "*/2 * * * * /usr/bin/psw-watchdog.sh >/dev/null 2>&1" >> /etc/crontabs/root
    grep -q 'zram compact'  /etc/crontabs/root || echo "17 */6 * * * /etc/init.d/zram compact >/dev/null 2>&1" >> /etc/crontabs/root
    /etc/init.d/cron restart >/dev/null 2>&1 || true
}

# --- patch: xray GOGC/GOMEMLIMIT (keeps the heap small on low-RAM devices) ---
# introduced in v2.0.1
# NOTE: init.d/passwall runs app.sh directly, so the exec bit MUST survive.
patch_xray_gomem() {
    F=/usr/share/passwall/app.sh
    [ -f "$F" ] || return 0
    grep -q 'psw-fix-2.0.1' "$F" && { chmod 755 "$F" 2>/dev/null || true; return 0; }
    cp "$F" "$F.psw-bak" 2>/dev/null || true
    awk '
      /export SS_SYSTEM_DNS_RESOLVER_FORCE_BUILTIN=1/ && !done {
        print
        print "\texport GOGC=30          # psw-fix-2.0.1"
        print "\texport GOMEMLIMIT=48MiB # psw-fix-2.0.1"
        done=1
        next
      }
      { print }
    ' "$F" > "$F.psw-new" || return 0
    # cat-in-place keeps inode + permissions (mv would reset 755 -> 644)
    cat "$F.psw-new" > "$F"
    rm -f "$F.psw-new"
    chmod 755 "$F" 2>/dev/null || true
}

# --- patch: debounced passwall restart on WAN ifup (kills the restart storm) ---
# introduced in v2.0.1
patch_hotplug_debounce() {
    F=/etc/hotplug.d/iface/98-passwall
    [ -f "$F" ] || return 0
    grep -q 'pw-restart' "$F" && return 0
    cp "$F" "$F.psw-bak" 2>/dev/null || true
    sed -i 's#/etc/init.d/${CONFIG} restart >/dev/null 2>&1 &#/usr/bin/pw-restart.sh >/dev/null 2>\&1 \&#' "$F" || true
}


# ==============================================================================
# FAIL-CLOSED GATE  (kill switch that works from the first packet after boot)
# ==============================================================================

install_gate() {
    cat > /usr/share/passwall-gate.sh <<'PSWGATE_EOF' || true
#!/bin/sh
# PassWall fail-closed gate (autopasswall >= 2.1.0)
# Default state is CLOSED: only the traffic needed to build the tunnel passes.
# Node IPs are resolved BEFORE the nftables table is rebuilt and baked into the
# set definitions, so there is no window where the tunnel endpoint is blocked.
# Last known good node IPs are cached on flash and reused at boot when DNS is
# not ready yet.
PATH=/usr/sbin:/usr/bin:/sbin:/bin
export PATH

TBL=${PSWGATE_TABLE:-pswgate}
STATE=${PSWGATE_STATE:-/var/run/pswgate.state}
STRIKES=${PSWGATE_STRIKES:-/var/run/pswgate.strikes}
FAILS=${PSWGATE_FAILS:-/var/run/pswgate.fails}
BYPASS=${PSWGATE_BYPASS:-/var/run/pswgate.bypass}
RESOLVE_STAMP=${PSWGATE_RESOLVE:-/var/run/pswgate.resolve}
MODE=${PSWGATE_MODE:-/var/run/pswgate.mode}
LOCK=${PSWGATE_LOCK:-/var/run/pswgate.lock}
NODECACHE=${PSWGATE_CACHE:-/etc/passwall-gate.nodes}
LOG=${PSWGATE_LOG:-/root/passwall-gate.log}
NFT=${PSWGATE_NFT:-/usr/sbin/nft}
CURL=${PSWGATE_CURL:-/usr/bin/curl}
PROBE_URL=${PSWGATE_PROBE_URL:-https://www.google.com/generate_204}
SOCKS=${PSWGATE_SOCKS:-127.0.0.1:1070}
PROBE_TIMEOUT=${PSWGATE_PROBE_TIMEOUT:-12}
FAIL_LIMIT=${PSWGATE_FAIL_LIMIT:-3}
INT_OPEN=${PSWGATE_INT_OPEN:-15}
INT_CLOSED=${PSWGATE_INT_CLOSED:-5}

log() { echo "$(date '+%F %T') $*" >> "$LOG"; }
uget() { uci -q get "$1" 2>/dev/null; }
tbl_exists() { [ -x "$NFT" ] && "$NFT" list table inet "$TBL" >/dev/null 2>&1; }
is_ip4() { echo "$1" | grep -qE '^[0-9]{1,3}(\.[0-9]{1,3}){3}$'; }
is_ip6() { echo "$1" | grep -q ':' && echo "$1" | grep -qE '^[0-9a-fA-F:]+$'; }

lock() {
	i=0
	while ! mkdir "$LOCK" 2>/dev/null; do
		p=$(cat "$LOCK/pid" 2>/dev/null)
		if [ -n "$p" ] && ! kill -0 "$p" 2>/dev/null; then
			rm -rf "$LOCK" 2>/dev/null
			i=$((i+1))
			[ "$i" -ge 10 ] && return 1
			continue
		fi
		i=$((i+1))
		[ "$i" -ge 8 ] && return 1
		sleep 1
	done
	echo $$ > "$LOCK/pid" 2>/dev/null
	return 0
}
unlock() { rm -rf "$LOCK" 2>/dev/null; }

g_enabled() {
	[ "${PSWGATE_FORCE:-0}" = "1" ] && return 0
	[ -f /etc/config/passwall ] || return 1
	[ "$(uget passwall.@global[0].enabled)" = "1" ] || return 1
	[ -n "$(uget passwall.@global[0].node)" ] || return 1
	return 0
}

bypass_active() {
	[ -f "$BYPASS" ] || return 1
	b=$(cat "$BYPASS" 2>/dev/null)
	[ -n "$b" ] && [ "$b" -gt "$(date +%s)" ] 2>/dev/null
}

node_hosts() {
	n=$(uget passwall.@global[0].node)
	[ -n "$n" ] || return 0
	a=$(uget "passwall.$n.address")
	if [ -n "$a" ]; then
		echo "$a"
	else
		for s in $(uci show passwall 2>/dev/null | sed -n 's/^passwall\.\([^.=]*\)=nodes$/\1/p'); do
			a2=$(uget "passwall.$s.address")
			[ -n "$a2" ] && echo "$a2"
		done
	fi
}

resolve4() {
	case "$1" in
		*[!0-9a-fA-F:.]*) timeout 4 nslookup "$1" 2>/dev/null | awk '/^Name:/{f=1;next} f&&/^Address/{print $NF}' | grep -v ':' ;;
		*:*) : ;;
		*) echo "$1" ;;
	esac
}
resolve6() {
	case "$1" in
		*[!0-9a-fA-F:.]*) timeout 4 nslookup "$1" 2>/dev/null | awk '/^Name:/{f=1;next} f&&/^Address/{print $NF}' | grep ':' ;;
		*:*) echo "$1" ;;
		*) : ;;
	esac
}

resolved_ips() {
	fam=$1
	for h in $(node_hosts); do
		if [ "$fam" = "4" ]; then resolve4 "$h"; else resolve6 "$h"; fi
	done
}

cached_ips() {
	fam=$1
	[ -f "$NODECACHE" ] || return 0
	while read -r ip f; do
		[ "$f" = "$fam" ] || continue
		if [ "$fam" = "4" ]; then is_ip4 "$ip" || continue; else is_ip6 "$ip" || continue; fi
		echo "$ip"
	done < "$NODECACHE"
}

all_ips() {
	{ resolved_ips "$1"; cached_ips "$1"; } | awk 'NF && !seen[$0]++'
}

join_ips() {
	awk 'NF && !seen[$0]++' | tr '\n' ' ' | sed 's/  */ /g; s/^ //; s/ $//; s/ /, /g'
}

save_cache() {
	r4=$1; r6=$2
	[ -n "$r4$r6" ] || return 0
	new=$( { for i in $r4; do echo "$i 4"; done; for i in $r6; do echo "$i 6"; done; } )
	[ "$new" = "$(cat "$NODECACHE" 2>/dev/null)" ] && return 0
	printf '%s\n' "$new" > "$NODECACHE" 2>/dev/null
}

add_node_ips() {
	tbl_exists || return 0
	r4=$(resolved_ips 4); r6=$(resolved_ips 6)
	for ip in $r4; do
		"$NFT" add element inet "$TBL" node4 "{ $ip }" 2>/dev/null
	done
	for ip in $r6; do
		"$NFT" add element inet "$TBL" node6 "{ $ip }" 2>/dev/null
	done
	save_cache "$r4" "$r6"
}

refresh_node_ips() {
	now=$(date +%s)
	last=$(cat "$RESOLVE_STAMP" 2>/dev/null || echo 0)
	[ $((now - last)) -lt 30 ] && return 0
	echo "$now" > "$RESOLVE_STAMP" 2>/dev/null
	add_node_ips
}

track_list() {
	t=$(uci -q get mwan3.wwan.track_ip 2>/dev/null)
	[ -z "$t" ] && t="1.1.1.1 8.8.8.8 208.67.222.222 208.67.220.220"
	out=""
	for i in $t; do
		echo "$i" | grep -qE '^[0-9]{1,3}(\.[0-9]{1,3}){3}$' || continue
		out="${out:+$out, }$i"
	done
	[ -n "$out" ] && echo "$out"
}

build() {
	mode=$1
	[ -x "$NFT" ] || return 0
	lock || return 1
	tbl_exists && del="delete table inet $TBL" || del=""
	TRACK=$(track_list)
	[ -n "$TRACK" ] || TRACK="1.1.1.1, 8.8.8.8"
	# resolve first, then bake the result into the sets: no empty-set window
	R4=$(resolved_ips 4); R6=$(resolved_ips 6)
	N4=$( { echo "$R4"; cached_ips 4; } | join_ips )
	N6=$( { echo "$R6"; cached_ips 6; } | join_ips )
	E4=""
	[ -n "$N4" ] && E4="elements = { $N4 };"
	E6=""
	[ -n "$N6" ] && E6="elements = { $N6 };"
	{
		[ -n "$del" ] && echo "$del"
		echo "add table inet $TBL"
		echo "add counter inet $TBL fwd_drop"
		echo "add counter inet $TBL out_drop"
		echo "add set inet $TBL local4 { type ipv4_addr; flags interval; elements = { 0.0.0.0/8, 10.0.0.0/8, 127.0.0.0/8, 169.254.0.0/16, 172.16.0.0/12, 192.168.0.0/16, 224.0.0.0/4, 255.255.255.255/32 } }"
		echo "add set inet $TBL local6 { type ipv6_addr; flags interval; elements = { ::1/128, fe80::/10, ff00::/8 } }"
		echo "add set inet $TBL node4 { type ipv4_addr; flags interval; $E4 }"
		echo "add set inet $TBL node6 { type ipv6_addr; flags interval; $E6 }"
		echo "add set inet $TBL track4 { type ipv4_addr; flags interval; elements = { $TRACK } }"
		echo "add chain inet $TBL gfwd { type filter hook forward priority filter + 10; policy drop; }"
		echo "add rule inet $TBL gfwd ip daddr @local4 accept"
		echo "add rule inet $TBL gfwd ip6 daddr @local6 accept"
		echo "add rule inet $TBL gfwd ip daddr != @local4 log prefix \"PSWGATE-FWD \" level warn limit rate 6/minute counter name fwd_drop drop"
		echo "add rule inet $TBL gfwd ip6 daddr != @local6 log prefix \"PSWGATE-FWD6 \" level warn limit rate 6/minute counter name fwd_drop drop"
		if [ "$mode" = "closed" ]; then
			echo "add chain inet $TBL gout { type filter hook output priority filter + 10; policy drop; }"
			echo "add rule inet $TBL gout oifname \"lo\" accept"
			echo "add rule inet $TBL gout ip daddr @local4 accept"
			echo "add rule inet $TBL gout ip6 daddr @local6 accept"
			echo "add rule inet $TBL gout ip daddr @node4 accept"
			echo "add rule inet $TBL gout ip6 daddr @node6 accept"
			echo "add rule inet $TBL gout ip daddr @track4 accept"
			echo "add rule inet $TBL gout udp dport 53 accept"
			echo "add rule inet $TBL gout tcp dport 53 accept"
			echo "add rule inet $TBL gout udp dport 123 accept"
			echo "add rule inet $TBL gout udp sport 68 udp dport 67 accept"
			echo "add rule inet $TBL gout udp dport 547 accept"
			echo "add rule inet $TBL gout log prefix \"PSWGATE-OUT \" level warn limit rate 6/minute counter name out_drop drop"
		fi
	} | "$NFT" -f - 2>/dev/null
	rc=$?
	if [ "$rc" = "0" ]; then
		echo "$mode" > "$MODE" 2>/dev/null
		save_cache "$R4" "$R6"
	fi
	unlock
	return "$rc"
}

apply_now() {
	if ! g_enabled; then
		"$NFT" delete table inet "$TBL" 2>/dev/null
		rm -f "$MODE" 2>/dev/null
		return 0
	fi
	st=$(cat "$STATE" 2>/dev/null)
	[ -z "$st" ] && st=closed
	if bypass_active; then
		build open
		return 0
	fi
	build "$st"
}

# Called by the firewall include at boot/reload: fail-closed unless the tunnel is alive.
apply_boot() {
	if ! g_enabled; then
		"$NFT" delete table inet "$TBL" 2>/dev/null
		rm -f "$MODE" 2>/dev/null
		return 0
	fi
	if bypass_active; then
		echo open > "$STATE"; build open; return 0
	fi
	if probe_ok; then
		echo open > "$STATE"; build open
	else
		echo closed > "$STATE"; build closed
	fi
}

probe_ok() {
	for u in "$PROBE_URL" "https://www.gstatic.com/generate_204"; do
		[ -n "$u" ] || continue
		"$CURL" -s -o /dev/null --connect-timeout "$PROBE_TIMEOUT" -m "$PROBE_TIMEOUT" -x "socks5h://$SOCKS" "$u" >/dev/null 2>&1 && return 0
	done
	return 1
}

tick() {
	if ! g_enabled; then
		"$NFT" delete table inet "$TBL" 2>/dev/null
		rm -f "$MODE" 2>/dev/null
		echo closed > "$STATE" 2>/dev/null
		return 0
	fi
	if bypass_active; then
		build open
		return 0
	fi
	if ! ip route show default 2>/dev/null | grep -q .; then
		if [ "$(cat "$STATE" 2>/dev/null)" != "closed" ]; then
			echo closed > "$STATE"; build closed; log "no uplink -> gate closed"
		elif ! tbl_exists; then
			build closed
		fi
		return 0
	fi
	cur=$(cat "$STATE" 2>/dev/null || echo closed)
	built=$(cat "$MODE" 2>/dev/null)
	if ! tbl_exists || [ "$built" != "$cur" ]; then
		build "$cur" || log "nft load failed (want $cur, have ${built:-none})"
	fi
	refresh_node_ips
	if probe_ok; then
		echo 0 > "$FAILS"
		s=$(cat "$STRIKES" 2>/dev/null || echo 0); s=$((s+1)); echo "$s" > "$STRIKES"
		if [ "$s" -ge 2 ] && [ "$(cat "$STATE" 2>/dev/null)" != "open" ]; then
			echo open > "$STATE"; build open; log "tunnel OK -> gate open"
		fi
	else
		echo 0 > "$STRIKES"
		f=$(cat "$FAILS" 2>/dev/null || echo 0); f=$((f+1)); echo "$f" > "$FAILS"
		if [ "$f" -ge "$FAIL_LIMIT" ] && [ "$(cat "$STATE" 2>/dev/null)" != "closed" ]; then
			echo closed > "$STATE"; build closed; log "tunnel down ($f probes) -> gate closed"
		fi
	fi
}

do_loop() {
	while :; do
		tick
		if [ "$(cat "$STATE" 2>/dev/null)" = "open" ]; then
			sleep "$INT_OPEN"
		else
			sleep "$INT_CLOSED"
		fi
	done
}

case "${1:-}" in
	apply) apply_now ;;
	open) echo open > "$STATE"; apply_now ;;
	close) echo closed > "$STATE"; apply_now ;;
	bypass) echo $(( $(date +%s) + ${2:-900} )) > "$BYPASS"; apply_now ;;
	unbypass) rm -f "$BYPASS"; apply_now ;;
	loop) do_loop ;;
	status) cat "$STATE" 2>/dev/null || echo closed ;;
	snapshot)
		echo "state=$(cat "$STATE" 2>/dev/null || echo closed)"
		echo "table=$(tbl_exists && echo yes || echo no)"
		echo "cache=$([ -f "$NODECACHE" ] && tr '\n' ' ' < "$NODECACHE" 2>/dev/null)"
		echo "fwd_drop=$("$NFT" list counter inet "$TBL" fwd_drop 2>/dev/null | tr '\n' ' ')"
		echo "out_drop=$("$NFT" list counter inet "$TBL" out_drop 2>/dev/null | tr '\n' ' ')"
		;;
	tick) tick ;;
	*) apply_boot ;;
esac

exit 0
PSWGATE_EOF
    chmod 755 /usr/share/passwall-gate.sh 2>/dev/null || true

    cat > /etc/init.d/pswgate <<'PSWINIT_EOF' || true
#!/bin/sh /etc/rc.common
START=99
STOP=10
USE_PROCD=1
start_service() {
	procd_open_instance
	procd_set_param command /usr/share/passwall-gate.sh loop
	procd_set_param respawn 3600 5 5
	procd_close_instance
}
PSWINIT_EOF
    chmod 755 /etc/init.d/pswgate 2>/dev/null || true

    if ! uci -q get firewall.pswgate >/dev/null 2>&1; then
        uci -q set firewall.pswgate=include
        uci -q set firewall.pswgate.type='script'
        uci -q set firewall.pswgate.path='/usr/share/passwall-gate.sh'
        uci -q set firewall.pswgate.reload='1'
        uci -q commit firewall 2>/dev/null || true
    fi
    /etc/init.d/pswgate enable >/dev/null 2>&1 || true
    [ -f /var/run/pswgate.state ] || echo open > /var/run/pswgate.state
    /usr/share/passwall-gate.sh apply >/dev/null 2>&1 || true
    /etc/init.d/pswgate restart >/dev/null 2>&1 || true
}

# --- patch: close the gate before passwall tears down its own rules -------------
# introduced in v2.1.0
patch_app_gate() {
    F=/usr/share/passwall/app.sh
    [ -f "$F" ] || return 0
    grep -q 'psw-gate-2.1.0' "$F" && { chmod 755 "$F" 2>/dev/null || true; return 0; }
    cp "$F" "$F.psw-gate-bak" 2>/dev/null || true
    awk '
      /^stop\(\) \{/ && !done {
        print
        print "\t[ -x /usr/share/passwall-gate.sh ] && /usr/share/passwall-gate.sh close 2>/dev/null || true # psw-gate-2.1.0"
        done=1
        next
      }
      { print }
    ' "$F" > "$F.psw-new" || return 0
    cat "$F.psw-new" > "$F"
    rm -f "$F.psw-new"
    chmod 755 "$F" 2>/dev/null || true
}


install_check() {
    cat > /usr/share/passwall-check.sh <<'PSWCHECK_EOF' || true
#!/bin/sh
# PassWall leak checker (autopasswall >= 2.1.0)
# Reference is the tunnel exit address, learned through the SOCKS proxy, so the
# same check works on any uplink (ISP, LTE/5G modem, hotspot, tethering).
# Any observed address that differs from the exit address (and is not a known
# exit) is a leak.
PATH=/usr/sbin:/usr/bin:/sbin:/bin
export PATH

GATE=${PSWCHECK_GATE:-/usr/share/passwall-gate.sh}
BASE4=/root/passwall-check.baseline
BASE6=/root/passwall-check.baseline6
EXIT4=/etc/passwall-exit.ip
TXT=/tmp/passwall-check.txt
LOG=/tmp/passwall-check.log
LEAKTMP=/tmp/passwall-check-leaks.log
ROOT_TXT=/root/passwall-check.txt
ROOT_LOG=/root/passwall-check.log
ROOT_LEAK=/root/passwall-check-leaks.log
CYCLES=/var/run/pswcheck.cycles
LAST=/var/run/pswcheck.last
INTERVAL=${PSWCHECK_INTERVAL:-20}
PERSIST_EVERY=${PSWCHECK_PERSIST:-30}
SOCKS=${PSWCHECK_SOCKS:-127.0.0.1:1070}
TBL=${PSWCHECK_TABLE:-pswgate}

log() { echo "$(date '+%F %T') $*" >> "$LOG"; }

is_ip4() { echo "$1" | grep -Eq '^[0-9]{1,3}(\.[0-9]{1,3}){3}$'; }

get_ip4() {
	for u in https://ifconfig.me/ip https://api.ipify.org https://icanhazip.com; do
		r=$(curl -4 -s --max-time 5 --connect-timeout 3 -H 'Cache-Control: no-cache' "$u?ts=$(date +%s)" 2>/dev/null | tr -d '\r\n ')
		is_ip4 "$r" && { echo "$r"; return 0; }
	done
	return 1
}

# Exit address as seen through the tunnel (authoritative reference).
get_exit4() {
	for u in https://ifconfig.me/ip https://api.ipify.org https://icanhazip.com; do
		r=$(curl -4 -s --max-time 6 --connect-timeout 4 -x "socks5h://$SOCKS" -H 'Cache-Control: no-cache' "$u?ts=$(date +%s)" 2>/dev/null | tr -d '\r\n ')
		is_ip4 "$r" && { echo "$r"; return 0; }
	done
	return 1
}

get_ip6() {
	for u in https://ifconfig.co https://api64.ipify.org; do
		r=$(curl -6 -s --max-time 5 --connect-timeout 3 -H 'Cache-Control: no-cache' "$u?ts=$(date +%s)" 2>/dev/null | tr -d '\r\n ')
		echo "$r" | grep -Eq '^[0-9a-fA-F:]+$' && echo "$r" | grep -q ':' && { echo "$r"; return 0; }
	done
	return 1
}

check_dns() { nslookup google.com 2>/dev/null | grep -q 'Address' && echo ok || echo fail; }
check_tcp() { curl -4 -k -s -o /dev/null --max-time 4 --connect-timeout 3 https://1.1.1.1/ >/dev/null 2>&1 && echo ok || echo fail; }
check_icmp() { ping -c1 -W2 8.8.8.8 >/dev/null 2>&1 && echo ok || echo fail; }
gate_state() { [ -x "$GATE" ] && "$GATE" status 2>/dev/null || echo unknown; }
table_present() { [ -x /usr/sbin/nft ] && /usr/sbin/nft list table inet "$TBL" >/dev/null 2>&1 && echo yes || echo no; }
counter_val() {
	[ -x /usr/sbin/nft ] || { echo 0; return; }
	/usr/sbin/nft list counter inet "$TBL" "$1" 2>/dev/null | awk '/packets/{for(i=1;i<=NF;i++) if($i=="packets"){print $(i+1); exit}}'
}

persist() {
	cp "$TXT" "$ROOT_TXT" 2>/dev/null
	tail -n 600 "$LOG" > "$ROOT_LOG.tmp" 2>/dev/null && mv "$ROOT_LOG.tmp" "$ROOT_LOG"
	tail -n 200 "$LEAKTMP" > "$ROOT_LEAK.tmp" 2>/dev/null && mv "$ROOT_LEAK.tmp" "$ROOT_LEAK"
}

report() {
	ts=$(date '+%F %T')
	up=$(cut -d. -f1 /proc/uptime 2>/dev/null)
	st=$(gate_state)
	tbl=$(table_present)
	ip4=$(get_ip4); ip4=${ip4:-}
	exit4=$(get_exit4); exit4=${exit4:-}
	prev4=$(cat "$EXIT4" 2>/dev/null)
	known4=$prev4
	[ -n "$exit4" ] && known4=$exit4
	ip6=$(get_ip6); ip6=${ip6:-}
	dns=$(check_dns)
	tcp=$(check_tcp)
	icmp=$(check_icmp)
	pmode=$(uci -q get passwall.@global[0].tcp_proxy_mode 2>/dev/null)
	[ -z "$pmode" ] && pmode=empty
	wan=$(ip route show default 2>/dev/null | awk '{print $3" via "$5}' | head -n1)
	xray=down
	pgrep -f "/tmp/etc/passwall/bin/xray" >/dev/null 2>&1 && xray=up
	base4=$(cat "$BASE4" 2>/dev/null)
	base6=$(cat "$BASE6" 2>/dev/null)
	fwd_drop=$(counter_val fwd_drop); fwd_drop=${fwd_drop:-0}
	out_drop=$(counter_val out_drop); out_drop=${out_drop:-0}

	# learn/refresh the tunnel exit address (never store a known ISP address)
	if [ -n "$exit4" ] && [ "$exit4" != "$base4" ] && [ "$exit4" != "$prev4" ]; then
		echo "$exit4" > "$EXIT4" 2>/dev/null
		known4=$exit4
	fi

	if [ "$tbl" != "yes" ]; then
		verdict="NO_GATE"
	elif [ -n "$base4" ] && [ "$ip4" = "$base4" ]; then
		verdict="LEAK"
	elif [ -z "$ip4" ]; then
		if [ "$st" = "closed" ]; then verdict="BLOCKED_OK"; else verdict="TUNNEL_FAIL"; fi
	elif [ -z "$known4" ]; then
		verdict="NO_REFERENCE"
	elif [ "$ip4" = "$known4" ]; then
		verdict="OK"
	else
		verdict="LEAK"
	fi
	if [ -n "$base6" ] && [ "$ip6" = "$base6" ]; then
		verdict="${verdict}+V6_LEAK"
	fi
	if [ "$pmode" = "disable" ] || [ "$pmode" = "empty" ]; then
		verdict="${verdict}+PROXY_DISABLED"
	fi

	{
		echo "=== PassWall check $ts (uptime ${up}s) ==="
		echo "verdict=$verdict"
		echo "gate=$st  table=$tbl  xray=$xray  proxy_mode=$pmode"
		echo "ipv4=${ip4:-none}  exit4=${known4:-unknown}"
		echo "ipv6=${ip6:-none}"
		echo "baseline4=${base4:-not-set}  baseline6=${base6:-not-set}"
		echo "dns=$dns  tcp443=$tcp  icmp8.8.8.8=$icmp"
		echo "wan=${wan:-none}"
		echo "fwd_drop_packets=$fwd_drop  out_drop_packets=$out_drop"
		echo "--- recent gate drops ---"
		logread 2>/dev/null | grep 'PSWGATE-' | tail -n 5
	} > "$TXT"

	compact="$ts uptime=${up}s verdict=$verdict gate=$st table=$tbl proxy_mode=$pmode ipv4=${ip4:-none} exit4=${known4:-unknown} ipv6=${ip6:-none} dns=$dns tcp=$tcp icmp=$icmp fwd_drop=$fwd_drop out_drop=$out_drop"
	log "$compact"

	leak=0
	echo "$verdict" | grep -q 'LEAK' && { leak=1; cat "$TXT" >> "$LEAKTMP"; }

	c=$(cat "$CYCLES" 2>/dev/null || echo 0); c=$((c+1)); echo "$c" > "$CYCLES" 2>/dev/null
	cur="$st/$verdict"
	if [ "$leak" = 1 ] || [ "$c" = 1 ] || [ "$cur" != "$(cat "$LAST" 2>/dev/null)" ] || [ $((c % PERSIST_EVERY)) -eq 0 ]; then
		persist
		echo "$cur" > "$LAST" 2>/dev/null
	fi

	tail -n 600 "$LOG" > "$LOG.tmp" 2>/dev/null && mv "$LOG.tmp" "$LOG"
	tail -n 200 "$LEAKTMP" > "$LEAKTMP.tmp" 2>/dev/null && mv "$LEAKTMP.tmp" "$LEAKTMP"
	cat "$TXT"
}

baseline() {
	if [ -n "$1" ]; then
		is_ip4 "$1" || { echo "bad IPv4: $1"; return 1; }
		echo "$1" > "$BASE4"
		echo "baseline4 saved manually: $1"
		return 0
	fi
	echo "WARNING: passwall will be stopped for ~10s to measure the real uplink IP."
	[ -x "$GATE" ] && "$GATE" bypass 300 >/dev/null 2>&1
	/etc/init.d/passwall stop >/dev/null 2>&1
	sleep 3
	ip4=$(get_ip4); ip6=$(get_ip6)
	/etc/init.d/passwall start >/dev/null 2>&1
	[ -x "$GATE" ] && "$GATE" unbypass >/dev/null 2>&1
	if [ -n "$ip4" ]; then echo "$ip4" > "$BASE4"; echo "baseline4 saved: $ip4"; else echo "failed to measure IPv4 baseline"; fi
	if [ -n "$ip6" ]; then echo "$ip6" > "$BASE6"; echo "baseline6 saved: $ip6"; fi
}

case "${1:-once}" in
	once) report ;;
	loop) while :; do report >/dev/null 2>&1; sleep "$INTERVAL"; done ;;
	baseline) baseline "$2" ;;
	status) cat "$ROOT_TXT" 2>/dev/null || report ;;
	*) report ;;
esac
	exit 0
PSWCHECK_EOF
    chmod 755 /usr/share/passwall-check.sh 2>/dev/null || true

    cat > /etc/init.d/pswcheck <<'PSWCHECK_INIT_EOF' || true
#!/bin/sh /etc/rc.common
START=99
STOP=10
USE_PROCD=1
start_service() {
	procd_open_instance
	procd_set_param command /usr/share/passwall-check.sh loop
	procd_set_param respawn 3600 5 5
	procd_close_instance
}
PSWCHECK_INIT_EOF
    chmod 755 /etc/init.d/pswcheck 2>/dev/null || true
    /etc/init.d/pswcheck enable >/dev/null 2>&1 || true
    /etc/init.d/pswcheck restart >/dev/null 2>&1 || true
}


# --- repair: this project is global-proxy only; 'disable' means no proxying at all ---
# introduced in v2.1.2
repair_proxy_mode() {
    changed=0
    tm=$(uci -q get passwall.@global[0].tcp_proxy_mode 2>/dev/null)
    case "$tm" in ""|"disable")
        uci -q set passwall.@global[0].tcp_proxy_mode='global'; changed=1 ;;
    esac
    um=$(uci -q get passwall.@global[0].udp_proxy_mode 2>/dev/null)
    case "$um" in ""|"disable")
        uci -q set passwall.@global[0].udp_proxy_mode='global'; changed=1 ;;
    esac
    if [ "$changed" = "1" ]; then
        uci -q commit passwall 2>/dev/null || true
        PW_MODE_CHANGED=1
        print_info "proxy mode was disabled -> repaired to global"
    fi
}


install_mss() {
    cat > /usr/share/passwall-mss.sh <<'PSWMSS_EOF' || true
#!/bin/sh
# PassWall MSS/MTU fix (autopasswall >= 2.1.0)
# Mobile networks frequently drop ICMP "fragmentation needed", so PMTUD breaks
# and full-size TCP segments silently disappear: ping and TLS ClientHello pass,
# but real transfers stall. Fix: clamp MSS on forwarded TCP and cap the MTU of
# mobile uplinks.
PATH=/usr/sbin:/usr/bin:/sbin:/bin
export PATH

MTU=${PSWMSS_MTU:-1200}

for cmd in iptables ip6tables; do
	command -v "$cmd" >/dev/null 2>&1 || continue
	"$cmd" -t mangle -C FORWARD -p tcp --tcp-flags SYN,RST SYN -j TCPMSS --clamp-mss-to-pmtu 2>/dev/null ||
		"$cmd" -t mangle -A FORWARD -p tcp --tcp-flags SYN,RST SYN -j TCPMSS --clamp-mss-to-pmtu 2>/dev/null
done

for d in /sys/class/net/wwan* /sys/class/net/ppp* /sys/class/net/usb*; do
	[ -d "$d" ] || continue
	n=${d##*/}
	cur=$(cat "$d/mtu" 2>/dev/null)
	[ -n "$cur" ] || continue
	[ "$cur" -gt "$MTU" ] 2>/dev/null || continue
	ip link set dev "$n" mtu "$MTU" 2>/dev/null
done

exit 0
PSWMSS_EOF
    chmod 755 /usr/share/passwall-mss.sh 2>/dev/null || true

    if ! uci -q get firewall.pswmss >/dev/null 2>&1; then
        uci -q set firewall.pswmss=include
        uci -q set firewall.pswmss.type='script'
        uci -q set firewall.pswmss.path='/usr/share/passwall-mss.sh'
        uci -q set firewall.pswmss.reload='1'
        uci -q commit firewall 2>/dev/null || true
    fi
    /usr/share/passwall-mss.sh >/dev/null 2>&1 || true
}

apply_router_fixes() {
    [ -f /etc/config/passwall ] || return 0
    print_info "$T_FIX_APPLY"
    ( setup_resilience ) 2>/dev/null || true
    repair_proxy_mode   || true
    install_gate        || true
    install_check       || true
    install_mss         || true
    # init.d/passwall executes app.sh directly -> make sure the exec bit is set
    # (v2.0.1 dropped it: awk+mv replaced the file; init.d then failed silently)
    [ -f /usr/share/passwall/app.sh ] && chmod 755 /usr/share/passwall/app.sh 2>/dev/null || true
    patch_xray_gomem    || true
    patch_hotplug_debounce || true
    patch_app_gate      || true
    print_ok "$T_FIX_OK"
}

# ==============================================================================
# РЕЖИМ МЕНЕДЖЕРА (/usr/bin/passwall)
# ==============================================================================
run_as_manager() {
    CMD="${1:-manager}"
    shift 2>/dev/null || true

    case "$CMD" in
        start)   /etc/init.d/passwall start && print_ok "$TXT_SVC_STARTED" ;;
        stop)    /etc/init.d/passwall stop && print_ok "$TXT_SVC_STOPPED" ;;
        restart) /etc/init.d/passwall restart && print_ok "$TXT_SVC_RESTARTED" ;;
        reload)  /etc/init.d/passwall reload && print_ok "$TXT_SVC_RELOADED" ;;
        enable)  /etc/init.d/passwall enable && print_ok "$TXT_SVC_ENABLED" ;;
        disable) /etc/init.d/passwall disable && print_ok "$TXT_SVC_DISABLED" ;;
        log)     [ -f /tmp/log/passwall.log ] && cat /tmp/log/passwall.log || print_err "$TXT_LOG_EMPTY" ;;
        log-core)[ -f /tmp/log/passwall_server.log ] && cat /tmp/log/passwall_server.log || print_err "$TXT_LOG_EMPTY" ;;
        logread) logread | grep -i passwall ;;
        config)  uci show passwall ;;
        status)
            VAL=$(uci -q get passwall.@global[0].enabled || uci -q get passwall.@global[0].enable || echo "0")
            [ "$VAL" = "1" ] && print_ok "PassWall: ENABLED" || print_info "PassWall: DISABLED"
            ;;
        raw-config) cat /etc/config/passwall ;;
        check)  /usr/share/passwall-check.sh once ;;
        check-baseline|check-base) /usr/share/passwall-check.sh baseline ;;
        mtu|mss) /usr/share/passwall-mss.sh ;;
        repair) repair_proxy_mode; /etc/init.d/passwall restart ;;
        update|upgrade)
            [ -x /usr/share/passwall-gate.sh ] && /usr/share/passwall-gate.sh bypass 1800 >/dev/null 2>&1 || true
            TMP_MGR="/tmp/passwall_remote.$$"
            if fetch_to "$SCRIPT_URL" "$TMP_MGR"; then
                tr -d '\r' < "$TMP_MGR" > "${TMP_MGR}.c" && mv -f "${TMP_MGR}.c" "$TMP_MGR"
                REMOTE_VER=$(grep -m1 '^VERSION=' "$TMP_MGR" | cut -d '"' -f2 | tr -d '\r\n ')
                if [ -n "$REMOTE_VER" ]; then
                    MAX_VER=$(printf "%s\n%s\n" "$VERSION" "$REMOTE_VER" | sort -V | tail -n1)
                    if [ "$REMOTE_VER" = "$MAX_VER" ] && [ "$REMOTE_VER" != "$VERSION" ]; then
                        print_info "$(printf "$TXT_MGR_UPDATING" "$VERSION" "$REMOTE_VER")"
                        cp -f "$TMP_MGR" /usr/bin/passwall
                        chmod 755 /usr/bin/passwall
                        rm -f "$TMP_MGR"
                        print_ok "$(printf "$TXT_MGR_UPDATED" "$REMOTE_VER")"
                        exec /usr/bin/passwall update
                    fi
                fi
            fi
            rm -f "$TMP_MGR"

            print_info "$TXT_CHECK_START"

            if pkg_installed "xray-core" && pkg_installed "openwrt-xray"; then
                IRON_WRAP=1 opkg remove --force-depends xray-core >/dev/null 2>&1 || true
            fi

            COMPONENTS_KEYWORDS="
xray        Xray
passwall    luci-app-passwall
chinadns    chinadns-ng
dns2socks   dns2socks
microsocks  microsocks
tcping      tcping
"
            if pkg_installed "sing-box"; then
                COMPONENTS_KEYWORDS="$COMPONENTS_KEYWORDS
sing-box    sing-box"
            fi

            UPD_FLAG="/tmp/.pw_updated.$$"
            rm -f "$UPD_FLAG"

            echo "$COMPONENTS_KEYWORDS" | while read -r KEYWORD DISPLAY_NAME; do
                [ -z "$KEYWORD" ] && continue

                REMOTE_FILE=""
                get_latest_remote_pkg "$KEYWORD" >/tmp/.lw.$$ 2>/dev/null && REMOTE_FILE=$(cat /tmp/.lw.$$)
                rm -f /tmp/.lw.$$
                [ -z "$REMOTE_FILE" ] && continue
                REMOTE_V=$(extract_version "$REMOTE_FILE" | tr -d '\r\n ')
                [ -z "$REMOTE_V" ] && continue

                NEW_PKG_NAME=$(pkg_name_from_file "$REMOTE_FILE")
                LOCAL_V=$(pkg_installed_ver "$NEW_PKG_NAME" | tr -d '\r\n ')

                if [ -n "$LOCAL_V" ]; then
                    if [ "$LOCAL_V" = "$REMOTE_V" ]; then
                        print_info "$(printf "$TXT_PKG_UPTODATE" "$DISPLAY_NAME" "$LOCAL_V")"
                        continue
                    fi
                    MAX_V=$(printf "%s\n%s\n" "$LOCAL_V" "$REMOTE_V" | sort -V | tail -n1)
                    if [ "$LOCAL_V" = "$MAX_V" ]; then
                        print_info "$(printf "$TXT_PKG_UPTODATE" "$DISPLAY_NAME" "$LOCAL_V")"
                        continue
                    fi
                fi

                print_info "$(printf "$TXT_CHECK_PKG" "$DISPLAY_NAME" "${LOCAL_V:-none}" "$REMOTE_V")"

                TMP_IPK="/tmp/$REMOTE_FILE"
                if fetch_to "$BASE_URL/$REMOTE_FILE" "$TMP_IPK"; then
                    remove_alternatives "$NEW_PKG_NAME" "$KEYWORD"
                    set +e
                    opkg_install_ipk "$TMP_IPK"
                    URC=$?
                    set -e
                    rm -f "$TMP_IPK"
                    if [ $URC -eq 0 ]; then
                        print_ok "$(printf "$TXT_PKG_UPDATED" "$DISPLAY_NAME" "${LOCAL_V:-none}" "$REMOTE_V")"
                        echo 1 >> "$UPD_FLAG"
                    elif [ $URC -eq 2 ]; then
                        print_info "$(printf "$TXT_PKG_UPTODATE" "$DISPLAY_NAME" "$REMOTE_V")"
                    else
                        print_err "$(printf "$TXT_PKG_FAILED" "$DISPLAY_NAME")"
                    fi
                else
                    print_err "$(printf "$TXT_PKG_FAILED" "$DISPLAY_NAME")"
                fi
            done

            if [ -f "$UPD_FLAG" ]; then
                rm -f "$UPD_FLAG"
                apply_router_fixes
                [ -x /usr/share/passwall-gate.sh ] && /usr/share/passwall-gate.sh unbypass >/dev/null 2>&1 || true
                /etc/init.d/passwall restart >/dev/null 2>&1 || true
                print_ok "$TXT_SVC_RESTARTED"
            else
                apply_router_fixes
                [ "${PW_MODE_CHANGED:-0}" = "1" ] && /etc/init.d/passwall restart >/dev/null 2>&1 || true
                [ -x /usr/share/passwall-gate.sh ] && /usr/share/passwall-gate.sh unbypass >/dev/null 2>&1 || true
                print_ok "$TXT_UP_TO_DATE"
            fi
            ;;
        lang)
            NEW_L="${1:-}"
            if [ -z "$NEW_L" ]; then
                echo "Select language / Выберите язык / Selecciona idioma / Sprache:"
                echo "  1) English   2) Русский   3) Español   4) Deutsch"
                printf "Choice [1]: "
                read -r L_CH
                case "$L_CH" in
                    2) NEW_L="ru" ;; 3) NEW_L="es" ;; 4) NEW_L="de" ;; *) NEW_L="en" ;;
                esac
            fi
            case "$NEW_L" in ru|en|es|de) ;; *) NEW_L="en" ;; esac
            echo "$NEW_L" > "$CONF_LANG"
            APP_LANG="$NEW_L"
            load_lang_strings
            command -v iron >/dev/null 2>&1 && iron lang "$NEW_L" >/dev/null 2>&1 || true
            print_ok "$(printf "$TXT_LANG_SET" "$NEW_L")"
            ;;
        remove)
            print_info "$TXT_STOPPING"
            /etc/init.d/passwall stop 2>/dev/null || true
            /etc/init.d/passwall disable 2>/dev/null || true
            print_info "$TXT_REMOVING_UI"
            IRON_WRAP=1 opkg remove --force-depends luci-app-passwall 2>/dev/null || true
            print_ok "$TXT_REMOVE_DONE"
            ;;
        purge)
            print_info "$TXT_STOPPING"
            /etc/init.d/passwall stop 2>/dev/null || true
            /etc/init.d/passwall disable 2>/dev/null || true
            print_info "$TXT_PURGING_ALL"
            IRON_WRAP=1 opkg remove --force-depends luci-app-passwall xray-core openwrt-xray sing-box chinadns-ng dns2socks microsocks tcping 2>/dev/null || true
            rm -rf /etc/config/passwall /etc/config/passwall_server /usr/share/passwall /tmp/etc/passwall /tmp/log/passwall* "$CONF_LANG" 2>/dev/null || true
            rm -f /usr/bin/psw-watchdog.sh /usr/bin/pw-restart.sh 2>/dev/null || true
            sed -i '/psw-watchdog/d;/zram compact/d' /etc/crontabs/root 2>/dev/null || true
            [ -x /etc/init.d/pswgate ] && /etc/init.d/pswgate stop >/dev/null 2>&1 || true
            [ -x /etc/init.d/pswgate ] && /etc/init.d/pswgate disable >/dev/null 2>&1 || true
            rm -f /etc/init.d/pswgate /etc/rc.d/S99pswgate /usr/share/passwall-gate.sh 2>/dev/null || true
            [ -x /etc/init.d/pswcheck ] && /etc/init.d/pswcheck stop >/dev/null 2>&1 || true
            [ -x /etc/init.d/pswcheck ] && /etc/init.d/pswcheck disable >/dev/null 2>&1 || true
            rm -f /etc/init.d/pswcheck /etc/rc.d/S99pswcheck /usr/share/passwall-check.sh /tmp/passwall-check.* 2>/dev/null || true
            rm -f /etc/passwall-gate.nodes 2>/dev/null || true
            rm -f /etc/passwall-exit.ip 2>/dev/null || true
            uci -q delete firewall.pswmss 2>/dev/null || true
            uci -q commit firewall 2>/dev/null || true
            rm -f /usr/share/passwall-mss.sh 2>/dev/null || true
            rm -f /etc/passwall-exit.ip 2>/dev/null || true
            rm -f /etc/passwall-gate.nodes 2>/dev/null || true
            rm -f /etc/passwall-gate.nodes 2>/dev/null || true
            uci -q delete firewall.pswgate 2>/dev/null || true
            uci -q commit firewall 2>/dev/null || true
            nft delete table inet pswgate 2>/dev/null || true
            /etc/init.d/cron restart >/dev/null 2>&1 || true
            print_ok "$TXT_PURGE_DONE"
            rm -f /usr/bin/passwall
            ;;
        *)
            printf "${BLUE}==============================================================================${RESET}\n"
            printf "${GREEN} PassWall CLI Manager v%s [%s]${RESET}\n" "$VERSION" "$APP_LANG"
            printf "${BLUE}==============================================================================${RESET}\n"
            printf "${YELLOW}%s${RESET}\n" "$TXT_HELP_TITLE"
            printf "  %-26s %s\n" "passwall start" "$TXT_H_START"
            printf "  %-26s %s\n" "passwall stop" "$TXT_H_STOP"
            printf "  %-26s %s\n" "passwall restart" "$TXT_H_RESTART"
            printf "  %-26s %s\n" "passwall reload" "$TXT_H_RELOAD"
            printf "  %-26s %s\n" "passwall enable" "$TXT_H_ENABLE"
            printf "  %-26s %s\n" "passwall disable" "$TXT_H_DISABLE"
            echo
            printf "${YELLOW}%s${RESET}\n" "$TXT_HELP_DIAG"
            printf "  %-26s %s\n" "passwall log" "$TXT_H_LOG"
            printf "  %-26s %s\n" "passwall log-core" "$TXT_H_CORE"
            printf "  %-26s %s\n" "passwall logread" "$TXT_H_LOGREAD"
            echo
            printf "${YELLOW}%s${RESET}\n" "$TXT_HELP_CONF"
            printf "  %-26s %s\n" "passwall config" "$TXT_H_CONFIG"
            printf "  %-26s %s\n" "passwall status" "$TXT_H_STATUS"
            printf "  %-26s %s\n" "passwall raw-config" "$TXT_H_RAW"
            echo
            printf "${YELLOW}%s${RESET}\n" "$TXT_HELP_MAINT"
            printf "  %-26s %s\n" "passwall update" "$TXT_H_UPDATE"
            printf "  %-26s %s\n" "passwall lang [lang]" "$TXT_H_LANG"
            printf "  %-26s %s\n" "passwall remove" "$TXT_H_REMOVE"
            printf "  %-26s %s\n" "passwall purge" "$TXT_H_PURGE"
            printf "  %-26s %s\n" "passwall manager" "$TXT_H_MGR"
            echo
            ;;
    esac
}

if [ "$0" = "/usr/bin/passwall" ] || [ "$(basename "$0")" = "passwall" ]; then
    set +e
    run_as_manager "$@"
    exit 0
fi

# ==============================================================================
# РЕЖИМ ИНСТАЛЛЯТОРА
# ==============================================================================

CLI_LANG=""
for ARG in "$@"; do
    case "$ARG" in
        --lang=*|-l=*) CLI_LANG="${ARG#*=}" ;;
        --lang|-l)     CLI_LANG="NEXT" ;;
        *) [ "$CLI_LANG" = "NEXT" ] && CLI_LANG="$ARG" ;;
    esac
done

if [ -n "$CLI_LANG" ] && [ "$CLI_LANG" != "NEXT" ]; then
    APP_LANG="$CLI_LANG"
else
    echo "=============================================================================="
    echo "Select installer language / Выберите язык / Selecciona idioma / Sprache:"
    echo "  1) English   2) Русский   3) Español   4) Deutsch"
    echo "=============================================================================="
    printf "Choice [1]: "
    read -r LANG_CHOICE
    case "$LANG_CHOICE" in
        2) APP_LANG="ru" ;; 3) APP_LANG="es" ;; 4) APP_LANG="de" ;; *) APP_LANG="en" ;;
    esac
fi
case "$APP_LANG" in ru|en|es|de) ;; *) APP_LANG="en" ;; esac
load_lang_strings

banner

# 1. root
if [ "$(id -u)" -ne 0 ]; then
    die "$T_CHECK_ROOT"
fi

# 2. Место на /overlay
print_info "$T_CHECK_SPACE"
safe_clean_tmp
FREE_KB="$(df /overlay 2>/dev/null | tail -1 | awk '{print $4}')"
if [ -n "$FREE_KB" ]; then
    printf "$T_SPACE_OK\n" "$FREE_KB"
    if [ "$FREE_KB" -lt 15000 ]; then
        die "$(printf "$T_SPACE_LOW" "$FREE_KB")"
    fi
fi

# 2b. Если gate уже стоит — временно пропускаем прямой выход на время установки
[ -x /usr/share/passwall-gate.sh ] && /usr/share/passwall-gate.sh bypass 1800 >/dev/null 2>&1 || true

# 3. Интернет
print_info "$T_NET_CHECK"
if ! ping -c 1 -W 3 1.1.1.1 >/dev/null 2>&1 && ! ping -c 1 -W 3 8.8.8.8 >/dev/null 2>&1; then
    die "$T_NET_FAIL"
fi
print_ok "$T_NET_OK"

# 4. Дубликаты ядра Xray
if pkg_installed "xray-core" && pkg_installed "openwrt-xray"; then
    print_info "$T_CONFLICT_FIX"
    IRON_WRAP=1 opkg remove --force-depends xray-core >/dev/null 2>&1 || true
fi

# 5. GL.iNet / IronUpdate
if is_glinet; then
    print_info "$T_GL_DETECT"
    if [ ! -x /usr/sbin/ironupdate ]; then
        if fetch_to "$IRON_URL" /tmp/ironupdate.sh; then
            tr -d '\r' < /tmp/ironupdate.sh > /tmp/ironupdate.c && mv -f /tmp/ironupdate.c /tmp/ironupdate.sh
            chmod +x /tmp/ironupdate.sh
            sh /tmp/ironupdate.sh --lang="$APP_LANG" || true
            rm -f /tmp/ironupdate.sh
            print_ok "$(printf "$T_GL_INSTALLED" "$APP_LANG")"
            CHANGES_MADE=1
        fi
    else
        iron lang "$APP_LANG" >/dev/null 2>&1 || true
        iron unlock >/dev/null 2>&1 || true
        print_ok "$(printf "$T_GL_ACTIVE" "$APP_LANG")"
    fi
else
    print_info "$T_GL_SKIP"
fi

# 6. ПРЕДВАРИТЕЛЬНАЯ ПРОВЕРКА ДОСТУПНОСТИ ВСЕХ ФАЙЛОВ (ДО ДЛИННЫХ ОПЕРАЦИЙ)
print_info "$T_REPO_CHECK"
API_CACHE="/tmp/cb_pkg.$$"
rm -f "$API_CACHE"

if ! fetch_to "$API_URL" "$API_CACHE" || [ ! -s "$API_CACHE" ]; then
    rm -f "$API_CACHE"
    print_err "$(printf "$T_REPO_FAIL" "API Index")"
    die "$T_REPO_HINT"
fi

# Проверка наличия и доступности каждого необходимого компонента
for COMP_ITEM in "chinadns:chinadns-ng_2025.08.09-r1_mips_24kc.ipk" \
                 "dns2socks:dns2socks_2.1-r2_mips_24kc.ipk" \
                 "microsocks:microsocks_1.0.5-r1_mips_24kc.ipk" \
                 "tcping:tcping_0.3-r1_mips_24kc.ipk" \
                 "xray:openwrt-xray_26.9.9-1_mips_24kc.ipk" \
                 "passwall:22.03-_luci-app-passwall_26.9.27_all.ipk"; do
    C_K="${COMP_ITEM%%:*}"
    C_F="${COMP_ITEM#*:}"
    FOUND_FILE=""
    get_latest_remote_pkg "$C_K" >/tmp/.lw.$$ 2>/dev/null && FOUND_FILE=$(cat /tmp/.lw.$$)
    rm -f /tmp/.lw.$$
    FOUND_FILE=${FOUND_FILE:-"$C_F"}

    # Проверка доступности скачивания без двойного расхода трафика
    if ! check_url_reachable "$BASE_URL/$FOUND_FILE"; then
        rm -f "$API_CACHE"
        print_err "$(printf "$T_REPO_FAIL" "$FOUND_FILE")"
        die "$T_REPO_HINT"
    fi
done
print_ok "$T_REPO_OK"

# 7. Обновление фидов — выполняется только если все файлы гарантированно доступны
print_info "$T_UPDATING"
set +e
opkg update
set -e

# 8. Базовые зависимости, включая зависимости luci-app-passwall
print_info "$T_DEPS_INSTALL"
set +e
for DEP in bash curl wget coreutils-timeout coreutils-base64 coreutils-nohup lyaml luci-compat kmod-ipt-iprange kmod-ipt-socket; do
    if ! pkg_installed "$DEP"; then
        opkg install "$DEP" >/dev/null 2>&1 && CHANGES_MADE=1
    fi
done
modprobe xt_socket 2>/dev/null
set -e
print_ok "$T_DEPS_OK"

# 9. Компоненты: версии сверяются по точным именам; ядро раньше интерфейса
print_info "$T_AUDIT_COMP"
install_smart_pkg "chinadns"   "chinadns-ng_2025.08.09-r1_mips_24kc.ipk"  "chinadns-ng"
install_smart_pkg "dns2socks"  "dns2socks_2.1-r2_mips_24kc.ipk"           "dns2socks"
install_smart_pkg "microsocks" "microsocks_1.0.5-r1_mips_24kc.ipk"        "microsocks"
install_smart_pkg "tcping"     "tcping_0.3-r1_mips_24kc.ipk"              "tcping"
install_smart_pkg "xray"       "openwrt-xray_26.9.9-1_mips_24kc.ipk"      "Xray"
install_smart_pkg "passwall"   "22.03-_luci-app-passwall_26.9.27_all.ipk" "luci-app-passwall"

# 10. Конфигурация PassWall
print_info "$T_CONFIGURING"
uci -q batch <<EOF
set passwall.@global[0].enabled='1'
set passwall.@global[0].udp_node='tcp'
set passwall.@global[0].tcp_proxy_mode='global'
set passwall.@global[0].udp_proxy_mode='global'
set passwall.@global[0].use_direct_list='0'
set passwall.@global[0].use_proxy_list='0'
set passwall.@global[0].use_gfw_list='0'
set passwall.@global[0].chn_list='0'
set passwall.@global[0].remote_dns='8.8.4.4'
set passwall.@global[0].dns_mode='udp'
set passwall.@global_forwarding[0].prefer_nft='0'
set passwall.@global_forwarding[0].tcp_no_redir_ports='disable'
set passwall.@global_forwarding[0].udp_no_redir_ports='1:65535'
set passwall.@global_forwarding[0].tcp_redir_ports='1:65535'
set passwall.@global_forwarding[0].udp_redir_ports='1:65535'
commit passwall
EOF
uci -q del passwall.@global[0].udp_no_redir_ports 2>/dev/null || true
uci -q del passwall.@global[0].filter_proxy_mode 2>/dev/null || true
uci -q del passwall.@global[0].china_list 2>/dev/null || true
uci -q commit passwall
print_ok "$T_CONF_OK"

# 10b. Системные исправления (zram, watchdog, лимиты памяти и др.)
apply_router_fixes

# 11. Менеджер
print_info "$T_MANAGER_INST"
cp -f "$0" /usr/bin/passwall
chmod 755 /usr/bin/passwall
echo "$APP_LANG" > "$CONF_LANG"
print_ok "$T_MANAGER_OK"

# 12. Очистка
print_info "$T_CLEANUP"
safe_clean_tmp
rm -f "$0" 2>/dev/null || true

echo
printf "${GREEN}==============================================================================${RESET}\n"
printf "${GREEN} %s${RESET}\n" "$T_SUCCESS"
if [ "$CHANGES_MADE" -eq 1 ]; then
    printf "${YELLOW} %s${RESET}\n" "$T_REBOOTING"
    printf "${GREEN}==============================================================================${RESET}\n"
    echo
    sleep 10
    reboot
else
    printf "${GREEN} %s${RESET}\n" "$T_ALL_OK"
    printf "${GREEN}==============================================================================${RESET}\n"
    echo
fi