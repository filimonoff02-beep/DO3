#!/bin/bash
dos2unix config.conf >/dev/null 2>&1

# Цветовая палитра
declare -A color_names=(
    [1]="white"  [2]="red"  [3]="green"
    [4]="blue"   [5]="purple" [6]="black"
)

declare -A fg_colors=(
    [1]='97'  [2]='91'  [3]='92'
    [4]='94'  [5]='35'  [6]='90'
)

declare -A bg_colors=(
    [1]='107'  [2]='101'  [3]='102'
    [4]='104'  [5]='105'  [6]='100'
)

# Цвета по умолчанию
DEFAULT_COLUMN1_BG=6    # black
DEFAULT_COLUMN1_FG=1    # white
DEFAULT_COLUMN2_BG=2    # red
DEFAULT_COLUMN2_FG=4    # blue

# Чтение конфигурационного файла
CONFIG_FILE="config.conf"
declare -A config

if [ -f "$CONFIG_FILE" ]; then
    while IFS='=' read -r key value; do
        config["$key"]="$value"
    done < "$CONFIG_FILE"
else
    echo "Конфигурационный файл не найден, используются цвета по умолчанию"
fi

# Проверка и установка параметров
check_and_set_param() {
    local param_name=$1
    local default_value=$2
    local -n param_value=$3
    local -n is_set=$4

    if [[ -n "${config[$param_name]}" ]] && [[ -n "${color_names[${config[$param_name]}]}" ]]; then
        param_value="${config[$param_name]}"
        is_set=true
    else
        param_value="$default_value"
        is_set=false
    fi
}

# Инициализация переменных
check_and_set_param "column1_background" "$DEFAULT_COLUMN1_BG" column1_background has_col1_bg
check_and_set_param "column1_font_color" "$DEFAULT_COLUMN1_FG" column1_font_color has_col1_fg
check_and_set_param "column2_background" "$DEFAULT_COLUMN2_BG" column2_background has_col2_bg
check_and_set_param "column2_font_color" "$DEFAULT_COLUMN2_FG" column2_font_color has_col2_fg

# Проверка совпадения цветов
if [[ "$column1_background" == "$column1_font_color" || "$column2_background" == "$column2_font_color" ]]; then
    echo "Ошибка: цвет фона и текста не должны совпадать."
    exit 1
fi

# Функция форматирования вывода (исправлено!)
format_output() {
    local name=$1
    local value=$2
    echo -e "\033[${bg_colors[$column1_background]};${fg_colors[$column1_font_color]}m${name}\033[0m = \033[${bg_colors[$column2_background]};${fg_colors[$column2_font_color]}m${value}\033[0m"
}

# 1. Получение имени хоста
HOSTNAME=$(hostname)

# 2. Получение часового пояса 
if [ -f /etc/timezone ]; then
    TIMEZONE=$(cat /etc/timezone)
else
    TIMEZONE=$(date +%Z)
fi
UTC_OFFSET=$(date +%z)
TIMEZONE="$TIMEZONE UTC ${UTC_OFFSET:0:3}:${UTC_OFFSET:3:2}"

# 3. Текущий пользователь
USER=$(whoami)

# 4. Информация об ОС
OS=$(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)

# 5. Текущая дата и время
DATE=$(date "+%d %B %Y г. %H:%M:%S")

# 6. Время работы системы
UPTIME=$(uptime -p | sed 's/up //')

# 7. Время работы в секундах
UPTIME_SEC=$(cut -d' ' -f1 /proc/uptime)

# 8. IP-адрес и маска
NET_INFO=$(ip -o -4 addr show | awk '/scope global/ {print $4}')
IP=${NET_INFO%/*}
MASK_CIDR=${NET_INFO#*/}

# Преобразование CIDR в обычную маску 
case $MASK_CIDR in
    8)   MASK="255.0.0.0";;
    16)  MASK="255.255.0.0";;
    24)  MASK="255.255.255.0";;
    *)   MASK="255.255.255.0";;  # По умолчанию для простоты
esac

# 9. Шлюз по умолчанию
GATEWAY=$(ip route | awk '/default/ {print $3}')

# 10. Оперативная память (в ГБ) - исправленный вариант
MEM_INFO=$(free -b | grep Mem)
TOTAL=$(echo $MEM_INFO | awk '{print $2}')
USED=$(echo $MEM_INFO | awk '{print $3}')
FREE=$(echo $MEM_INFO | awk '{print $4}')

RAM_TOTAL=$(awk "BEGIN {printf \"%.3f\", $TOTAL/1073741824}")
RAM_USED=$(awk "BEGIN {printf \"%.3f\", $USED/1073741824}")
RAM_FREE=$(awk "BEGIN {printf \"%.3f\", $FREE/1073741824}")

# 11. Дисковое пространство (в МБ)
read _ TOTAL USED FREE _ <<< $(df -BM / | tail -1)
SPACE_ROOT=${TOTAL%M}
SPACE_ROOT_USED=${USED%M}
SPACE_ROOT_FREE=${FREE%M}

# Вывод информации
format_output "HOSTNAME" "$HOSTNAME"
format_output "TIMEZONE" "$TIMEZONE"
format_output "USER" "$USER"
format_output "OS" "$OS"
format_output "DATE" "$DATE"
format_output "UPTIME" "$UPTIME"
format_output "UPTIME_SEC" "$UPTIME_SEC"
format_output "IP" "$IP"
format_output "MASK" "$MASK"
format_output "GATEWAY" "$GATEWAY"
format_output "RAM_TOTAL" "$RAM_TOTAL"
format_output "RAM_USED" "$RAM_USED"
format_output "RAM_FREE" "$RAM_FREE"
format_output "SPACE_ROOT" "$SPACE_ROOT"
format_output "SPACE_ROOT_USED" "$SPACE_ROOT_USED"
format_output "SPACE_ROOT_FREE" "$SPACE_ROOT_FREE"

# Вывод цветовой схемы 
echo -e "\nColor scheme:"
print_color_info() {
    local param=$1
    local value=$2
    local default=$3
    local is_set=$4

    if [[ "$is_set" == "true" ]]; then
        echo "Column $param = $value (${color_names[$value]})"
    else
        echo "Column $param = default (${color_names[$default]})"
    fi
}

print_color_info "1 background" "$column1_background" "$DEFAULT_COLUMN1_BG" "$has_col1_bg"
print_color_info "1 font color" "$column1_font_color" "$DEFAULT_COLUMN1_FG" "$has_col1_fg"
print_color_info "2 background" "$column2_background" "$DEFAULT_COLUMN2_BG" "$has_col2_bg"
print_color_info "2 font color" "$column2_font_color" "$DEFAULT_COLUMN2_FG" "$has_col2_fg"