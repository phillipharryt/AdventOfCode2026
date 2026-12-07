lines=""


countline(){
    ## turns a line into index|index|
    local inputLine="$1"
    local returnString=""
    for (( i=0; i<${#inputLine}; i++ )); do
        if [[ "${inputLine:$i:1}" == "#" ]]; then 
            returnString+="${i}|"
        fi
    done
    echo "$returnString"
}

convertToIndexes(){
    ## Inputs:
    ## $1 Filename: input file with #...# text format
    ## Expected Behaviour
    ## Coverts each line into a string, in the form |index|index| of each # 
    ## writes this to counted.txt
    local originalFile=($(cat "$1"))
    local newFileText=""
    for element in "${originalFile[@]}"; do
        local counted=$(countline $element)
        if [[ "$counted" == "" ]]; then
            newFileText+="X"
        fi
        newFileText+="|${counted}"
        newFileText+="\n"
    done
    if [[ -f "counted.txt" ]]; then
        rm "counted.txt" 
    fi 
    printf $newFileText >> "counted.txt"
}


indexesToPerms(){
    # input is a string of numbers like 1|2|3|
    ## prints all the permutations of its pairs
    ### perms will return a string 
    local input="$1"
    local trimmed=${input:1}
    IFS='|' read -ra SPLAT <<< $trimmed
    local returnstring=""
    for firstIndex in ${!SPLAT[@]}; do
        local firstPair=${SPLAT[$firstIndex]}
        for (( secondIndex=$firstIndex+1; secondIndex<${#SPLAT[@]}; secondIndex++ )); do 
            local secondPair=$[SPLAT[$secondIndex]]
            returnString+="${firstPair},${secondPair}|"
        done
    done
    echo $returnString
}


convertIndexesToPerms(){
    ## Inputs:
    ## $1 Filename: input file with |index|index format 
    ## Expected Behaviour:
    ## turns each line into a permutation of the numbers 
    ## Writes to perms.txt
    local fileText=$(cat "$1")
   
    readarray -t rows <<<"$fileText"
    for element in "${rows[@]}"; do
        local perms=$(indexesToPerms $element)
        if [[ "$perms" == "" ]]; then
            newFileText+="X"
        fi 
        newFileText+="|$perms"
        newFileText+="\n"
    done
    if [[ -f "perms.txt" ]]; then 
        rm "perms.txt"
    fi
    printf $newFileText >> "perms.txt"
}

declare -a perms
declare -a indexes 

loadPerms(){
    local fileText=$(cat "$1")
    readarray -t perms <<<"$fileText"   
}

loadIndexes(){
    local fileText=$(cat "$1")
    readarray -t indexes <<<"$fileText"
}

declare -i totalSquares=0

parseSingleRow(){
    if [[ "$1" == "X" ]]; then
        return
    fi
    local fileText="$1"
    fileText="${fileText:1}"
    readarray -d "|" -t thisRow <<<"$fileText"
    for element in ${thisRow[@]}; do
        readarray -d "," -t nums <<<"$element"
        declare -i distance=$(( ${nums[1]} - ${nums[0]} ))
        declare -i checkLine=$(( $2 + $distance))
        if (( checkLine < ${#perms[@]} )); then
            local comparisonLine=${perms[$checkLine]}
            if [[ $comparisonLine == *"|${element}|"* ]]; then 
                totalSquares+=1 
            fi
        fi
    done   
}

parsePerms(){
    ### for each element in the array, will call parseSingleRow, passing it in 
    ## plus the row's index 
    declare -i index=0
    for element in ${perms[@]}; do
        parseSingleRow $element $index
        index+=1
    done
}

wrapper(){
    ## pass in original filename
    convertToIndexes "$1"
    convertIndexesToPerms "counted.txt"
    loadPerms "perms.txt"
    parsePerms 
    echo "total count = ${totalSquares}"
}


### Below is solution for 2nd part 

function checkpointExists(){
    declare -i rowNum="$1"
    local matchString="$2" 
    if (( $rowNum < ${#indexes[@]} )); then
        local comparisonLine=${indexes[$rowNum]}
        if [[ $comparisonLine == *"|${matchString}|"* ]]; then
            true
            return
        fi
    fi
    false 
    return
}

declare -i totalRotatedCount=0

rotatePoint(){
    ## 
    declare -i rowNum="$1"
    declare -i index="$2"
    declare -i rowOffset=1

    declare -i startRow=$(( $rowNum + 1 ))
    for element in ${indexes[@]:$startRow}; do
        readarray -d "|" -t thisRow <<<"$element"
        for comparisonIndex in ${thisRow[@]}; do
            if (( $comparisonIndex > $index )); then
                declare -i currentRow=$(( $rowNum + $rowOffset))
                declare -i firstOffset=$rowOffset
                declare -i secondOffset=$(( $comparisonIndex - $index ))

               
                declare -i componenta1=$currentRow
                declare -i componenta2=$comparisonIndex
    
                declare -i componentb1=$(( $componenta1 + $secondOffset )) 
                declare -i componentb2=$(( $componenta2 - $firstOffset )) 
                
                if ! checkpointExists $componentb1 $componentb2 ; then
                    continue           
                fi
                declare -i componentc1=$(( $componentb1 - $firstOffset ))
                declare -i componentc2=$(( $componentb2 - $secondOffset ))
                if ! checkpointExists $componentc1 $componentc2 ; then
                    continue
                fi 
                totalRotatedCount+=1
            fi
        done
        rowOffset+=1
    done 
}


function checkAllRotationPoints(){
    declare -i index=0
    for element in ${indexes[@]}; do
        readarray -d "|" -t thisRow <<<"$element"
        for element in ${thisRow[@]}; do
            rotatePoint $index $element
        done
        index+=1
    done
}


wrapper2(){
    ## pass in original filename
    convertToIndexes "$1" 
    loadIndexes "counted.txt"
    checkAllRotationPoints
    echo "total count $totalRotatedCount"
}

combined(){
    convertToIndexes "$1" 
    loadIndexes "counted.txt"
    checkAllRotationPoints
    echo "total rotated $totalRotatedCount"
    convertIndexesToPerms "counted.txt"
    loadPerms "perms.txt"
    parsePerms 
    echo "total count = ${totalSquares}"
    declare -i combination=$(( $totalSquares + $totalRotatedCount ))
    echo "combined = $combination"

}

cmd="${1}"
shift || true

if declare -f "$cmd" > /dev/null; then
    "$cmd" "$@"
else 
    echo "Unknown command: $cmd" >&2
    exit 1
fi 