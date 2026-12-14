#!/usr/bin/env bash

set -euo pipefail

if ! command -v fuzzel &> /dev/null; then
    echo "Ошибка: fuzzel не установлен."
    exit 1
fi

wifi_connect() {
    if ! command -v nmcli &> /dev/null; then
        echo "Ошибка: nmcli не установлен."
        exit 1
    fi

    local networks_raw
    networks_raw=$(LC_MESSAGES=C nmcli -f active,ssid,signal,security,bssid -m multiline device wifi list --rescan yes 2>/dev/null || true)

    if [ -z "$networks_raw" ]; then
        echo "Нет доступных Wi-Fi сетей"
        exit 1
    fi

    local menu_entries
    menu_entries=$(
        awk '
            function flush_entry(    key) {
                if (bssid == "" || ssid == "--") {
                    return
                }
                key = (ssid == "" ? "<скрытая>_" bssid : ssid)
                if (active == "yes") {
                    active_keys[key] = 1
                }
                if (!(key in best_signal) || (signal + 0) > (best_signal[key] + 0)) {
                    best_signal[key] = signal + 0
                    best_security[key] = security
                    best_bssid[key] = bssid
                    best_ssid[key] = ssid
                }
            }
            function extract_value(line) {
                sub(/^[^:]+:[[:space:]]*/, "", line)
                sub(/[[:space:]]+$/, "", line)
                return line
            }
            /^ACTIVE:/ {
                flush_entry()
                active = extract_value($0)
                ssid = ""
                signal = 0
                security = ""
                bssid = ""
                next
            }
            /^SSID:/ {
                ssid = extract_value($0)
                next
            }
            /^SIGNAL:/ {
                signal = extract_value($0)
                next
            }
            /^SECURITY:/ {
                security = extract_value($0)
                next
            }
            /^BSSID:/ {
                bssid = extract_value($0)
                next
            }
            END {
                flush_entry()
                for (key in best_signal) {
                    if (key in active_keys) {
                        continue
                    }
                    label = (best_ssid[key] == "" ? "<скрытая сеть>" : best_ssid[key])
                    sec = (best_security[key] == "" || best_security[key] == "--" ? "" : " " best_security[key])
                    display = label " (сигнал: " best_signal[key] "%)" sec
                    printf "%d\t%s\t%s\t%s\n", best_signal[key], display, best_bssid[key], best_ssid[key]
                }
            }
        ' <<< "$networks_raw" | sort -t$'\t' -k1,1nr | cut -f2-
    )

    if [ -z "$menu_entries" ]; then
        echo "Нет других доступных сетей"
        exit 0
    fi

    local selected
    selected=$(fuzzel --dmenu --only-match -p "Wi-Fi: " --with-nth=1 <<< "$menu_entries" || true)

    if [ -z "$selected" ]; then
        echo "Сеть не выбрана"
        exit 0
    fi

    local chosen_bssid chosen_ssid
    chosen_bssid=$(printf '%s\n' "$selected" | cut -d$'\t' -f2)
    chosen_ssid=$(printf '%s\n' "$selected" | cut -d$'\t' -f3)

    echo "Подключение к: ${chosen_ssid:-<скрытая сеть>}"
    if [ -z "$chosen_ssid" ]; then
        nmcli device wifi connect "$chosen_bssid"
    else
        nmcli device wifi connect "$chosen_ssid"
    fi
}

