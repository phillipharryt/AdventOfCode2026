## Day 2 

https://adventofcode.com/2026/day/2

This one is harder to summarise.   
We're given a string of 'instructions' taking the form of letters in [r,o,y,g,b,,v]  

We have to imagine a robot traversing and endless path of roygbvroygbvroygbv, and it stops at the next letter in our instruction.  
The first letter might be 'y', in which case it moves 2 steps and stops, then the next could by 'v', so it's 3 steps.  
It keeps doing this until the instructions run out.  

We want to know the number of steps taken to consume a given input.  


My first slight confusion was that the example input of 
roygbv would take it a distance of 11. 
I realise we start at r, but can't count the r that we are on,  
so it's 6 steps to get to the next r, then 1, 1,1,1,1, so 11. 

I need to do a continuous move through the waypoints, 
if the waypoint doesn't match the front of my instructions array, add to moves, and index + 1, 
if it does equal the front of the array, pop that off the array, keep progressing 
and when I say keep progressing, I mean infinite loop over the array of roygbiv 

I think I want a function that just takes an input string, so I can test the examples as well. 

I'm thinking of how to make this infinite path of roygbvroygbv. I have a funny thought that technically the longest required list would be 6 times longer than the input string, but that would be a very unsatisfying solution.  

I figure I can have an index tracking the current position in an array (or string) or these characters, and if it's gone beyond the bounds it reset. 
Simultaneously I'll keep an index on my position in my instructions. If my instruction matches the current roygbv index I increment the instruction index. 
And either way, increment the roygbv index each loop. 

And of course, on each loop I must increment the total moves we've made, as that's the output we need for the answer. 
```bash 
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
```
now I can call it with ./day2.sh waypoint $(cat aoc2.txt)
and hopefully also test it with ./day2.sh waypoint roygbv

Success! 

## Part 2 

Now we're asked what if we could reorder the input string in such a way that it produces the **most** possible moves. 

My first thought here is that it's going to result in sorted runs of letters, as each letter is the furthest away from each other RoygbvRoygbvR, if I have you 3 Rs to get through that array, you have to consume the whole thing, any other combination is shorter. 

So once you've consumed Rs, you'll end up on an R, so the furthest non-R letter would then be V, then the furthest letter after V is B, then G, then Y, then O. 

so R,V,B,G,Y,O is my sort order. 

I just need to find a way to sort that way. 
One solution would be string replacement. 
Replace it all with 
r = 1
v = 2 
b = 3
g = 4
y = 5
o = 6 

Then I can sort the entire string numerically, and run the same pattern on it 

This doesn't allow me to reuse the exact same code though. 
I really just want an input sorter 

so I could take an input, turn into numbers, sort, and turn back into letters, and use my existing function. 

Which I do with the most simple string replacement possible, 

```bash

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
```
This turns them from letters into their number, with the order I want being implicit in their numerical order. They're then sorted and flipped back into being letters. 
I pass this into my original function, and it works! 2 stars. 

## Complete Solution 

```bash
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

```