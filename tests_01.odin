package test

import "core:fmt"
import p_float "python_float_functions"
print :: fmt.println

main :: proc() {
    print(sum_of_cubes_02([]int{1, 2, 3, 4, 5, 6, 7, 8, 9}))
    
    // OUTPUT:
    // 9
}


// simple, 'first way I thought of' solution
// Clean, but float ops are costly
// Average Time in Debug Build:      657 ns
// Average Time in Optimized Build:  391 ns
sum_of_cubes :: proc(l: []int) -> int {
    total := 0
    for val in l {
        if p_float.is_integer( cbrt( f64(val) ) ) {
            total += val
        }
    }
    return total
}

// another solution
// Better optimized time, has map overhead
// Average Time in Debug Build:      925 ns
// Average Time in Optimized Build:  187 ns
sum_of_cubes_01 :: proc(l: []int) -> int {
    _max := max_iterable(l[:])
    set_of_cubes := make(map[int]struct{})
    defer delete(set_of_cubes)

    // fill the set_of_cubes
    i := 1
    for ((i*i*i) <= _max) {
        set_of_cubes[i*i*i] = {}
        i += 1
    }

    // check it it's in `set_of_cubes` and add to `total` if it is
    total := 0
    for val in l {
        if val in set_of_cubes {
            total += val
        }
    }

    return total
}

// another solution
// `bitset` uses u8s behind the scenes (for bool), small size keeps things efficient
// doesn't have overhead of float, [dynamic] or map
// Average Time in Debug Build:      197 ns
// Average Time in Optimized Build:   85 ns
sum_of_cubes_02 :: proc(l: []int) -> int {
    _max := max_iterable(l[:])

    // Create a slice of booleans to keep track of perfect cubes up to _max
    // Note: can't use fixed-size arrays like 'local_array := [_max + 1]int{}' because value inside [] must be a compile-time constant
    // This is the next-best thing
    bitset := make([]bool, _max + 1)
    defer delete(bitset)

    // Find all perfect cubes ≤ _max and toggle them to `true` in `bitset`
    i := 1
    for (i*i*i) <= _max {
        bitset[i*i*i] = true
        i += 1
    }

    // Sum all values in the input list that are marked as `true` in `bitset`
    total := 0
    for val in l {
        if bitset[val] {
            total += val
        }
    }

    return total
}
