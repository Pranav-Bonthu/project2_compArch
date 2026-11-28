# Register setup stuff
li s0, -4              # LED address stored (store -4 in reg s0)
li s1, 0x00FF0000      # Red      00000000 11111111 00000000 00000000
li s5, 0x00FFFF00      # Yellow   00000000 11111111 11111111 00000000
li s2, 0x0000FF00      # Green    00000000 00000000 11111111 00000000
li s6, 0x0000FFFF      # Cyan     00000000 00000000 11111111 11111111
li s3, 0x000000FF      # Blue     00000000 00000000 00000000 11111111
li s7, 0x00FF00FF      # Magenta  00000000 11111111 00000000 11111111
li s4, 500             # Delay (ms) stored in s4

loop:
    # RED LED
    sw s1, 0(s0)            # write red to the LED address (-4)
    lw t0, -8(zero)         # time start

red_hold:
    lw t1, -8(zero)         # time current
    sub t2, t1, t0          # elapsed = current - start
    bltu t2, s4, red_hold   # keep waiting until 500 ms have passed

    # YELLOW LED (red + green)
    sw s5, 0(s0)
    lw t0, -8(zero)

yellow_hold:
    lw t1, -8(zero)
    sub t2, t1, t0
    bltu t2, s4, yellow_hold

    # GREEN LED
    sw s2, 0(s0)
    lw t0, -8(zero)

green_hold:
    lw t1, -8(zero)
    sub t2, t1, t0
    bltu t2, s4, green_hold

    # CYAN LED (green + blue)
    sw s6, 0(s0)
    lw t0, -8(zero)

cyan_hold:
    lw t1, -8(zero)
    sub t2, t1, t0
    bltu t2, s4, cyan_hold

    # BLUE LED
    sw s3, 0(s0)
    lw t0, -8(zero)

blue_hold:
    lw t1, -8(zero)
    sub t2, t1, t0
    bltu t2, s4, blue_hold

    # MAGENTA LED (blue + red)
    sw s7, 0(s0)
    lw t0, -8(zero)

magenta_hold:
    lw t1, -8(zero)
    sub t2, t1, t0
    bltu t2, s4, magenta_hold

    # Repeat.. returns to loop
    j loop
