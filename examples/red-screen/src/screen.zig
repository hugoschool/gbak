const DISPCNT_ADDR: *volatile u16 = @ptrFromInt(0x04000000);
const VRAM_ADDR: [*]volatile u16 = @ptrFromInt(0x06000000);

const Color = u16;

const width = 240;
const height = 160;

pub fn init() void {
    // select mode 3: full screen Video RAM
    // select background 2: required by the mode 3
    DISPCNT_ADDR.* = 0x0403;

    // red : 0x001f (5 bits)
    for (0..240 * 160) |i| {
        VRAM_ADDR[i] = 0x001f;
    }
}
