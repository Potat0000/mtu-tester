#!/usr/bin/env bash
set -o nounset

readonly MIN_MTU=1280
readonly MAX_MTU=${2:-1500}

current_low=$MIN_MTU
current_high=$MAX_MTU

[[ -z "${1:-}" ]] && (echo "Usage: $0 <destination> [<max_mtu>=1500]"; exit 1)
target_host="$1"

test_mtu() {
    local mtu="$1"
    local packet_size
    packet_size=$( [[ $target_host =~ : ]] && echo $(( mtu - 48 )) || echo $(( mtu - 28 )) )
    ping -c 2 -W 1 -i 0.2 -M "do" -s "$packet_size" "$target_host" &>/dev/null
    return $?
}

gen_bar() {
    local low=$1
    local high=$2
    local current="${3:-}"

    local width=$(( $( tput cols 2>/dev/null || echo 80 ) - 26 ))
    local start=$(( (low - MIN_MTU) * (width - 1) / (MAX_MTU - MIN_MTU) ))
    local end=$(( (high - MIN_MTU) * (width - 1) / (MAX_MTU - MIN_MTU) ))
    [[ $start -lt 0 ]] && start=0

    local empty_char="░"
    local bar_char="\e[1;37m▒\e[0m"
    local marker_char="\e[1;37m█\e[0m"

    local part_empty_left=""
    local part_fill_left=""
    local part_marker=""
    local part_fill_right=""
    local part_empty_right=""

    if [[ -n "$current" ]]; then
        local cur_pos=$(( (current - MIN_MTU) * (width - 1) / (MAX_MTU - MIN_MTU) ))

        [[ $cur_pos -lt 0 ]] && cur_pos=0
        [[ $cur_pos -ge $width ]] && cur_pos=$((width - 1))

        local len_empty_left=$start
        local len_fill_left=$(( cur_pos - start ))
        local len_fill_right=$(( end - cur_pos ))
        local len_empty_right=$(( width - 1 - end ))

        [[ $len_fill_left -lt 0 ]] && len_fill_left=0
        [[ $len_fill_right -lt 0 ]] && len_fill_right=0
        [[ $len_empty_right -lt 0 ]] && len_empty_right=0

        [[ $len_fill_left -gt 0 ]] && printf -v part_fill_left "%*s" "$len_fill_left" "" && part_fill_left="${part_fill_left// /$bar_char}"
        [[ $len_fill_right -gt 0 ]] && printf -v part_fill_right "%*s" "$len_fill_right" "" && part_fill_right="${part_fill_right// /$bar_char}"

        part_marker="$marker_char"
    else
        local len_empty_left=$start
        local len_fill=$(( end - start + 1 ))
        local len_empty_right=$(( width - 1 - end ))

        [[ $len_fill -lt 0 ]] && len_fill=0
        [[ $len_empty_right -lt 0 ]] && len_empty_right=0

        [[ $len_fill -gt 0 ]] && printf -v part_fill_left "%*s" "$len_fill" "" && part_fill_left="${part_fill_left// /$bar_char}"
    fi

    local len_empty_left=$start
    if [[ $len_empty_left -gt 0 ]]; then
        printf -v part_empty_left "%*s" "$len_empty_left" ""
        part_empty_left="${part_empty_left// /$empty_char}"
    fi
    if [[ $len_empty_right -gt 0 ]]; then
        printf -v part_empty_right "%*s" "$len_empty_right" ""
        part_empty_right="${part_empty_right// /$empty_char}"
    fi

    echo "${part_empty_left}${part_fill_left}${part_marker}${part_fill_right}${part_empty_right}"
}

cleanup() {
    final_bar=$( gen_bar "$current_low" "$current_high" )
    echo -e "\e[0m\e[1A\rInterrupted! [$final_bar] ${current_low}-${current_high}\e[K"
    tput cnorm
    exit 130
}
trap cleanup INT

tput civis
echo -e "Probting MTU for ${target_host}..."

while (( current_low < current_high )); do
    mid=$(( (current_low + current_high + 1) / 2 ))

    bar=$( gen_bar "$current_low" "$current_high" "$mid" )
    echo -ne "\rTesting $mid [$bar] $current_low-$current_high\e[K"

    if test_mtu "$mid"; then
        current_low=$mid
    else
        current_high=$(( mid - 1 ))
    fi
done

final_bar=$( gen_bar "$current_low" "$current_low" "$current_low" )
echo -e "\rMax MTU $current_low [$final_bar] $MIN_MTU-$MAX_MTU\e[K"
tput cnorm
