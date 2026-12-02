
waypoint(){
    local ins=$1
    local roygbv="roygbv"
    declare -i index=0
    declare -i colorIndex=0
    declare -t totalCount=0
    while (( index < ${#ins})); do
        ((colorIndex+=1))
        if (( colorIndex > 5)); then
            ((colorIndex=0))
        fi
        local colorVal=${roygbv:colorIndex:1}
        local searchVal=${ins:index:1}
        if [[ "$colorVal" == "$searchVal" ]]; then
            ((index+=1))
        fi
        ((totalCount+=1))
    done
    echo "total moves $totalCount"
}

tumbler(){
    local ins="$1"
    ins="${ins//r/1}"
    ins="${ins//v/2}"
    ins="${ins//b/3}"
    ins="${ins//g/4}"
    ins="${ins//y/5}"
    ins="${ins//o/6}"
    sorted="$(echo $ins | grep -o . | sort -n | tr -d "\n")"
    sorted="${sorted//1/r}"
    sorted="${sorted//2/v}"
    sorted="${sorted//3/b}"
    sorted="${sorted//4/g}"
    sorted="${sorted//5/y}"
    sorted="${sorted//6/o}"
    waypoint $sorted
}

cmd="${1}"
shift || true

if declare -f "$cmd" > /dev/null; then
    "$cmd" "$@"
else 
    echo "Unknown command: $cmd" >&2
    exit 1
fi 