package main

import rl "vendor:raylib"

BAR :: 50
MAX :: 999

size := 100
grid: [MAX][MAX]bool
buf: [MAX][MAX]bool

speed: i32 = 10
density: i32 = 25
running := true
timer: f32 = 0

cell: i32 = 6
off_x: i32 = 10
off_y: i32 = BAR + 5

editing := false
input_val := 100

neighbors :: proc(x, y: int) -> int {
    n := 0
    for i in -1..=1 {
        for j in -1..=1 {
            if i == 0 && j == 0 {
                continue
            }
            a := x + i
            b := y + j
            if a >= 0 && b >= 0 && a < size && b < size {
                if grid[a][b] == true {
                    n += 1
                }
            }
        }
    }
    return n
}

step :: proc() {
    for x in 0..<size {
        for y in 0..<size {
            n := neighbors(x, y)
            if grid[x][y] == true {
                if n == 2 || n == 3 {
                    buf[x][y] = true
                } else {
                    buf[x][y] = false
                }
            } else {
                if n == 3 {
                    buf[x][y] = true
                } else {
                    buf[x][y] = false
                }
            }
        }
    }
    for x in 0..<size {
        for y in 0..<size {
            grid[x][y] = buf[x][y]
        }
    }
}

randomize :: proc() {
    for x in 0..<size {
        for y in 0..<size {
            r := rl.GetRandomValue(0, 99)
            if r < density {
                grid[x][y] = true
            } else {
                grid[x][y] = false
            }
        }
    }
}

button :: proc(x, y, w, h: i32, txt: cstring) -> bool {
    r := rl.Rectangle{f32(x), f32(y), f32(w), f32(h)}
    mp := rl.GetMousePosition()
    hover := rl.CheckCollisionPointRec(mp, r)
    if hover {
        rl.DrawRectangleRec(r, rl.LIGHTGRAY)
    } else {
        rl.DrawRectangleRec(r, rl.GRAY)
    }
    rl.DrawText(txt, x + 7, y + 6, 18, rl.BLACK)
    if hover && rl.IsMouseButtonPressed(.LEFT) {
        return true
    }
    return false
}

center :: proc() {
    sw := rl.GetScreenWidth()
    sh := rl.GetScreenHeight()
    board_px := cell * i32(size)
    off_x = (sw - board_px) / 2
    off_y = BAR + (sh - BAR - board_px) / 2
}

