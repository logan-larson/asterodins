package main

import "core:strconv"
import "core:strings"
import "core:fmt"

import rl "vendor:raylib"


// TODO: set up debug UI
// I'm thinking we have a proc that can draw a debug panel and that has a list of label and values
// with the values being all sorts of things...strings, ints, floats, bools
// Idk how that would work, maybe an enum for the type and fan out to an overloaded proc to draw them
// Having min max attached to values would be cool too to see a progress bar style UI for ranges
// draw_panel :: proc(x, y: i32, 

DebugType :: enum { BOOL, INT, FLOAT, STRING }

// TODO: utilize the union type for this
DebugValue :: struct {
    str_value : string,
    int_value : i32,
    float_value : f32,
    bool_value : bool,

    type : DebugType,

    label : string
}


draw_debug :: proc(vals: ..DebugValue) {
    rl.DrawFPS(10, 10)
// Panel test
    rl.DrawRectangle(10, 40, 250, i32(50 * len(vals)), rl.GRAY)

    for i in 0..<len(vals) {
        text: string
        buf: [8]byte

        switch vals[i].type {
        case .BOOL:
            text = strconv.write_bool(buf[:], vals[i].bool_value)
        case .INT:
            text = strconv.write_int(buf[:], i64(vals[i].int_value), 10)
        case .FLOAT:
            text = strconv.write_float(buf[:], f64(vals[i].float_value), 'f', 2, 32)
        case .STRING:
            //text = vals[i].str_value // TODO: I think we need a pointer to a string here because it might be more than 4 bytes
            fmt.println("Strings not handled in draw debug yet")
            return
        }

        res, err := strings.concatenate({vals[i].label, ": ", text})
        if err != nil {
            fmt.println("Could not concatenate strings") // TODO: add more descriptive error?
            return
        }
        defer delete(res)

        cstr, _ := strings.clone_to_cstring(res)
        rl.DrawText(cstr, 15, i32(40 + 50 * i), 16, rl.BLACK)
    }
}
