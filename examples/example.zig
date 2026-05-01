const std = @import("std");
const gm = @import("ziogmath");

pub fn main() !void {
    const V2 = gm.Vec2(f32);
    const V3 = gm.Vec3(f32);
    const M4 = gm.Mat4(f32);
    const Q = gm.Quat(f32);

    // --- Vector operations (as shown in README) ---
    const a = V2{ .x = 3, .y = 4 };
    const b = V2{ .x = 1, .y = 2 };
    const sum = a.add(b);
    const len = a.length();
    const dist = a.dist(b);
    const dot = a.dot(b);
    const norm = a.normalize();

    std.debug.print("Vec2 add(3,4)+(1,2) = ({d:.0}, {d:.0})\n", .{ sum.x, sum.y });
    std.debug.print("Vec2 length(3,4) = {d:.1}\n", .{len});
    std.debug.print("Vec2 dist = {d:.2}\n", .{dist});
    std.debug.print("Vec2 dot = {d:.0}\n", .{dot});
    std.debug.print("Vec2 normalize = ({d:.2}, {d:.2})\n", .{ norm.x, norm.y });

    // --- Cross product ---
    const cross = V3.cross(.{ .x = 1, .y = 0, .z = 0 }, .{ .x = 0, .y = 1, .z = 0 });
    std.debug.print("Cross (1,0,0)×(0,1,0) = ({d}, {d}, {d})\n", .{ cross.x, cross.y, cross.z });

    // --- Matrix operations (as shown in README) ---
    const model = M4.translation(10, 20, 0).mul(M4.rotationZ(std.math.pi / @as(f32, 4)));
    const view = M4.lookAt(.{ .x = 0, .y = 0, .z = 5 }, .{ .x = 0, .y = 0, .z = 0 }, .{ .x = 0, .y = 1, .z = 0 });
    const proj = M4.perspective(std.math.pi / @as(f32, 4), 16.0 / 9.0, 0.1, 1000);
    std.debug.print("Model[0][0] = {d:.3}\n", .{model.get(0, 0)});
    std.debug.print("View[2][2] = {d:.3}\n", .{view.get(2, 2)});
    std.debug.print("Proj[0][0] = {d:.3}\n", .{proj.get(0, 0)});

    // --- Quaternion operations (as shown in README) ---
    const q = Q.fromAxisAngle(.{ .x = 0, .y = 1, .z = 0 }, std.math.pi / @as(f32, 2));
    std.debug.print("Quat fromAxisAngle(Y, 90°) w={d:.3}\n", .{q.w});

    const combined = q.mul(Q.fromEuler(0.1, 0.2, 0));
    const mat = combined.toMat4();
    std.debug.print("Combined quat toMat4()[0][0] = {d:.3}\n", .{mat.get(0, 0)});
}
