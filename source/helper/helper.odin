package helper

import la "core:math/linalg"

// 
clamp_vec2 :: proc(vec: [2]f32, min: f32 = 0, max: f32 = 1) -> [2]f32 {
    // vec_mag := math.sqrt(vec.x * vec.x + vec.y * vec.y)
    vec_mag := la.length(vec)

    above_min := vec_mag > min
    below_max := vec_mag < max

    if above_min && below_max {
        return vec
    }

    if above_min && !below_max {
        // vec_norm := la.vector_

    }
}
