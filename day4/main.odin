package main

import "core:bytes"
import "core:simd"
import "core:fmt"
import "core:os"
import "core:strings"
import "core:mem"
import "core:time"

main :: proc() {

	data, err := os.read_entire_file("input", context.allocator)
	if err != nil {
		fmt.println(err)
		return
	}

	startTime := time.tick_now()

	MASK :: u64be('?' * 0x01010101_01010101)
	MASK_SIMD :: simd.u8x32('?')

	instructions1: uint
	it := string(data)
	for line in strings.split_lines_iterator(&it) {
		reg := loadData(MASK, line)

		i := uint(1)
		outer:
		for ;i < len(line); i += 1 {
			mask := ~(max(u64be) >> (i*8))
			pattern := reg & mask
			for s := i; s < len(line); s += i {
				shifted, ok := zeroEq(pattern, reg, max(u64be), s)
				if !ok {
					continue outer
				} else {
					shifted := (reg << (s*8)) & mask
					pattern |= shifted
				}
			}
			break
		}
		instructions1 += i
	}

	t1 := time.tick_since(startTime)

	// Compact Data
	length: int
	lastIndex: int
	for {
		n := bytes.index_byte(data[lastIndex:], '\n')
		if n == -1 {
			break
		}
		nextIndex := lastIndex + n
		length += copy(data[length:], data[lastIndex:nextIndex])
		lastIndex = nextIndex + 1
	}
	data = data[:length]

	// Find all Repeating Indicies.
	indicies := [dynamic]uint{}
	pattern := loadData(MASK, data)
	for loopStart: uint = 8; loopStart < len(data); loopStart += 1 {
		if loop(loopStart, 0, data, pattern, MASK) {
			append(&indicies, loopStart)
		}
	}

	// Check offset repetitions
	indiciesSwap := [dynamic]uint{}
	for startingByte: uint = 8; startingByte + size_of(MASK_SIMD) < indicies[0]; startingByte += size_of(MASK_SIMD) {
		pattern := loadData(MASK_SIMD, data[startingByte:])
		for index in indicies {
			if loop(index, startingByte, data, pattern, MASK_SIMD) {
				append(&indiciesSwap, index)
			}
		}
		indicies, indiciesSwap = indiciesSwap, indicies
		clear(&indiciesSwap)
	}

	t2 := time.tick_since(startTime)

	fmt.println(length)
	fmt.printfln("Answer1: %d - %vµs", instructions1, time.duration_microseconds(t1))
	fmt.printfln("Answer2: %d - %vµs", indicies[0], time.duration_microseconds(t2-t1))
}

loadData :: proc(mask: $T, data: $D) -> T {
	v := mask
	copy(mem.ptr_to_bytes(&v)[:size_of(T)], data)
	return v ~ mask
}

loop :: proc(start: uint, offset: uint, data: $D, pattern, mask: $T) -> bool {
	pattern := pattern
	for i := start + offset; i < len(data); i += start {
		value := loadData(mask, data[i:])
		if !matches(pattern, value) {
			return false
		}
		pattern |= value
	}
	return true
}

// Generic joker-aware compare: byte lanes match if equal or either side is 0.
matches :: proc(a, b: $T) -> bool {
	SIMD :: #simd[size_of(T)]u8

	va := transmute(SIMD)a
	vb := transmute(SIMD)b
	zero := SIMD(0)

	eq := simd.lanes_eq(va, vb) |
	      simd.lanes_eq(va, zero) |
	      simd.lanes_eq(vb, zero)

	return simd.reduce_and(eq) != 0
}

zeroEq :: proc(pattern, val, mask: u64be, n: uint) -> (u64be, bool) {

	shifted := (val << (n*8)) & mask
	/*fmt.println("--------")
	print_bits(u64be(mask))
	print_bits(u64be(val))
	print_bits(u64be(pattern))
	print_bits(u64be(shifted))*/

	return shifted, matches(pattern, shifted)
}

print_bits :: proc(be: u64be) {
	be := be
    for b in mem.ptr_to_bytes(&be) {
        fmt.printf("%08b ", b)
    }
    fmt.println()
}
