# Register setup stuff
li s0, -4              # LED address
li s1, 0x00FF0000      # Red
li s5, 0x00FFFF00      # Yellow
li s2, 0x0000FF00      # Green
li s6, 0x0000FFFF      # Cyan
li s3, 0x000000FF      # Blue
li s7, 0x00FF00FF      # Magenta
li s4, 500             # Delay (ms)

loop:
    # RED LED
    sw s1, 0(s0)            # set color
    lw t0, -8(zero)         # time start

red_hold:
    lw t1, -8(zero)         # time current
    sub t2, t1, t0          # subtract
    bltu t2, s4, red_hold   # wait until 500 ms passed

    # YELLOW LED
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

    # CYAN LED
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

    # MAGENTA LED
    sw s7, 0(s0)
    lw t0, -8(zero)

magenta_hold:
    lw t1, -8(zero)
    sub t2, t1, t0
    bltu t2, s4, magenta_hold

    # Repeat.. returns to loop
    j loop
