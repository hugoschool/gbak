const clap = @import("clap");
const std = @import("std");
const zigimg = @import("zigimg");

const args = @import("args.zig");

fn convertMain(io: std.Io, gpa: std.mem.Allocator, iter: *std.process.Args.Iterator) !void {
    var diag = clap.Diagnostic{};
    var res = clap.parseEx(clap.Help, &args.Font.Convert.params, clap.parsers.default, iter, .{
        .diagnostic = &diag,
        .allocator = gpa,
        .terminating_positional = 0,
    }) catch |err| {
        try diag.reportToFile(io, .stderr(), err);
        return err;
    };
    defer res.deinit();

    if (res.args.help != 0) {
        try std.Io.File.stdout().writeStreamingAll(io, "gbasdk font convert\n");
        return clap.helpToFile(io, .stdout(), clap.Help, &args.Font.Convert.params, .{});
    }

    // Nice wall of checks there
    if ((res.args.input == null) or (res.args.output == null)) {
        try std.Io.File.stdout().writeStreamingAll(io, "Missing input (--input) or output (--output) argument\n");
        std.process.exit(1);
    }

    if ((res.args.width == null) or (res.args.height == null)) {
        try std.Io.File.stdout().writeStreamingAll(io, "Missing char width (--width) or char height (--height) argument\n");
        std.process.exit(1);
    }

    if ((res.args.@"ascii-start" == null) or (res.args.@"ascii-end" == null)) {
        try std.Io.File.stdout().writeStreamingAll(io, "Missing ASCII start (--ascii-start) or ASCII end (--ascii-end) argument\n");
        std.process.exit(1);
    }

    const input_file_path = res.args.input.?;
    // const output_file_path = res.args.output.?;
    const char_width = res.args.width.?;
    const char_height = res.args.height.?;
    // const ascii_start = res.args.@"ascii-start".?;
    // const ascii_end = res.args.@"ascii-end".?;
    const margin = res.args.margin orelse 0;

    var read_buffer: [zigimg.io.DEFAULT_BUFFER_SIZE]u8 = undefined;
    var image = try zigimg.Image.fromFilePath(gpa, io, input_file_path, read_buffer[0..]);
    defer image.deinit(gpa);

    const initial_x = margin;

    var y = margin;
    var x = initial_x;

    while (y < image.height) {
        while (x < image.width) {
            for (0..char_height) |char_y| {
                for (0..char_width) |char_x| {
                    const position = ((y + char_y) * image.width) + x + char_x;
                    const pixel = image.pixels.rgba32[position];

                    if ((pixel.r == 0) and (pixel.g == 0) and (pixel.b == 0)) {
                        std.debug.print("#", .{});
                    } else {
                        std.debug.print(" ", .{});
                        // Bit is already 0, no need to set it.
                    }
                }
                std.debug.print("\n", .{});
            }

            // Go to the next column
            x += char_width + margin;
            std.debug.print("\n", .{});
        }
        // Reset the X position
        x = initial_x;
        // Go to the next row
        y += char_height + margin;
    }
}

pub fn main(io: std.Io, gpa: std.mem.Allocator, iter: *std.process.Args.Iterator, main_args: args.Main.Args) !void {
    _ = main_args;

    var diag = clap.Diagnostic{};
    var res = clap.parseEx(clap.Help, &args.Font.params, args.Font.parsers, iter, .{
        .diagnostic = &diag,
        .allocator = gpa,
        .terminating_positional = 0,
    }) catch |err| {
        try diag.reportToFile(io, .stderr(), err);
        return err;
    };
    defer res.deinit();

    if (res.args.help != 0) {
        try std.Io.File.stdout().writeStreamingAll(io, "gbasdk font\n");
        return clap.helpToFile(io, .stdout(), clap.Help, &args.Font.params, .{});
    }

    const command = res.positionals[0];

    if (command == null) {
        try std.Io.File.stderr().writeStreamingAll(io, "No command found, use --help to get all commands.\n");
        std.process.exit(1);
    }

    switch (command.?) {
        .convert => try convertMain(io, gpa, iter),
    }
}
