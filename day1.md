## Day 1
We begin! 

https://adventofcode.com/2026/day/1

We're given a list of numbers, newline separated.  
We have to find the 3 most common numbers and multiply them together. 

3 most common occurring values, then multiply.  
Should be easy enough. 
After downloading the file I see it's 1 number per line. 

When I'm scripting I like to make the functions callable from the command line without needing to load the whole file into the shell. So I'll be putting these at the end of each of my files.  
```bash

cmd="${1}"
shift || true

if declare -f "$cmd" > /dev/null; then
    "$cmd" "$@"
else 
    echo "Unknown command: $cmd" >&2
    exit 1
fi 

```
It pops the first argument I pass in after calling the file, and then passes the remaining arguments to it.  
the *if declare -f* part checks if the command exists. 


I've mostly done json handling before with bash, so it's not immediately clear how I split this into a list of variables, but I do know how to iterate over them afterwards.  

I've found this command 
**IFS**
standing for Internal Field Separator 
This allows me to split on newlines 

I then want to loop over each, and store a count of its occurence 
in python I'd do this like 

```python
countMap = {}
for x in array:
    if x not in countMap:
        countMap[x] = 1
    else:
        countMap[x] = countMap[x] + 1

```
It seems in bash these are considered' associative arrays' 

at this point I realised I was thinking in such a **pythonic** way. If I want to learn abot bash I should try to think differently, find some proper string manipulation stuff. 

So I scractched this idea (I've left it at the end of my file)

I try to think of these operations as a chain of transformations instead of a loop.  
If I sorted them all I could find the longest run of characters 
So I started chaining together outputs.  

first **sort**, which will group them together in runs of the same number.  
Then it turns out the most common way of counting occurences is with **uniq**. This removes them and prints the count before the string, like this 
6 320 
indicating it occured 6 times

So I sort them in numerical reverse order, and print the top 3.  

I had a bit of a mess here, because it I didn't know that **uniq** adds leading whitespace, so I added a whitespace stripping **sed** into the pipeline.  

This is my resulting pipeline of commands to get the 3 most common numbers, and their counts 

```bash
 local top3="$(cat $filename | sort | uniq --count | sed 's/^\s*//'| sort -nr | head -3)"
```

After sorting out the whitespace issue, I need to split them into a list of values that I can multiply thogether. 

One way I found to do this is use the IFS (Internal File Separator), and ( ).   
Then I loop over each value, skipping the count at the start of the string, and multiply them together. 

```

IFS=$'\n'
local lines=($top3)
unset IFS
declare -i baseVal=1
for element in "${lines[@]}"; do
    local numpart=${element:2}
    echo "$numpart"
    baseVal=$(( baseVal * numpart ))
done
```

I thought the baseVal multiplication was a pretty neat way of doing this. 
I print the baseVal at the end, and it's the sum of the 3 most common values. 

Success! 

**Part 2 **

Now we're asked to multiply the 3 least common values. 
that's easy, i'll reverse the sort order. I can add another argument to the function, and flip the sort order, keeping the rest of the code. 

Success again! 

### Complete Solution

```bash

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

``` 