main :: proc() {
    rl.SetConfigFlags({.WINDOW_RESIZABLE})
    rl.InitWindow(850, 700, "Game of Life")
    defer rl.CloseWindow()
    rl.SetTargetFPS(60)

    randomize()
    center()

    for !rl.WindowShouldClose() {
        sw := rl.GetScreenWidth()
        m := rl.GetMousePosition()

        if rl.IsWindowResized() {
            center()
        }

        if editing == false {
            if rl.IsKeyPressed(.SPACE) {
                running = !running
            }
        }

        if running {
            timer = timer + rl.GetFrameTime()
            if timer >= 1.0 / f32(speed) {
                timer = 0
                step()
            }
        }

        if editing == false && m.y >= BAR {
            wheel := rl.GetMouseWheelMove()
            if wheel != 0 {
                wx := (m.x - f32(off_x)) / f32(cell)
                wy := (m.y - f32(off_y)) / f32(cell)
                if wheel > 0 {
                    cell += 1
                } else {
                    cell -= 1
                }
                cell = clamp(cell, 1, 50)
                off_x = i32(m.x - wx * f32(cell))
                off_y = i32(m.y - wy * f32(cell))
            }

            if rl.IsMouseButtonDown(.LEFT) {
                d := rl.GetMouseDelta()
                off_x += i32(d.x)
                off_y += i32(d.y)
            }

            rel_x := i32(m.x) - off_x
            rel_y := i32(m.y) - off_y
            if rel_x >= 0 && rel_y >= 0 {
                gx := int(rel_x / cell)
                gy := int(rel_y / cell)
                if gx < size && gy < size {
                    if rl.IsMouseButtonDown(.RIGHT) {
                        grid[gx][gy] = true
                    }
                    if rl.IsMouseButtonDown(.MIDDLE) {
                        grid[gx][gy] = false
                    }
                }
            }
        }

        board_px := cell * i32(size)

        rl.BeginDrawing()
        rl.ClearBackground(rl.BLACK)

        rl.DrawRectangleLines(off_x - 1, off_y - 1, board_px + 2, board_px + 2, rl.DARKGRAY)

        gap: i32 = 0
        if cell > 3 {
            gap = 1
        }
        for x in 0..<size {
            for y in 0..<size {
                if grid[x][y] == true {
                    px := off_x + i32(x) * cell
                    py := off_y + i32(y) * cell
                    rl.DrawRectangle(px, py, cell - gap, cell - gap, rl.GREEN)
                }
            }
        }

        rl.DrawRectangle(0, 0, sw, BAR, rl.DARKGRAY)

        txt1: cstring = "Start"
        if running {
            txt1 = "Pause"
        }
        if button(10, 10, 75, 30, txt1) {
            running = !running
        }
        if button(92, 10, 65, 30, "Clear") {
            grid = {}
            running = false
        }
        if button(164, 10, 80, 30, "Random") {
            randomize()
        }

        rl.DrawText("Spd:", 260, 16, 18, rl.WHITE)
        if button(305, 10, 26, 30, "-") {
            speed = max(1, speed - 1)
        }
        rl.DrawText(rl.TextFormat("%d", speed), 338, 16, 18, rl.YELLOW)
        if button(368, 10, 26, 30, "+") {
            speed = min(60, speed + 1)
        }

        rl.DrawText("Fill:", 410, 16, 18, rl.WHITE)
        if button(450, 10, 26, 30, "-") {
            density = max(5, density - 5)
        }
        rl.DrawText(rl.TextFormat("%d%%", density), 482, 16, 18, rl.YELLOW)
        if button(528, 10, 26, 30, "+") {
            density = min(95, density + 5)
        }

        rl.DrawText("Grid:", 572, 16, 18, rl.WHITE)
        box := rl.Rectangle{620, 10, 52, 30}
        if rl.IsMouseButtonPressed(.LEFT) {
            was_editing := editing
            editing = rl.CheckCollisionPointRec(m, box)
            if editing && !was_editing {
                input_val = 0
            }
            if !editing && was_editing && input_val == 0 {
                input_val = size
            }
        }

        if editing {
            rl.DrawRectangleRec(box, rl.RAYWHITE)
            rl.DrawRectangleLinesEx(box, 2, rl.YELLOW)
        } else {
            rl.DrawRectangleRec(box, rl.LIGHTGRAY)
            rl.DrawRectangleLinesEx(box, 2, rl.BLACK)
        }
        if input_val > 0 {
            rl.DrawText(rl.TextFormat("%d", input_val), 626, 16, 18, rl.BLACK)
        }

        shown := size
        if editing && input_val > 0 {
            shown = input_val
        }
        rl.DrawText(rl.TextFormat("x %d", shown), 678, 16, 18, rl.WHITE)
        rl.DrawText("max. 999", 620, 40, 10, rl.LIGHTGRAY)
        if editing {
            k := rl.GetCharPressed()
            for k > 0 {
                if k >= '0' && k <= '9' {
                    next := input_val * 10 + int(k - '0')
                    if next <= MAX {
                        input_val = next
                    }
                }
                k = rl.GetCharPressed()
            }
            if rl.IsKeyPressed(.BACKSPACE) {
                input_val = input_val / 10
            }
            if rl.IsKeyPressed(.ENTER) || rl.IsKeyPressed(.KP_ENTER) {
                editing = false
                if input_val >= 5 {
                    size = clamp(input_val, 5, MAX)
                    grid = {}
                    randomize()
                    center()
                }
                input_val = size
            }
        }

        if button(735, 10, 45, 30, "OK") {
            editing = false
            if input_val >= 5 {
                size = clamp(input_val, 5, MAX)
                grid = {}
                randomize()
                center()
            }
            input_val = size
        }

        rl.EndDrawing()
    }
}
