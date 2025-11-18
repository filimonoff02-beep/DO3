#!/bin/bash

# Цветовая палитра в двух асоциативных массивах
declare -A fg_colors
fg_colors[1]='97'   # Белый
fg_colors[2]='91'   # Красный
fg_colors[3]='92'   # Зелёный
fg_colors[4]='94'   # Синий
fg_colors[5]='35'   # Фиолетовый
fg_colors[6]='90'   # Чёрный

declare -A bg_colors
bg_colors[1]='107'   # Белый
bg_colors[2]='101'   # Красный
bg_colors[3]='102'   # Зелёный
bg_colors[4]='104'   # Синий
bg_colors[5]='105'   # Фиолетовый
bg_colors[6]='100'   # Чёрный

# Проверка наличия параметров, если число аргументов не равно 4, вывожу ошибку
if [ $# -ne 4 ]; then
    echo -e "\033[91mОшибка: необходимо передать 4 параметра (фон/текст для названий и значений).\033[0m"
    exit 1
fi
#Пемеменные с записью арументов переданных, для бэкграунда и форграунда ключей и значений
BG_NAME=$1
FG_NAME=$2
BG_VALUE=$3
FG_VALUE=$4

# Проверка совпадения фона и текста, чтоб текст не сливался с фоном
if [[ "$BG_NAME" == "$FG_NAME" || "$BG_VALUE" == "$FG_VALUE" ]]; then
    echo -e "\033[91mОшибка: цвет фона и текста не должны совпадать.\033[0m" # \033[0m сброс цвета \033[91m красный цвет ошибки
    exit 1
fi

# Функция форматирования вывода
format_output() {
    local name=$1
    local value=$2
    local color_name="\033[${bg_colors[$BG_NAME]};${fg_colors[$FG_NAME]}m"
    local color_value="\033[${bg_colors[$BG_VALUE]};${fg_colors[$FG_VALUE]}m"

    echo -e "${color_name}${name}\033[0m = ${color_value}${value}\033[0m" # \033[0m сброс цвета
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