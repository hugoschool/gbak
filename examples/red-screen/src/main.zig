const screen = @import("screen.zig");

fn getLinkerValue(comptime name: []const u8) u32 {
    return @intFromPtr(@extern(*const u32, .{ .name = name }));
}

export fn main(sp: u32, lr: u32) callconv(.c) void {
    screen.init();

    screen.clear(screen.Color.Red);

    // TODO: text centering options, see the width
    screen.text("Welcome", screen.width / 2 - ((8 * 7) / 2), 12, screen.Color.White);

    const y: u8 = 3;
    const rom_size = getLinkerValue("__rom_end") - getLinkerValue("__rom_start");
    const text_size = getLinkerValue("__text_size");
    const rodata_size = getLinkerValue("__rodata_size");

    screen.print("ROM: {o}o", .{rom_size}, 0, 13 * y, screen.Color.White);
    screen.print("Code: {o}o", .{text_size}, 0, 13 * (y + 1), screen.Color.White);
    screen.print("Read Only Data: {o}o", .{rodata_size}, 0, 13 * (y + 2), screen.Color.White);
    screen.print("Stack: 0x{x}", .{sp}, 0, 13 * (y + 3), screen.Color.White);
    screen.print("BIOS: 0x{x}", .{lr}, 0, 13 * (y + 4), screen.Color.White);

    while (true) {}
}
