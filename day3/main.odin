package main

import "core:slice"
import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

main :: proc() {

	data, err := os.read_entire_file("input", context.allocator)
	if err != nil {
		fmt.println(err)
		return
	}
	defer delete(data, context.allocator)

	startTime := time.tick_now()

	squares: int
	squares2: u32

	x_len, _ := slice.linear_search(data, '\n')
	x_len += 1
	x, y: int = -1, 0
	a: [2]int = {-1,-1}
	for i := 0; ; i += 1 {

		x += 1

		if i >= len(data) {
			if a != {-1,-1} {
				x = a.x
				y = a.y
				a = {-1,-1}
				i = y * x_len + x
				continue
			}
			break
		}

		if data[i] == '\n' {
			y += 1
			x = a.x
			i = y * x_len + x
			continue
		}

		if data[i] != '#' {
			continue
		}

		if a == {-1,-1} {
			a = {x, y}
			continue
		}

		b := [2]int{x, y}
		ab := b - a

		c := [2]int{a.x-ab.y, a.y+ab.x}
		c_index := c.y * x_len + c.x

		d := [2]int{b.x-ab.y, b.y+ab.x}
		d_index := d.y * x_len + d.x

		if c.x < 0 || d_index >= len(data) {
			continue
		}

		if data[c_index] == '#' && data[d_index] == '#' {
			squares2 += 1
			squares += int(c.y == d.y)
		}
	}

	fmt.printfln("Time taken: %vµs", time.duration_microseconds(time.tick_since(startTime)))

	fmt.println("Answer1:", squares)
	fmt.println("Answer2:", squares2)
}
