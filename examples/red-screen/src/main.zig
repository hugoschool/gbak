const screen = @import("screen.zig");

export fn main() callconv(.c) void {
    screen.init();

    screen.clear(screen.Color.Blue);
    screen.pixel(42, 42, screen.Color.Red);
    screen.rect(50, 60, 60, 70, screen.Color.Green);

    const pixel_color = screen.get_pixel(42, 42);
    screen.pixel(55, 65, pixel_color);

    screen.ascii('c');

    while (true) {}
}
