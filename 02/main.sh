#!/bin/bash
# dos2unix config.conf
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
echo "HOSTNAME        = $HOSTNAME"
echo "TIMEZONE        = $TIMEZONE"
echo "USER            = $USER"
echo "OS              = $OS"
echo "DATE            = $DATE"
echo "UPTIME          = $UPTIME"
echo "UPTIME_SEC      = $UPTIME_SEC"
echo "IP              = $IP"
echo "MASK            = $MASK"
echo "GATEWAY         = $GATEWAY"
echo "RAM_TOTAL       = $RAM_TOTAL ГБ"
echo "RAM_USED        = $RAM_USED ГБ"
echo "RAM_FREE        = $RAM_FREE ГБ"
echo "SPACE_ROOT      = $SPACE_ROOT МБ"
echo "SPACE_ROOT_USED = $SPACE_ROOT_USED МБ"
echo "SPACE_ROOT_FREE = $SPACE_ROOT_FREE МБ"

# Предложение сохранить в файл
read -p "Сохранить в файл? (Y/N): " answer
if [[ "$answer" =~ ^[Yy]$ ]]; then
    FILENAME=$(date +"%d_%m_%y_%H_%M_%S").status
    {
        echo "HOSTNAME = $HOSTNAME"
        echo "TIMEZONE = $TIMEZONE"
        echo "USER = $USER"
        echo "OS = $OS"
        echo "DATE = $DATE"
        echo "UPTIME = $UPTIME"
        echo "UPTIME_SEC = $UPTIME_SEC"
        echo "IP = $IP"
        echo "MASK = $MASK"
        echo "GATEWAY = $GATEWAY"
        echo "RAM_TOTAL = $RAM_TOTAL ГБ"
        echo "RAM_USED = $RAM_USED ГБ"
        echo "RAM_FREE = $RAM_FREE ГБ"
        echo "SPACE_ROOT = $SPACE_ROOT МБ"
        echo "SPACE_ROOT_USED = $SPACE_ROOT_USED МБ"
        echo "SPACE_ROOT_FREE = $SPACE_ROOT_FREE МБ"
    } > "$FILENAME"
    echo "Данные сохранены в $FILENAME"
else
    echo "Сохранение отменено"
fi