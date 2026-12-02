package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:sort"
import "core:time"

Entry :: struct {
	ID: u32,
	Count: u32
}

main :: proc() {

	data, err := os.read_entire_file("input", context.allocator)
	if err != nil {
		fmt.println(err)
		return
	}

	startTime := time.tick_now()

	product1: u32
	product2: u32
	entry_map: [1024]Entry

	for n := 0; n < len(data); n+=4 {
		id, _ := strconv.parse_int(string(data[n:n+3]))
		entry_map[id] = Entry{ID = u32(id), Count = entry_map[id].Count+1}
	}

	sort.merge_sort_proc(entry_map[:], proc(a, b: Entry) -> int {
		return int(b.Count) - int(a.Count)
	})

	product1 = entry_map[0].ID * entry_map[1].ID * entry_map[2].ID
	t1 := time.tick_since(startTime)

	index := binary_search(entry_map[:], u32(0), proc(range: Entry, target: u32) -> bool {
			return range.Count <= target
	}) - 1

	product2 = entry_map[index - 0].ID * entry_map[index - 1].ID * entry_map[index - 2].ID
	t2 := time.tick_since(startTime)

	fmt.printfln("Answer1: %d - %vµs", product1, time.duration_microseconds(t1))
	fmt.printfln("Answer2: %d - %vµs", product2, time.duration_microseconds(t2))
}

binary_search :: proc(array: []$T, x: $X, f: proc(_: T, _: X) -> bool) -> int {
	i, j := 0, len(array)
	for i < j {
		h := int(uint(i + j) >> 1)
		if !f(array[h], x) {
			i = h + 1
		} else {
			j = h
		}
	}
	return i
}
