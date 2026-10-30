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


DebugValue :: union {
    string,
    i32,
    f32,
    bool,
}

DebugStatement :: struct {
    label : string,
    value: DebugValue,
}


draw_debug :: proc(vals: ..DebugStatement) {
    rl.DrawFPS(10, 10)
// Panel test
    rl.DrawRectangle(10, 40, 250, i32(50 * len(vals)), rl.GRAY)

    for i in 0..<len(vals) {
        text: string
        buf: [8]byte

        switch v in vals[i].value {
        case bool:
            text = strconv.write_bool(buf[:], v)
        case i32:
            text = strconv.write_int(buf[:], i64(v), 10)
        case f32:
            text = strconv.write_float(buf[:], f64(v), 'f', 2, 32)
        case string:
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

        cstr, cl_err := strings.clone_to_cstring(res)
        defer delete_cstring(cstr)
        if cl_err == nil {
            rl.DrawText(cstr, 15, i32(40 + 50 * i), 16, rl.BLACK)
        }
    }
}
