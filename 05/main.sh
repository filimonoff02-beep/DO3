#!/bin/bash
START=$(date +%s.%N) # Запоминаем время начала работы скрипта в секундах и наносекундах 

# Проверка аргументов
if [ $# -ne 1 ]; then
    echo "Error: Script requires exactly one argument." >&2
    exit 1
fi

dir="$1"

# Проверка завершающего /
if [[ "${dir: -1}" != "/" ]]; then
    echo "Error: Path must end with a '/'." >&2
    exit 1
fi

# Проверка существования каталога
if [ ! -d "$dir" ]; then
    echo "Error: Directory '$dir' does not exist." >&2
    exit 1
fi

# 1. Общее количество папок
folder_count=$(find "$dir" -type d 2>/dev/null | wc -l)
echo "Total number of folders (including all nested ones) = $((folder_count - 1))"

# 2. Топ-5 папок по размеру
echo "TOP 5 folders of maximum size arranged in descending order (path and size):"
du -h --max-depth=1 "$dir" 2>/dev/null | sort -hr | head -n 6 | tail -n 5 | while read -r size path; do
    echo "$path/ | $size"
done | nl -w1 -s" - " | awk -F'|' '{printf "%s - %s, %s\n", $1, $2, $3}'

# 3. Общее количество файлов
file_count=$(find "$dir" -type f 2>/dev/null | wc -l)
echo "Total number of files = $file_count"

# 4. Подсчет типов файлов
conf_count=$(find "$dir" -type f -name "*.conf" 2>/dev/null | wc -l)
text_count=$(find "$dir" -type f -exec file --mime-type {} + 2>/dev/null | grep -c 'text/')
exec_count=$(find "$dir" -type f -executable 2>/dev/null | wc -l)
log_count=$(find "$dir" -type f -name "*.log" 2>/dev/null | wc -l)
archive_count=$(find "$dir" -type f \( -name "*.tar" -o -name "*.gz" -o -name "*.zip" -o -name "*.xz" -o -name "*.rar" \) 2>/dev/null | wc -l)
symlink_count=$(find "$dir" -type l 2>/dev/null | wc -l)

echo "Number of:"
echo "Configuration files (with the .conf extension) = $conf_count"
echo "Text files = $text_count"
echo "Executable files = $exec_count"
echo "Log files (with the extension .log) = $log_count"
echo "Archive files = $archive_count"
echo "Symbolic links = $symlink_count"

# 5. Топ-10 файлов по размеру
echo "TOP 10 files of maximum size arranged in descending order (path, size and type):"
find "$dir" -type f -exec du -b {} + 2>/dev/null | sort -nr | head -n 10 | while read -r size file; do
    type=$(file -b --mime-type "$file" 2>/dev/null)
    echo "$file | $(numfmt --to=iec "$size") | ${type##*/}"
done | nl -w1 -s" - " | awk -F'|' '{printf "%s - %s, %s, %s\n", $1, $2, $3, $4}'

# 6. Топ-10 исполняемых файлов
echo "TOP 10 executable files of the maximum size arranged in descending order (path, size and MD5 hash):"
find "$dir" -type f -executable -exec du -b {} + 2>/dev/null | sort -nr | head -n 10 | while read -r size file; do
    hash=$(md5sum "$file" 2>/dev/null | awk '{print $1}')
    echo "$file | $(numfmt --to=iec "$size") | $hash"
done | nl -w1 -s" - " | awk -F'|' '{printf "%s - %s, %s, %s\n", $1, $2, $3, $4}'

# Время выполнения
END=$(date +%s.%N)
EXEC_TIME=$(echo "$END - $START" | bc)
printf "Script execution time (in seconds) = %.3f\n" "$EXEC_TIME"