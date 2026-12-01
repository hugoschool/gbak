const screen = @import("screen.zig");

export fn main() callconv(.c) void {
    screen.init();
    while (true) {}
}
