package main

import "core:fmt"
import "core:os"
import "base:intrinsics"
import "core:time"

main :: proc() {

	data, err := os.read_entire_file("input", context.allocator)
	if err != nil {
		fmt.println(err)
		return
	}

	startTime := time.tick_now()

	distance1: u64
	distance2: u64

	WAYPOINTS :: u64('r') << 56 | u64('o')<<48 | u64('y')<<40 | u64('g')<<32 | u64('b')<<24 | u64('v')<<16

	wraps: u64
	currentIndex: u64
	input := data[:len(data)-1]
	for c in input {
		x := WAYPOINTS ~ (u64(c) * 0x0101010101010101)
		m := (x - 0x0101010101010101) & 0x8080808080808080
		index := u64(intrinsics.count_leading_zeros(m) >> 3)

		wraps += u64(index <= currentIndex)
    	currentIndex = index
	}

	distance1 = wraps * 6 + currentIndex
	distance2 = u64(len(input) * 6 - 5) // Assuming 'o' appears

	fmt.printfln("Time taken: %vµs", time.duration_microseconds(time.tick_since(startTime)))

	fmt.println("Answer1:", distance1)
	fmt.println("Answer2:", distance2)
}
