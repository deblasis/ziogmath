const std = @import("std");
const gm = @import("ziogmath");

pub fn main() !void {
    const v = gm.Vec3(f32){ .x = 1, .y = 2, .z = 3 };
    const n = v.normalize();
    std.debug.print("Normalized: ({d:.2}, {d:.2}, {d:.2})\n", .{ n.x, n.y, n.z });

    const cross = gm.Vec3(f32).cross(.{ .x = 1, .y = 0, .z = 0 }, .{ .x = 0, .y = 1, .z = 0 });
    std.debug.print("Cross (1,0,0)×(0,1,0) = ({d}, {d}, {d})\n", .{ cross.x, cross.y, cross.z });

    const q = gm.Quat(f32).fromAxisAngle(.{ .x = 0, .y = 1, .z = 0 }, std.math.pi / @as(f32, 4));
    std.debug.print("Quaternion from Y-axis 45°: w={d:.3}\n", .{q.w});

    const m = gm.Mat4(f32).perspective(std.math.pi / @as(f32, 4), 16.0 / 9.0, 0.1, 100.0);
    std.debug.print("Perspective matrix [0][0] = {d:.3}\n", .{m.get(0, 0)});
}
