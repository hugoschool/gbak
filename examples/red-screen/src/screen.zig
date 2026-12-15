const std = @import("std");
const font_import = @import("font.zig");
const utils = @import("utils.zig");

const font = font_import.font;

// We can go much higher, but I think it's probably enough :)
const BUFFER_SIZE: u16 = 256;

const DISPCNT_ADDR: *volatile u16 = @ptrFromInt(0x04000000);
const VRAM_ADDR: [*]volatile u16 = @ptrFromInt(0x06000000);

pub const width: u16 = 240;
pub const height: u16 = 160;

pub const Color = enum(u16) {
    White = 0x7fff,
    Light = 0xad55,
    Dark = 0x528a,
    Black = 0x0000,
    Blue = 0x7c00,
    Green = 0x03e0,
    Red = 0x001f,
    // Special colors
    // None = -1,
    // Invert = -2,
};

pub const Font = struct {
    pub const InfoTag = enum {
        monospace,
        proportional,
    };
    pub const Monospace = struct {
        width: u8,
        height: u8,
        count: u16,
    };

    pub const Proportional = struct {
        pub const Glyph = struct {
            width: usize,
            height: usize,
        };

        glyphs: [128]Glyph,
        count: u16,
    };

    bitmap: []const u8,
    ascii_start: u8,
    ascii_end: u8,
    info: union(InfoTag) {
        monospace: Monospace,
        proportional: Proportional,
    },
};

// TODO: make it work correctly
//
// pub fn get_color(r: u16, g: u16, b: u16) Color {
//     return @fromBackingInt(@intCast(b << 10 | g << 5 | r));
// }

pub fn init() void {
    // select mode 3: full screen Video RAM
    // select background 2: required by the mode 3
    DISPCNT_ADDR.* = 0x0403;
}

pub fn clear(color: Color) void {
    for (0..width * height) |i| {
        VRAM_ADDR[i] = @backingInt(color);
    }
}

pub fn pixel(x: i16, y: i16, color: Color) void {
    var size: usize = @intCast(y * width);
    size += @intCast(x);

    VRAM_ADDR[size] = @backingInt(color);
}

pub fn rect(x1: i16, y1: i16, x2: i16, y2: i16, color: Color) void {
    // TODO: is this optimized? couldn't I do it in another more "optimized" way
    const y1_usize: usize = @intCast(y1);
    const y2_usize: usize = @intCast(y2);
    const x1_usize: usize = @intCast(x1);
    const x2_usize: usize = @intCast(x2);

    for (y1_usize..y2_usize) |y| {
        for (x1_usize..x2_usize) |x| {
            VRAM_ADDR[(width * y) + x] = @backingInt(color);
        }
    }
}

pub fn get_pixel(x: i16, y: i16) Color {
    var size: usize = @intCast(y);
    size *= width;
    size += @intCast(x);

    return @fromBackingInt(@intCast(VRAM_ADDR[size]));
}

/// Displays a singular char, given as parameter
///
/// Fails silently if the char cannot be displayed
pub fn ascii(char: u8, x: i16, y: i16, color: Color) void {
    if ((char < font.ascii_start) or (char > font.ascii_end)) {
        return;
    }

    const font_height = switch (font.info) {
        .monospace => |value| value.height,
        .proportional => |value| value.height,
    };

    const font_offset = @as(u16, font_height) * (@as(u16, char) - @as(u16, font.ascii_start));

    for (0..font_height) |font_y| {
        var line = @bitReverse(font.bitmap.*[font_y + font_offset]);
        var font_x: u8 = 0;

        while (font_x < 8) {
            if (line & 0x01 == 0x01) {
                pixel(x + font_x, y + @as(i16, @intCast(font_y)), color);
            }

            font_x += 1;
            line = line >> 1;
        }
    }
}

pub fn text(string: []const u8, x: i16, y: i16, color: Color) void {
    const font_width = switch (font.info) {
        .monospace => |value| value.width,
        .proportional => |value| value.width,
    };

    for (0..string.len) |i| {
        ascii(string[i], x + (@as(i16, @intCast(i)) * font_width), y, color);
    }
}

pub fn print(
    comptime format: []const u8,
    args: anytype,
    x: i16,
    y: i16,
    color: Color,
) void {
    var buf: [BUFFER_SIZE]u8 = undefined;

    _ = std.mem.print(&buf, format, args) catch utils.panic();
    text(&buf, x, y, color);
}
