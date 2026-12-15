const screen = @import("screen.zig");

/// In case of an error happening, panic red screen of death!
pub fn panic() void {
    // Initialize the screen if not already on
    screen.init();
    screen.clear(screen.Color.Red);

    while (true) {}
}
