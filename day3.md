## Day 3

We're given a map and told to find the squares within it, marked by hashes in a field of dots.  

Squares can be within or overlap other squares. 

I picture solving this with a radar-like scanning.  
Starting on the top-left, look 1 to the right, if it's a hash look for corresponding hashes in the next row in the same positions.  

I had a thought that I could turn each row into a list of numbers where there are hashes.  

So a in input row might look like

```
..##.#
```
and I would turn it into 

```
2,3,5
``` 

And I would see (2,3), and check if the next column has a (2,3) in it, 
then I would see (2,5), and as it's 2 apart, check 2 rows further, to see if it has (2,5), then check (3,5). 

I'll start with a function that turns a line into a 'counted line' 

```bash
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
```

and then call this for each row 

```bash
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
```

I realise it'll be easier if I store these (2,3), (2,5) pairs before traversing. Then I can do an exact match on a substring.  
Say I saw (2,3) on a row. The distance is 1, so I look for exactly the string '(2,3)' 1 row after the current row. 

I'll parse a row into permutations by basically doing 2 loops. 
Which would be dead easy in python but is a little more difficult in bash. 
Here's what I land on for turning one row (in string form) into a permutation string. 
I decide on permutations being |1,2| this form 

```bash 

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
```

and then I made a function for calling this on each line. I'll skip putting it here for brevity. 


Now that I have a file of permutations, I need to read it, and for each permutation in each row get the distance, then look for the corresponding row. 
This will involve loading the permutations array into a local variable, running a function to parse a row, and a function to search a given row for a given substring.  

I realise I don't need a separate function for finding a match, I can just look in the perms array for the exact substring I'm currently looking at.
Just need to check the index is in bounds first 

At this point I found a very much edge case I had to solve for. 
I originally had my *counted* and *perms* lines starting like 1,2|1,3| etc. So they lacked a bar character at the front.  

I realised I need my strings to start with |1,2| instead of 1,2| otherwise i'll substring match without the first delimiter, which would allow 11,2| to match when 1,2| is passed in. 

My resulting checking function, is given a single row as a string, and the index that the row is at. 
If the string is 'X' it's marking out a row with no # characters on it, so it's skipped. 
Otherwise, we take the distance to find the corresponding row to check, then assuming it's within the grid we check if that row has the same permutation on it. If so, that's a square! 

```bash 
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
```

and to call it for a full grid of permutations 

```bash
parsePerms(){
    declare -i index=0
    for element in ${perms[@]}; do
        parseSingleRow $element $index
        index+=1
    done
}
```

I wrap the whole thing up so I can parse in a raw input and get a counted file, a permutation file, and a result. This helps me debug 

```bash
wrapper(){
    ## pass in original filename
    convertToIndexes "$1"
    convertIndexesToPerms "counted.txt"
    loadPerms "perms.txt"
    parsePerms 
    echo "total count = ${totalSquares}"
}
```
It's correct the first time! 


## part 2 

We now need to be able to find squares at different rotations. 
Which means each my permutations work is all out the window. It was solely for pairs on the same line. 

The one thing I do note though, is a rotated square still has sides of the same length, they just can be the x and y direction.  


From this point I think of my squares as rotations. They start at a point, and the next point is a movement in the x and y. A movement of the same magnitude (but different directions) is required to get to the next point, then the next, and if these points all exist we have a rotated square. 
With my coordinates already stored in the *counted* files, I can use maths to help me. 

In the first rotated example they provide, they have the equivalent of   
1|  
4|   
x  
0|  
2|   

(in my **counted** form)

which is the coordinates (0,1) (1,4) (4,3) (3,0) (moving in clockwise path tracing them)

I can think of a transformation that gets me to these. 

(0,1) -> (1,4) is [1,3], then [3,-1] gets us to (4,3), then [-1,-3] gets us to (3,0), then [-3,1] gets us back to (0,1)

 
Each point is the start of a cycle. Finding point 2 gives us our magnitude, then we just need to flip around the directions to try complete the cycle. 

In each row I'll have a start point, and go through every other row looking for values greater in the x value than the start point. 
I take their difference in y and difference in x, and put them into a function which will check if the cycle completes. 
If it does, add one to the tally, if not keep moving.  
And then add that to my existing count 

So for each point I will move through the rows greater than it, and the indexes greater than it. 
Each point here will result in a firsOffset and secondOffset. This is the distance in rows and indexes from the first point.  
the third point in a rotation would be the second point + [secondOffset, -firstOffset]
the fourth point in a rotation would be third point + [-firstOffset, +secondOffset]
I Once you reach the third point, you know your first point exists, so the square has to exist. 

After this it was fairly simple, with a bit of me stuffing things up with indexes and accidentally putting an increment in the wrong loop. Once I fixed that I got the answer!