unmount_device() {
    if ! command -v udisksctl &> /dev/null; then
        echo "Ошибка: udisksctl не установлен."
        exit 1
    fi

    local dump_raw
    dump_raw=$(LC_MESSAGES=C udisksctl dump 2>/dev/null || true)

    local menu_entries
    menu_entries=$(
        awk '
            function trim(s) {
                sub(/^[[:space:]]+/, "", s)
                sub(/[[:space:]]+$/, "", s)
                return s
            }
            function is_system_mount(path) {
                return (path == "/" || path == "/boot" || path ~ /^\/boot\// || path == "/nix" || path ~ /^\/nix\// || path == "/persist")
            }
            function add_mount(path) {
                path = trim(path)
                if (path == "") {
                    return
                }
                if (is_system_mount(path)) {
                    has_system_mount = 1
                }
                if (mount_points == "") {
                    mount_points = path
                } else {
                    mount_points = mount_points ", " path
                }
            }
            function flush_block(    shown_label) {
                if (!in_block || device == "" || mount_points == "") {
                    return
                }
                if (hint_system == "true" || hint_ignore == "true" || has_system_mount) {
                    return
                }
                shown_label = (label == "" ? "Без метки" : label)
                printf "%s: %s (%s)\t%s\n", device, shown_label, mount_points, device
            }
            /^\/org\/freedesktop\/UDisks2\/block_devices\// {
                flush_block()
                in_block = 1
                section = ""
                in_mount_points = 0
                device = ""
                label = ""
                hint_system = ""
                hint_ignore = ""
                mount_points = ""
                has_system_mount = 0
                next
            }
            /^\/org\/freedesktop\/UDisks2\// {
                flush_block()
                in_block = 0
                section = ""
                in_mount_points = 0
                next
            }
            !in_block {
                next
            }
            /^  org\.freedesktop\.UDisks2\./ {
                section = trim($0)
                in_mount_points = 0
                next
            }
            section == "org.freedesktop.UDisks2.Block:" {
                if (/^    Device:/) {
                    sub(/^    Device:/, "")
                    device = trim($0)
                } else if (/^    IdLabel:/) {
                    sub(/^    IdLabel:/, "")
                    label = trim($0)
                } else if (/^    HintSystem:/) {
                    sub(/^    HintSystem:/, "")
                    hint_system = trim($0)
                } else if (/^    HintIgnore:/) {
                    sub(/^    HintIgnore:/, "")
                    hint_ignore = trim($0)
                }
                next
            }
            section == "org.freedesktop.UDisks2.Filesystem:" {
                if (/^    MountPoints:/) {
                    in_mount_points = 1
                    sub(/^    MountPoints:/, "")
                    add_mount($0)
                } else if (in_mount_points && /^        /) {
                    add_mount($0)
                } else if (/^    [A-Za-z]+:/) {
                    in_mount_points = 0
                }
                next
            }
            END {
                flush_block()
            }
        ' <<< "$dump_raw"
    )

    if [ -z "$menu_entries" ]; then
        echo "Нет смонтированных устройств"
        exit 0
    fi

    local selected
    selected=$(fuzzel --dmenu --only-match -p "Отмонтировать: " --with-nth=1 <<< "$menu_entries" || true)

    if [ -z "$selected" ]; then
        echo "Устройство не выбрано"
        exit 0
    fi

    local device_path
    device_path=$(printf '%s\n' "$selected" | cut -d$'\t' -f2)
    echo "Отмонтирование: $device_path"
    udisksctl unmount --block-device "$device_path"
}

bluetooth_manage() {
    if ! command -v bluetoothctl &> /dev/null; then
        echo "Ошибка: bluetoothctl не установлен."
        exit 1
    fi

    local paired_raw connected_raw
    paired_raw=$(bluetoothctl devices Paired 2>/dev/null || true)

    if [ -z "$paired_raw" ]; then
        echo "Нет спаренных Bluetooth устройств"
        exit 0
    fi

    connected_raw=$(bluetoothctl devices Connected 2>/dev/null || true)

    local menu_entries
    menu_entries=$(
        CONNECTED_DEVICES="$connected_raw" awk '
            BEGIN {
                n = split(ENVIRON["CONNECTED_DEVICES"], lines, "\n")
                for (i = 1; i <= n; i++) {
                    if (lines[i] ~ /^Device [0-9A-Fa-f:]{17}( |$)/) {
                        split(lines[i], parts, " ")
                        connected[parts[2]] = 1
                    }
                }
            }
            /^Device [0-9A-Fa-f:]{17} / {
                mac = $2
                name = $0
                sub(/^Device [0-9A-Fa-f:]{17} /, "", name)
                if (mac in connected) {
                    status = "подключено"
                    order = 0
                } else {
                    status = "отключено"
                    order = 1
                }
                printf "%d\t%s (%s)\t%s\t%s\n", order, name, status, mac, status
            }
        ' <<< "$paired_raw" | sort -t$'\t' -k1,1n -k2,2 | cut -f2-
    )

    if [ -z "$menu_entries" ]; then
        echo "Нет спаренных Bluetooth устройств"
        exit 0
    fi

    local selected
    selected=$(fuzzel --dmenu --only-match -p "Bluetooth: " --with-nth=1 <<< "$menu_entries" || true)

    if [ -z "$selected" ]; then
        echo "Устройство не выбрано"
        exit 0
    fi

    local chosen_mac chosen_status
    chosen_mac=$(printf '%s\n' "$selected" | cut -d$'\t' -f2)
    chosen_status=$(printf '%s\n' "$selected" | cut -d$'\t' -f3)

    if [ "$chosen_status" = "подключено" ]; then
        echo "Отключение: $chosen_mac"
        bluetoothctl disconnect "$chosen_mac"
    else
        echo "Подключение: $chosen_mac"
        bluetoothctl connect "$chosen_mac"
    fi
}

show_help() {
    cat << EOF
Использование: $0 <команда>

Команды:
    wifi, w         Подключиться к Wi-Fi сети (через nmcli)
    unmount, u      Отмонтировать устройство (через udisksctl)
    bluetooth, bt   Управление Bluetooth устройствами (через bluetoothctl)
    help, h         Показать эту справку
EOF
}

case "${1:-}" in
    wifi|w)
        wifi_connect
        ;;
    unmount|umount|u)
        unmount_device
        ;;
    bluetooth|bt)
        bluetooth_manage
        ;;
    help|h|--help|-h)
        show_help
        ;;
    *)
        echo "Неизвестная команда: ${1:-}"
        show_help
        exit 1
        ;;
esac
