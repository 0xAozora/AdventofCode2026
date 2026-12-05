package main

import "core:strconv"
import "core:bytes"
import "core:simd"
import "core:fmt"
import "core:os"
import "core:time"

Instruction :: enum {
	New,
	Multiply,
	Divide,
	Replace,
	Octal,
	Backspace,
}

Button :: struct {
	Instruction: Instruction,
	Number1: u8,
	Number2: u8,
}

main :: proc() {

	data, err := os.read_entire_file("input", context.allocator)
	if err != nil {
		fmt.println(err)
		return
	}

	startTime := time.tick_now()

	buttons := [dynamic]Button{}
	for {
		instruction := data

		if instruction[1] == '*' {
			number := instruction[2] - '0'
			append(&buttons, Button{.Multiply, number, 0})
		} else if instruction[1] == '/' {
			number := instruction[2] - '0'
			append(&buttons, Button{.Divide, number, 0})
		} else if  instruction[2] == ']' {
			number := instruction[1] - '0'
			append(&buttons, Button{.New, number, 0})
		} else if instruction[1] == 'o' {
			append(&buttons, Button{.Octal, 0, 0})
		} else if instruction[1] == 'b' {
			append(&buttons, Button{.Backspace, 0, 0})
		} else {
			number1 := instruction[1] - '0'
			number2 := instruction[4] - '0'
			append(&buttons, Button{.Replace, number1, number2})
		}

		n := bytes.index_byte(data, ' ')
		if n == -1 {
			break
		}
		data = data[n+1:]
	}

	t1 := time.tick_since(startTime)

	states := make([]int, 1000)
	states[0] = 3
	exploreStates(0, states, buttons, 1)

	sum1: u32
	for state, n in states {
		if state != 0 {
			sum1 += u32(n)
		}
	}

	t2 := time.tick_since(startTime)

	states = make([]int, 10000)
	states[0] = min(int)
	exploreStates(0, states, buttons, MAX_RECURSION + 1)

	sum2: u32
	for state, n in states {
		if state != 0 {
			sum2 += u32(n)
		}
	}

	t3 := time.tick_since(startTime)

	fmt.printfln("Parsing time: %vµs", time.duration_microseconds(t1))
	fmt.printfln("Answer1: %d - %vµs", sum1, time.duration_microseconds(t2-t1))
	fmt.printfln("Answer2: %d - %vµs", sum2, time.duration_microseconds(t3-t2))
}

MAX_RECURSION :: 3
MAX_NUMBER :: 9999

exploreStates :: proc(state: u32, states: []int, buttons: [dynamic]Button, rec: int) {

	for button in buttons {

		res: u32
		switch button.Instruction {
		case .New:
			res = state * 10 + u32(button.Number1)
		case .Multiply:
			res = state * u32(button.Number1)
		case .Divide:
			res = state / u32(button.Number1)
		case .Replace:
			res = replace_digits(state, u32(button.Number1), u32(button.Number2))
			//res = simd_replace(state.Number, button.Number1, button.Number2)
		case .Octal:
			res = to_octal(state)
		case .Backspace:
			res = state / 10
		}

		if res > MAX_NUMBER {
			continue
		}

		n := states[res]
		if n == 0 || rec < int(n) && int(n) < MAX_RECURSION {
			states[res] = rec
			if rec != MAX_RECURSION {
				exploreStates(res, states, buttons, rec + 1)
			}
		}
	}
}

replace_digits :: proc(n, from, to: u32) -> u32 {
    remaining := n
    result := i32(n)
    delta := i32(to) - i32(from)
    place: i32 = 1

    for {
        if remaining % 10 == from {
            result += delta * place
        }

        remaining /= 10
        if remaining == 0 {
            break
        }
        place *= 10
    }

    return u32(result)
}

simd_replace :: proc(n: u32, from, to: u8) -> u32 {
	SIMD:: #simd[8]u8

	reg: [8]u8
	str := strconv.write_uint(reg[:], u64(n), 10)
	simdReg := transmute(SIMD)reg

	from := SIMD(from + '0')
	to   := SIMD(to + '0')
	mask := simd.lanes_eq(simdReg, from)
	result := simd.select(mask, to, simdReg)

	reg = transmute([8]u8)result
	resu, _ := strconv.parse_uint(string(reg[:len(str)]), 10)
	return u32(resu)
}

to_octal :: proc(n: u32) -> u32 {
	return (n & 7) +
	    ((n >> 3) & 7) * 10 +
	    ((n >> 6) & 7) * 100 +
	    ((n >> 9) & 7) * 1000 +
	    (n >> 12) * 10000
}
