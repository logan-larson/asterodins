package main_desktop

import "core:os"
import "core:path/filepath"
import game ".."

main :: proc() {
    exe_path := os.args[0]
	exe_dir := filepath.dir(string(exe_path))
	os.set_working_directory(exe_dir)

    game.init()

    for game.should_run() {
        game.simulate()
    }

    game.fini()
}
