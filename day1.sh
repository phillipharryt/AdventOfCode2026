#!/usr/bin/env bash


multiplier(){
    ## order = 'forward' or 'reverse'
    local filename="$1" order="$2"
    if [[ "$order" == "forward" ]]; then
        local top3="$(cat $filename | sort | uniq --count | sed 's/^\s*//'| sort -nr | head -3)"
    elif [[ "$order" == "reverse" ]]; then
        local top3="$(cat $filename | sort | uniq --count | sed 's/^\s*//'| sort -n | head -3)"
    fi

    IFS=$'\n'
    local lines=($top3)
    unset IFS
    declare -i baseVal=1
    for element in "${lines[@]}"; do
        local numpart=${element:2}
        echo "$numpart"
        baseVal=$(( baseVal * numpart ))
    done
    echo $baseVal
}

cmd="${1}"
shift || true

if declare -f "$cmd" > /dev/null; then
    "$cmd" "$@"
else 
    echo "Unknown command: $cmd" >&2
    exit 1
fi 

## below was my original idea, I abandoned it 
# splitter(){
#     local filename="$1"
#     IFS=$'\n'
#     local filestring=$(cat $filename)
#     local lines=($filestring)
#     echo ${#lines[@]}
#     declare -A counts
#     for element in "${lines[@]}"
#         do
#             if [[ -v counts[$element] ]]; then
#                 local currentval=counts[$element]
#                 currentVal+=1
#                 counts[$element]=currentVal
#             else
#                 counts[$element]=
#         done
# }
