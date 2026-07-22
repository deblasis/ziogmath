//! Game math types for Zig.
//!
//! Vec2, Vec3, Vec4, Mat4, Quat with operator overloading.
//! Generic over f32/f64. Optimized for games, not general linear algebra.
//!
//! Conventions: matrices are column-major, angles are in radians, and
//! projection/view matrices are right-handed.

const std = @import("std");

// ---------------------------------------------------------------------------
// Vec2
// ---------------------------------------------------------------------------

/// A 2D vector generic over the scalar type `T` (typically f32 or f64).
pub fn Vec2(comptime T: type) type {
    return struct {
        /// The x (horizontal) component.
        x: T,
        /// The y (vertical) component.
        y: T,

        /// The zero vector (0, 0).
        pub const zero: @This() = .{ .x = 0, .y = 0 };
        /// The vector with both components set to one (1, 1).
        pub const one: @This() = .{ .x = 1, .y = 1 };
        /// The unit vector along the x axis (1, 0).
        pub const unit_x: @This() = .{ .x = 1, .y = 0 };
        /// The unit vector along the y axis (0, 1).
        pub const unit_y: @This() = .{ .x = 0, .y = 1 };

        /// Component-wise sum of two vectors.
        pub fn add(a: @This(), b: @This()) @This() {
            return .{ .x = a.x + b.x, .y = a.y + b.y };
        }
        /// Component-wise difference `a - b`.
        pub fn sub(a: @This(), b: @This()) @This() {
            return .{ .x = a.x - b.x, .y = a.y - b.y };
        }
        /// Multiply every component by the scalar `s`.
        pub fn scale(v: @This(), s: T) @This() {
            return .{ .x = v.x * s, .y = v.y * s };
        }
        /// Negate every component.
        pub fn neg(v: @This()) @This() {
            return .{ .x = -v.x, .y = -v.y };
        }
        /// Dot (scalar) product of two vectors.
        pub fn dot(a: @This(), b: @This()) T {
            return a.x * b.x + a.y * b.y;
        }
        /// Squared length, avoiding the square root (useful for comparisons).
        pub fn lenSq(v: @This()) T {
            return v.dot(v);
        }
        /// Euclidean length (magnitude) of the vector.
        pub fn length(v: @This()) T {
            return @sqrt(v.lenSq());
        }
        /// Unit vector in the same direction; returns `zero` for a zero-length input.
        pub fn normalize(v: @This()) @This() {
            const l = v.length();
            if (l == 0) return zero;
            return v.scale(1 / l);
        }
        /// Euclidean distance between two points.
        pub fn dist(a: @This(), b: @This()) T {
            return a.sub(b).length();
        }
        /// Linear interpolation from `a` to `b` by factor `t` (t=0 gives a, t=1 gives b).
        pub fn lerp(a: @This(), b: @This(), t: T) @This() {
            return a.add(b.sub(a).scale(t));
        }
        /// Reflect vector `v` about the surface with unit normal `n`.
        pub fn reflect(v: @This(), n: @This()) @This() {
            return v.sub(n.scale(2 * v.dot(n)));
        }
    };
}

// ---------------------------------------------------------------------------
// Vec3
// ---------------------------------------------------------------------------

/// A 3D vector generic over the scalar type `T` (typically f32 or f64).
pub fn Vec3(comptime T: type) type {
    return struct {
        /// The x component.
        x: T,
        /// The y component.
        y: T,
        /// The z component.
        z: T,

        /// The zero vector (0, 0, 0).
        pub const zero: @This() = .{ .x = 0, .y = 0, .z = 0 };
        /// The vector with all components set to one (1, 1, 1).
        pub const one: @This() = .{ .x = 1, .y = 1, .z = 1 };
        /// The unit vector along the x axis (1, 0, 0).
        pub const unit_x: @This() = .{ .x = 1, .y = 0, .z = 0 };
        /// The unit vector along the y axis (0, 1, 0).
        pub const unit_y: @This() = .{ .x = 0, .y = 1, .z = 0 };
        /// The unit vector along the z axis (0, 0, 1).
        pub const unit_z: @This() = .{ .x = 0, .y = 0, .z = 1 };

        /// Component-wise sum of two vectors.
        pub fn add(a: @This(), b: @This()) @This() {
            return .{ .x = a.x + b.x, .y = a.y + b.y, .z = a.z + b.z };
        }
        /// Component-wise difference `a - b`.
        pub fn sub(a: @This(), b: @This()) @This() {
            return .{ .x = a.x - b.x, .y = a.y - b.y, .z = a.z - b.z };
        }
        /// Multiply every component by the scalar `s`.
        pub fn scale(v: @This(), s: T) @This() {
            return .{ .x = v.x * s, .y = v.y * s, .z = v.z * s };
        }
        /// Negate every component.
        pub fn neg(v: @This()) @This() {
            return .{ .x = -v.x, .y = -v.y, .z = -v.z };
        }
        /// Dot (scalar) product of two vectors.
        pub fn dot(a: @This(), b: @This()) T {
            return a.x * b.x + a.y * b.y + a.z * b.z;
        }
        /// Cross product `a x b`, a vector perpendicular to both (right-handed).
        pub fn cross(a: @This(), b: @This()) @This() {
            return .{
                .x = a.y * b.z - a.z * b.y,
                .y = a.z * b.x - a.x * b.z,
                .z = a.x * b.y - a.y * b.x,
            };
        }
        /// Squared length, avoiding the square root (useful for comparisons).
        pub fn lenSq(v: @This()) T {
            return v.dot(v);
        }
        /// Euclidean length (magnitude) of the vector.
        pub fn length(v: @This()) T {
            return @sqrt(v.lenSq());
        }
        /// Unit vector in the same direction; returns `zero` for a zero-length input.
        pub fn normalize(v: @This()) @This() {
            const l = v.length();
            if (l == 0) return zero;
            return v.scale(1 / l);
        }
        /// Euclidean distance between two points.
        pub fn dist(a: @This(), b: @This()) T {
            return a.sub(b).length();
        }
        /// Linear interpolation from `a` to `b` by factor `t` (t=0 gives a, t=1 gives b).
        pub fn lerp(a: @This(), b: @This(), t: T) @This() {
            return a.add(b.sub(a).scale(t));
        }
        /// Reflect vector `v` about the surface with unit normal `n`.
        pub fn reflect(v: @This(), n: @This()) @This() {
            return v.sub(n.scale(2 * v.dot(n)));
        }
    };
}

// ---------------------------------------------------------------------------
// Vec4
// ---------------------------------------------------------------------------

/// A 4D vector generic over the scalar type `T`, commonly a homogeneous coordinate.
pub fn Vec4(comptime T: type) type {
    return struct {
        /// The x component.
        x: T,
        /// The y component.
        y: T,
        /// The z component.
        z: T,
        /// The w component (homogeneous coordinate).
        w: T,

        /// The zero vector (0, 0, 0, 0).
        pub const zero: @This() = .{ .x = 0, .y = 0, .z = 0, .w = 0 };

        /// Component-wise sum of two vectors.
        pub fn add(a: @This(), b: @This()) @This() {
            return .{ .x = a.x + b.x, .y = a.y + b.y, .z = a.z + b.z, .w = a.w + b.w };
        }
        /// Multiply every component by the scalar `s`.
        pub fn scale(v: @This(), s: T) @This() {
            return .{ .x = v.x * s, .y = v.y * s, .z = v.z * s, .w = v.w * s };
        }
        /// Dot (scalar) product of two vectors.
        pub fn dot(a: @This(), b: @This()) T {
            return a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w;
        }
        /// Unit vector in the same direction; returns `zero` for a zero-length input.
        pub fn normalize(v: @This()) @This() {
            const l = @sqrt(v.dot(v));
            if (l == 0) return zero;
            return v.scale(1 / l);
        }
        /// Drop the w component, returning the (x, y, z) part as a `Vec3`.
        pub fn xyz(v: @This()) Vec3(T) {
            return .{ .x = v.x, .y = v.y, .z = v.z };
        }
    };
}

// ---------------------------------------------------------------------------
// Mat4 — column-major 4x4 matrix
// ---------------------------------------------------------------------------

/// A column-major 4x4 matrix generic over `T`, for 3D transforms and projections.
pub fn Mat4(comptime T: type) type {
    return struct {
        /// 16 values in column-major order:
        /// [c0.x, c0.y, c0.z, c0.w, c1.x, c1.y, c1.z, c1.w, ...]
        data: [16]T,

        /// The identity matrix (no transform).
        pub const identity: @This() = .{ .data = .{
            1, 0, 0, 0,
            0, 1, 0, 0,
            0, 0, 1, 0,
            0, 0, 0, 1,
        } };

        /// Matrix product `a * b` (apply `b` first, then `a`).
        pub fn mul(a: @This(), b: @This()) @This() {
            var result: @This() = .{ .data = .{0} ** 16 };
            for (0..4) |col| {
                for (0..4) |row| {
                    var sum: T = 0;
                    for (0..4) |k| {
                        sum += a.data[k * 4 + row] * b.data[col * 4 + k];
                    }
                    result.data[col * 4 + row] = sum;
                }
            }
            return result;
        }

        /// Transform a `Vec4` by this matrix (matrix times column vector).
        pub fn mulVec(m: @This(), v: Vec4(T)) Vec4(T) {
            var out: [4]T = .{0} ** 4;
            for (0..4) |row| {
                out[row] = m.data[0 * 4 + row] * v.x +
                    m.data[1 * 4 + row] * v.y +
                    m.data[2 * 4 + row] * v.z +
                    m.data[3 * 4 + row] * v.w;
            }
            return .{ .x = out[0], .y = out[1], .z = out[2], .w = out[3] };
        }

        /// Translation matrix that moves points by (tx, ty, tz).
        pub fn translation(tx: T, ty: T, tz: T) @This() {
            var m = identity;
            m.data[12] = tx;
            m.data[13] = ty;
            m.data[14] = tz;
            return m;
        }

        /// Non-uniform scaling matrix with per-axis factors (sx, sy, sz).
        pub fn scaling(sx: T, sy: T, sz: T) @This() {
            var m = identity;
            m.data[0] = sx;
            m.data[5] = sy;
            m.data[10] = sz;
            return m;
        }

        /// Uniform scaling matrix applying the same factor `s` on all axes.
        pub fn uniformScaling(s: T) @This() {
            return scaling(s, s, s);
        }

        /// Rotation matrix about the x axis by `angle_rad` radians.
        pub fn rotationX(angle_rad: T) @This() {
            const c = @cos(angle_rad);
            const s = @sin(angle_rad);
            var m = identity;
            m.data[5] = c;
            m.data[6] = s;
            m.data[9] = -s;
            m.data[10] = c;
            return m;
        }

        /// Rotation matrix about the y axis by `angle_rad` radians.
        pub fn rotationY(angle_rad: T) @This() {
            const c = @cos(angle_rad);
            const s = @sin(angle_rad);
            var m = identity;
            m.data[0] = c;
            m.data[2] = -s;
            m.data[8] = s;
            m.data[10] = c;
            return m;
        }

        /// Rotation matrix about the z axis by `angle_rad` radians.
        pub fn rotationZ(angle_rad: T) @This() {
            const c = @cos(angle_rad);
            const s = @sin(angle_rad);
            var m = identity;
            m.data[0] = c;
            m.data[1] = s;
            m.data[4] = -s;
            m.data[5] = c;
            return m;
        }

        /// Look-at view matrix (right-handed) placing the camera at `eye` facing `target`.
        pub fn lookAt(eye: Vec3(T), target: Vec3(T), up: Vec3(T)) @This() {
            const f = target.sub(eye).normalize();
            const r = f.cross(up).normalize();
            const u = r.cross(f);

            var m = identity;
            m.data[0] = r.x;
            m.data[4] = r.y;
            m.data[8] = r.z;
            m.data[1] = u.x;
            m.data[5] = u.y;
            m.data[9] = u.z;
            m.data[2] = -f.x;
            m.data[6] = -f.y;
            m.data[10] = -f.z;
            m.data[12] = -r.dot(eye);
            m.data[13] = -u.dot(eye);
            m.data[14] = f.dot(eye);
            return m;
        }

        /// Perspective projection matrix from a vertical field of view (radians),
        /// aspect ratio (width/height), and near/far clip distances.
        pub fn perspective(fov_y_rad: T, aspect: T, near: T, far: T) @This() {
            const f = 1 / @tan(fov_y_rad / 2);
            var m: @This() = .{ .data = .{0} ** 16 };
            m.data[0] = f / aspect;
            m.data[5] = f;
            m.data[10] = (far + near) / (near - far);
            m.data[11] = -1;
            m.data[14] = (2 * far * near) / (near - far);
            return m;
        }

        /// Orthographic projection matrix mapping the given box to clip space.
        pub fn ortho(left: T, right: T, bottom: T, top: T, near: T, far: T) @This() {
            var m: @This() = .{ .data = .{0} ** 16 };
            m.data[0] = 2 / (right - left);
            m.data[5] = 2 / (top - bottom);
            m.data[10] = -2 / (far - near);
            m.data[12] = -(right + left) / (right - left);
            m.data[13] = -(top + bottom) / (top - bottom);
            m.data[14] = -(far + near) / (far - near);
            m.data[15] = 1;
            return m;
        }

        /// Read the element at the given column and row (column-major indexing).
        pub fn get(m: @This(), col: usize, row: usize) T {
            return m.data[col * 4 + row];
        }
    };
}

// ---------------------------------------------------------------------------
// Quat
// ---------------------------------------------------------------------------

/// A quaternion generic over `T`, used to represent 3D rotations.
pub fn Quat(comptime T: type) type {
    return struct {
        /// The x component of the vector (imaginary) part.
        x: T,
        /// The y component of the vector (imaginary) part.
        y: T,
        /// The z component of the vector (imaginary) part.
        z: T,
        /// The w (scalar/real) component.
        w: T,

        /// The identity quaternion (no rotation).
        pub const identity: @This() = .{ .x = 0, .y = 0, .z = 0, .w = 1 };

        /// Quaternion for a rotation of `angle_rad` radians about `axis` (axis is normalized internally).
        pub fn fromAxisAngle(axis: Vec3(T), angle_rad: T) @This() {
            const half = angle_rad / 2;
            const s = @sin(half);
            const n = axis.normalize();
            return .{ .x = n.x * s, .y = n.y * s, .z = n.z * s, .w = @cos(half) };
        }

        /// Quaternion from Euler angles in radians (pitch about x, yaw about y, roll about z).
        pub fn fromEuler(pitch: T, yaw: T, roll: T) @This() {
            const cp = @cos(pitch / 2);
            const sp = @sin(pitch / 2);
            const cy = @cos(yaw / 2);
            const sy = @sin(yaw / 2);
            const cr = @cos(roll / 2);
            const sr = @sin(roll / 2);
            return .{
                .w = cr * cp * cy + sr * sp * sy,
                .x = sr * cp * cy - cr * sp * sy,
                .y = cr * sp * cy + sr * cp * sy,
                .z = cr * cp * sy - sr * sp * cy,
            };
        }

        /// Hamilton product `a * b`, composing rotation `b` followed by `a`.
        pub fn mul(a: @This(), b: @This()) @This() {
            return .{
                .w = a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z,
                .x = a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
                .y = a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
                .z = a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w,
            };
        }

        /// Conjugate (negate the vector part); the inverse rotation for a unit quaternion.
        pub fn conjugate(q: @This()) @This() {
            return .{ .x = -q.x, .y = -q.y, .z = -q.z, .w = q.w };
        }

        /// Squared magnitude, avoiding the square root.
        pub fn lenSq(q: @This()) T {
            return q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w;
        }

        /// Magnitude (norm) of the quaternion.
        pub fn length(q: @This()) T {
            return @sqrt(q.lenSq());
        }

        /// Unit quaternion in the same direction; returns `identity` for a zero-length input.
        pub fn normalize(q: @This()) @This() {
            const l = q.length();
            if (l == 0) return identity;
            return .{ .x = q.x / l, .y = q.y / l, .z = q.z / l, .w = q.w / l };
        }

        /// Spherical linear interpolation from `a` to `b` by factor `t`, taking the shortest path.
        pub fn slerp(a: @This(), b: @This(), t: T) @This() {
            var dot_val = a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w;
            var bq = b;

            // Ensure shortest path
            if (dot_val < 0) {
                dot_val = -dot_val;
                bq = b.neg();
            }

            if (dot_val > 0.9995) {
                // Linear interpolation for very close quaternions
                const result: @This() = .{
                    .x = a.x + t * (bq.x - a.x),
                    .y = a.y + t * (bq.y - a.y),
                    .z = a.z + t * (bq.z - a.z),
                    .w = a.w + t * (bq.w - a.w),
                };
                return result.normalize();
            }

            const theta_0 = std.math.acos(dot_val);
            const theta = theta_0 * t;
            const sin_theta = @sin(theta);
            const sin_theta_0 = @sin(theta_0);

            const s0 = @cos(theta) - dot_val * sin_theta / sin_theta_0;
            const s1 = sin_theta / sin_theta_0;

            return .{
                .x = s0 * a.x + s1 * bq.x,
                .y = s0 * a.y + s1 * bq.y,
                .z = s0 * a.z + s1 * bq.z,
                .w = s0 * a.w + s1 * bq.w,
            };
        }

        /// Negate every component (represents the same rotation as the original).
        pub fn neg(q: @This()) @This() {
            return .{ .x = -q.x, .y = -q.y, .z = -q.z, .w = -q.w };
        }

        /// Convert the rotation to an equivalent 4x4 rotation matrix (normalized internally).
        pub fn toMat4(q: @This()) Mat4(T) {
            const qn = q.normalize();
            const xx = qn.x * qn.x;
            const yy = qn.y * qn.y;
            const zz = qn.z * qn.z;
            const xy = qn.x * qn.y;
            const xz = qn.x * qn.z;
            const yz = qn.y * qn.z;
            const wx = qn.w * qn.x;
            const wy = qn.w * qn.y;
            const wz = qn.w * qn.z;

            return .{ .data = .{
                1 - 2 * (yy + zz), 2 * (xy + wz),     2 * (xz - wy),     0,
                2 * (xy - wz),     1 - 2 * (xx + zz), 2 * (yz + wx),     0,
                2 * (xz + wy),     2 * (yz - wx),     1 - 2 * (xx + yy), 0,
                0,                 0,                 0,                 1,
            } };
        }
    };
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

test "Vec2 operations" {
    const V = Vec2(f32);
    const a = V{ .x = 3, .y = 4 };
    try std.testing.expectEqual(@as(f32, 25), a.lenSq());
    try std.testing.expectEqual(@as(f32, 5), a.length());
    const n = a.normalize();
    try std.testing.expectApproxEqAbs(@as(f32, 0.6), n.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.8), n.y, 0.001);
}

test "Vec2 dot product" {
    const V = Vec2(f32);
    try std.testing.expectEqual(@as(f32, 0), V.dot(.{ .x = 1, .y = 0 }, .{ .x = 0, .y = 1 }));
    try std.testing.expectEqual(@as(f32, 1), V.dot(.{ .x = 1, .y = 0 }, .{ .x = 1, .y = 0 }));
}

test "Vec3 cross product" {
    const V = Vec3(f32);
    const cross = V.cross(.{ .x = 1, .y = 0, .z = 0 }, .{ .x = 0, .y = 1, .z = 0 });
    try std.testing.expectEqual(@as(f32, 0), cross.x);
    try std.testing.expectEqual(@as(f32, 0), cross.y);
    try std.testing.expectEqual(@as(f32, 1), cross.z);
}

test "Vec3 normalize zero vector" {
    const V = Vec3(f32);
    const n = V.zero.normalize();
    try std.testing.expectEqual(@as(f32, 0), n.x);
    try std.testing.expectEqual(@as(f32, 0), n.y);
    try std.testing.expectEqual(@as(f32, 0), n.z);
}

test "Vec4 normalize" {
    const v = Vec4(f32){ .x = 3, .y = 0, .z = 4, .w = 0 };
    const n = v.normalize();
    try std.testing.expectApproxEqAbs(@as(f32, 0.6), n.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0.8), n.z, 0.001);
}

test "Mat4 identity" {
    const M = Mat4(f32);
    const m = M.identity;
    try std.testing.expectEqual(@as(f32, 1), m.get(0, 0));
    try std.testing.expectEqual(@as(f32, 1), m.get(1, 1));
    try std.testing.expectEqual(@as(f32, 0), m.get(0, 1));
}

test "Mat4 mul identity" {
    const M = Mat4(f32);
    const m = M.translation(5, 10, 15);
    const result = M.mul(M.identity, m);
    try std.testing.expectEqual(@as(f32, 5), result.get(3, 0));
    try std.testing.expectEqual(@as(f32, 10), result.get(3, 1));
}

test "Mat4 translation" {
    const M = Mat4(f32);
    const m = M.translation(3, 4, 5);
    try std.testing.expectEqual(@as(f32, 3), m.get(3, 0));
    try std.testing.expectEqual(@as(f32, 4), m.get(3, 1));
    try std.testing.expectEqual(@as(f32, 5), m.get(3, 2));
}

test "Mat4 perspective" {
    const m = Mat4(f32).perspective(std.math.pi / @as(f32, 4), 1.0, 0.1, 100.0);
    try std.testing.expect(m.get(0, 0) > 0);
    try std.testing.expect(m.get(1, 1) > 0);
}

test "Mat4 ortho" {
    const m = Mat4(f32).ortho(-10, 10, -10, 10, 0.1, 100.0);
    try std.testing.expect(m.get(0, 0) > 0);
    try std.testing.expect(m.get(1, 1) > 0);
}

test "Quat identity" {
    const q = Quat(f32).identity;
    try std.testing.expectEqual(@as(f32, 1), q.w);
    try std.testing.expectEqual(@as(f32, 0), q.x);
}

test "Quat fromAxisAngle" {
    const q = Quat(f32).fromAxisAngle(.{ .x = 0, .y = 1, .z = 0 }, std.math.pi / @as(f32, 2));
    const sqrt2_over_2: f32 = std.math.sqrt(2.0) / @as(f32, 2);
    try std.testing.expectApproxEqAbs(sqrt2_over_2, q.w, 0.001);
}

test "Quat slerp" {
    const a = Quat(f32).identity;
    const b = Quat(f32).fromAxisAngle(.{ .x = 0, .y = 1, .z = 0 }, @as(f32, std.math.pi));
    const mid = Quat(f32).slerp(a, b, 0.5);
    try std.testing.expect(mid.w > 0); // halfway rotation
}

test "Quat toMat4 roundtrip" {
    const q = Quat(f32).fromAxisAngle(.{ .x = 0, .y = 1, .z = 0 }, std.math.pi / @as(f32, 4));
    const m = q.toMat4();
    // (0,0,1) rotated 45° around Y → (sin45, 0, cos45)
    const v = m.mulVec(.{ .x = 0, .y = 0, .z = 1, .w = 0 });
    const sqrt2_over_2: f32 = std.math.sqrt(2.0) / @as(f32, 2);
    try std.testing.expectApproxEqAbs(sqrt2_over_2, v.x, 0.01);
    try std.testing.expectApproxEqAbs(sqrt2_over_2, v.z, 0.01);
}

test "Vec3 reflect" {
    const V = Vec3(f32);
    const v = V{ .x = 1, .y = -1, .z = 0 };
    const n = V{ .x = 0, .y = 1, .z = 0 };
    const r = v.reflect(n);
    try std.testing.expectApproxEqAbs(@as(f32, 1), r.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1), r.y, 0.001);
}

test "Vec2 lerp" {
    const V = Vec2(f32);
    const a = V{ .x = 0, .y = 0 };
    const b = V{ .x = 10, .y = 20 };
    const mid = V.lerp(a, b, 0.5);
    try std.testing.expectApproxEqAbs(@as(f32, 5), mid.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 10), mid.y, 0.001);
}

test "Vec3 distance" {
    const V = Vec3(f32);
    const a = V{ .x = 0, .y = 0, .z = 0 };
    const b = V{ .x = 3, .y = 4, .z = 0 };
    try std.testing.expectApproxEqAbs(@as(f32, 5), V.dist(a, b), 0.001);
}

test "Mat4 scaling" {
    const m = Mat4(f32).scaling(2, 3, 4);
    try std.testing.expectEqual(@as(f32, 2), m.get(0, 0));
    try std.testing.expectEqual(@as(f32, 3), m.get(1, 1));
    try std.testing.expectEqual(@as(f32, 4), m.get(2, 2));
    try std.testing.expectEqual(@as(f32, 1), m.get(3, 3));
}

test "Vec2 reflect" {
    const V = Vec2(f32);
    const v = V{ .x = 1, .y = -1 };
    const n = V{ .x = 0, .y = 1 };
    const r = v.reflect(n);
    try std.testing.expectApproxEqAbs(@as(f32, 1), r.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1), r.y, 0.001);
}

test "Vec2 dist" {
    const V = Vec2(f32);
    const a = V{ .x = 0, .y = 0 };
    const b = V{ .x = 3, .y = 4 };
    try std.testing.expectApproxEqAbs(@as(f32, 5), V.dist(a, b), 0.001);
}

test "Mat4 rotationZ" {
    const m = Mat4(f32).rotationZ(std.math.pi / @as(f32, 2));
    // (1,0,0) rotated 90° → (0,1,0)
    const v = m.mulVec(.{ .x = 1, .y = 0, .z = 0, .w = 0 });
    try std.testing.expectApproxEqAbs(@as(f32, 0), v.x, 0.01);
    try std.testing.expectApproxEqAbs(@as(f32, 1), v.y, 0.01);
}

test "Vec4 xyz extraction" {
    const v = Vec4(f32){ .x = 1, .y = 2, .z = 3, .w = 4 };
    const v3 = v.xyz();
    try std.testing.expectEqual(@as(f32, 1), v3.x);
    try std.testing.expectEqual(@as(f32, 2), v3.y);
    try std.testing.expectEqual(@as(f32, 3), v3.z);
}

test "Mat4 uniformScaling" {
    const m = Mat4(f32).uniformScaling(2);
    try std.testing.expectEqual(@as(f32, 2), m.get(0, 0));
    try std.testing.expectEqual(@as(f32, 2), m.get(1, 1));
    try std.testing.expectEqual(@as(f32, 2), m.get(2, 2));
    try std.testing.expectEqual(@as(f32, 1), m.get(3, 3));
}

// --- Integration-style tests (multiple functions working together) ---

test "Vec3 transform pipeline: scale → rotate → translate" {
    const V = Vec3(f32);
    const v = V{ .x = 1, .y = 0, .z = 0 };

    const scale_m = Mat4(f32).uniformScaling(2);
    const rot_m = Mat4(f32).rotationZ(std.math.pi / @as(f32, 2));
    const trans_m = Mat4(f32).translation(5, 10, 0);

    const combined = trans_m.mul(rot_m.mul(scale_m));
    const result = combined.mulVec(.{ .x = v.x, .y = v.y, .z = v.z, .w = 1 });

    // Scale 1,0,0 → 2,0,0; rotate 90° → 0,2,0; translate → 5,12,0
    try std.testing.expectApproxEqAbs(@as(f32, 5), result.x, 0.01);
    try std.testing.expectApproxEqAbs(@as(f32, 12), result.y, 0.01);
}

test "Quat from two rotations" {
    const q1 = Quat(f32).fromAxisAngle(.{ .x = 0, .y = 1, .z = 0 }, std.math.pi / @as(f32, 4));
    const q2 = Quat(f32).fromAxisAngle(.{ .x = 0, .y = 1, .z = 0 }, std.math.pi / @as(f32, 4));
    const combined = q1.mul(q2);
    // Two 45° Y rotations = 90° Y rotation
    const m = combined.toMat4();
    const v = m.mulVec(.{ .x = 1, .y = 0, .z = 0, .w = 0 });
    try std.testing.expectApproxEqAbs(@as(f32, 0), v.x, 0.01);
    try std.testing.expectApproxEqAbs(@as(f32, 0), v.y, 0.01);
    try std.testing.expectApproxEqAbs(@as(f32, -1), v.z, 0.01);
}

test "Vec2 normalize then scale" {
    const V = Vec2(f32);
    const v = V{ .x = 3, .y = 4 };
    const n = v.normalize().scale(10);
    try std.testing.expectApproxEqAbs(@as(f32, 6), n.x, 0.01);
    try std.testing.expectApproxEqAbs(@as(f32, 8), n.y, 0.01);
}

test "Mat4 ortho produces correct corners" {
    const m = Mat4(f32).ortho(-1, 1, -1, 1, 0, 1);
    // Top-right corner (1,1) should map to (1,1) in NDC
    const v = m.mulVec(.{ .x = 1, .y = 1, .z = 0.5, .w = 1 });
    try std.testing.expectApproxEqAbs(@as(f32, 1), v.x, 0.01);
    try std.testing.expectApproxEqAbs(@as(f32, 1), v.y, 0.01);
}

test "Vec3 sub and dot for direction check" {
    const V = Vec3(f32);
    const a = V{ .x = 1, .y = 0, .z = 0 };
    const b = V{ .x = 2, .y = 0, .z = 0 };
    const dir = b.sub(a).normalize();
    try std.testing.expectApproxEqAbs(@as(f32, 1), V.dot(dir, .{ .x = 1, .y = 0, .z = 0 }), 0.001);
}

test "Mat4 rotationX 90 degrees" {
    const m = Mat4(f32).rotationX(std.math.pi / @as(f32, 2));
    // (0,1,0) rotated 90° around X → (0,0,1)
    const v = m.mulVec(.{ .x = 0, .y = 1, .z = 0, .w = 0 });
    try std.testing.expectApproxEqAbs(@as(f32, 0), v.x, 0.01);
    try std.testing.expectApproxEqAbs(@as(f32, 0), v.y, 0.01);
    try std.testing.expectApproxEqAbs(@as(f32, 1), v.z, 0.01);
}

test "Mat4 rotationY 90 degrees" {
    const m = Mat4(f32).rotationY(std.math.pi / @as(f32, 2));
    // (1,0,0) rotated 90° around Y → (0,0,-1)
    const v = m.mulVec(.{ .x = 1, .y = 0, .z = 0, .w = 0 });
    try std.testing.expectApproxEqAbs(@as(f32, 0), v.x, 0.01);
    try std.testing.expectApproxEqAbs(@as(f32, 0), v.y, 0.01);
    try std.testing.expectApproxEqAbs(@as(f32, -1), v.z, 0.01);
}

test "Mat4 lookAt basic" {
    const eye = Vec3(f32){ .x = 0, .y = 0, .z = 5 };
    const target = Vec3(f32){ .x = 0, .y = 0, .z = 0 };
    const up = Vec3(f32){ .x = 0, .y = 1, .z = 0 };
    const m = Mat4(f32).lookAt(eye, target, up);
    // Should produce a valid view matrix (not identity)
    try std.testing.expect(m.get(0, 0) != 0);
    try std.testing.expect(m.get(1, 1) != 0);
    try std.testing.expect(m.get(2, 2) != 0);
}

test "Quat fromEuler no rotation" {
    const q = Quat(f32).fromEuler(0, 0, 0);
    try std.testing.expectApproxEqAbs(@as(f32, 1), q.w, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0), q.x, 0.001);
}

test "Quat conjugate" {
    const q = Quat(f32){ .x = 1, .y = 2, .z = 3, .w = 4 };
    const c = q.conjugate();
    try std.testing.expectEqual(@as(f32, -1), c.x);
    try std.testing.expectEqual(@as(f32, -2), c.y);
    try std.testing.expectEqual(@as(f32, -3), c.z);
    try std.testing.expectEqual(@as(f32, 4), c.w);
}

test "Vec2 neg and add" {
    const V = Vec2(f32);
    const a = V{ .x = 3, .y = 4 };
    const b = V{ .x = 1, .y = 2 };
    const result = a.add(b.neg());
    try std.testing.expectEqual(@as(f32, 2), result.x);
    try std.testing.expectEqual(@as(f32, 2), result.y);
}

test "Vec3 lenSq and length" {
    const v = Vec3(f32){ .x = 3, .y = 4, .z = 0 };
    try std.testing.expectEqual(@as(f32, 25), v.lenSq());
    try std.testing.expectEqual(@as(f32, 5), v.length());
}

test "Mat4 mul identity is identity" {
    const m = Mat4(f32).rotationZ(0.5);
    const result = Mat4(f32).identity.mul(m);
    // M * I should equal M
    for (0..16) |i| {
        try std.testing.expectApproxEqAbs(m.data[i], result.data[i], 0.001);
    }
}

test "Quat identity rotation preserves vector" {
    const q = Quat(f32).identity;
    const m = q.toMat4();
    const v = m.mulVec(.{ .x = 1, .y = 2, .z = 3, .w = 0 });
    try std.testing.expectApproxEqAbs(@as(f32, 1), v.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 2), v.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 3), v.z, 0.001);
}

test "Vec2 zero operations" {
    const V = Vec2(f32);
    const z = V.zero;
    try std.testing.expectEqual(@as(f32, 0), z.x);
    try std.testing.expectEqual(@as(f32, 0), z.y);
    try std.testing.expectEqual(@as(f32, 0), z.length());
    try std.testing.expectEqual(@as(f32, 0), z.dot(z));
}

test "Vec3 cross product anti-commutative" {
    const V = Vec3(f32);
    const a = V{ .x = 1, .y = 0, .z = 0 };
    const b = V{ .x = 0, .y = 1, .z = 0 };
    const ab = V.cross(a, b);
    const ba = V.cross(b, a);
    // a×b = -(b×a)
    try std.testing.expectApproxEqAbs(ab.x, -ba.x, 0.001);
    try std.testing.expectApproxEqAbs(ab.y, -ba.y, 0.001);
    try std.testing.expectApproxEqAbs(ab.z, -ba.z, 0.001);
}

test "Mat4 get row/col" {
    const m = Mat4(f32).identity;
    try std.testing.expectEqual(@as(f32, 1), m.get(0, 0));
    try std.testing.expectEqual(@as(f32, 1), m.get(1, 1));
    try std.testing.expectEqual(@as(f32, 0), m.get(0, 1));
    try std.testing.expectEqual(@as(f32, 0), m.get(1, 0));
}

test "Mat4 mulVec transforms point" {
    // Translation matrix: translate (5, 10, 0)
    var m = Mat4(f32).identity;
    m.data[12] = 5;
    m.data[13] = 10;
    m.data[14] = 0;
    const v = m.mulVec(.{ .x = 1, .y = 2, .z = 3, .w = 1 });
    try std.testing.expectApproxEqAbs(@as(f32, 6), v.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 12), v.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 3), v.z, 0.001);
}

// --- Mathematical property/invariant tests ---

test "Mat4 rotation preserves vector length" {
    const M = Mat4(f32);
    const v = Vec3(f32){ .x = 3, .y = 4, .z = 0 };
    const orig_len = v.length();
    const angle = std.math.pi / @as(f32, 3);

    const rx = M.rotationX(angle);
    const rvx = rx.mulVec(.{ .x = v.x, .y = v.y, .z = v.z, .w = 0 });
    const vx = Vec3(f32){ .x = rvx.x, .y = rvx.y, .z = rvx.z };
    try std.testing.expectApproxEqAbs(orig_len, vx.length(), 0.01);

    const ry = M.rotationY(angle);
    const rvy = ry.mulVec(.{ .x = v.x, .y = v.y, .z = v.z, .w = 0 });
    const vy = Vec3(f32){ .x = rvy.x, .y = rvy.y, .z = rvy.z };
    try std.testing.expectApproxEqAbs(orig_len, vy.length(), 0.01);

    const rz = M.rotationZ(angle);
    const rvz = rz.mulVec(.{ .x = v.x, .y = v.y, .z = v.z, .w = 0 });
    const vz = Vec3(f32){ .x = rvz.x, .y = rvz.y, .z = rvz.z };
    try std.testing.expectApproxEqAbs(orig_len, vz.length(), 0.01);
}

test "Mat4 multiplication is associative" {
    const M = Mat4(f32);
    const a = M.rotationX(0.5);
    const b = M.rotationY(0.3);
    const c = M.rotationZ(0.7);

    const ab_c = a.mul(b).mul(c);
    const a_bc = a.mul(b.mul(c));

    for (0..16) |i| {
        try std.testing.expectApproxEqAbs(ab_c.data[i], a_bc.data[i], 0.001);
    }
}

test "Mat4 translation moves origin" {
    const m = Mat4(f32).translation(5, 10, 2);
    const origin = m.mulVec(.{ .x = 0, .y = 0, .z = 0, .w = 1 });
    try std.testing.expectApproxEqAbs(@as(f32, 5), origin.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 10), origin.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 2), origin.z, 0.001);
}

test "Vec2 dot product commutative" {
    const V = Vec2(f32);
    const a = V{ .x = 3, .y = 7 };
    const b = V{ .x = 11, .y = 13 };
    try std.testing.expectApproxEqAbs(a.dot(b), b.dot(a), 0.001);
}

test "Vec3 dot product commutative" {
    const V = Vec3(f32);
    const a = V{ .x = 2, .y = 5, .z = 8 };
    const b = V{ .x = 3, .y = 7, .z = 11 };
    try std.testing.expectApproxEqAbs(a.dot(b), b.dot(a), 0.001);
}

test "Mat4 identity mul is identity" {
    const a = Mat4(f32).identity;
    const b = Mat4(f32).identity;
    const c = a.mul(b);
    for (0..16) |i| {
        const expected: f32 = if (i % 5 == 0) 1.0 else 0.0;
        try std.testing.expectApproxEqAbs(expected, c.data[i], 0.001);
    }
}

test "Quat identity is no rotation" {
    const q = Quat(f32).identity;
    try std.testing.expectApproxEqAbs(@as(f32, 1), q.w, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0), q.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0), q.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0), q.z, 0.001);
}

test "Vec2 zero vector" {
    const v = Vec2(f32).zero;
    try std.testing.expectEqual(@as(f32, 0), v.x);
    try std.testing.expectEqual(@as(f32, 0), v.y);
    try std.testing.expectEqual(@as(f32, 0), v.length());
}

test "Mat4 scaling preserves zero" {
    const m = Mat4(f32).scaling(2, 3, 4);
    const v = m.mulVec(.{ .x = 0, .y = 0, .z = 0, .w = 1 });
    try std.testing.expectApproxEqAbs(@as(f32, 0), v.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0), v.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 0), v.z, 0.001);
}

test "Mat4 perspective clips near plane" {
    const m = Mat4(f32).perspective(std.math.pi / @as(f32, 4), 1.0, 0.1, 100.0);
    // Point on near plane should have z = -1 in NDC after perspective divide
    const near_pt = m.mulVec(.{ .x = 0, .y = 0, .z = -0.1, .w = 1 });
    const ndc_z = near_pt.z / near_pt.w;
    try std.testing.expectApproxEqAbs(@as(f32, -1), ndc_z, 0.01);
}

test "example: normalize (1,2,3)" {
    const raw = Vec3(f32){ .x = 1, .y = 2, .z = 3 };
    const v = raw.normalize();
    try std.testing.expectApproxEqAbs(@as(f32, 0.27), v.x, 0.01);
    try std.testing.expectApproxEqAbs(@as(f32, 0.53), v.y, 0.01);
}

test "Vec2(f64) length" {
    const v = Vec2(f64){ .x = 3.0, .y = 4.0 };
    try std.testing.expectApproxEqAbs(@as(f64, 5.0), v.length(), 0.001);
}

test "Vec3(f64) operations" {
    const v = Vec3(f64){ .x = 1.0, .y = 2.0, .z = 2.0 };
    try std.testing.expectApproxEqAbs(@as(f64, 3.0), v.length(), 0.001);
    const n = v.normalize();
    try std.testing.expectApproxEqAbs(@as(f64, 1.0), n.length(), 0.001);
}

test "Mat4(f64) translation" {
    const m = Mat4(f64).translation(1.5, 2.5, 3.5);
    const v = m.mulVec(.{ .x = 0, .y = 0, .z = 0, .w = 1 });
    try std.testing.expectApproxEqAbs(@as(f64, 1.5), v.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f64, 2.5), v.y, 0.001);
}

test "Quat(f64) fromAxisAngle" {
    const q = Quat(f64).fromAxisAngle(.{ .x = 0, .y = 1, .z = 0 }, std.math.pi / @as(f64, 2));
    try std.testing.expectApproxEqAbs(@as(f64, 0.707), q.w, 0.01);
}

test "complete model-view-projection pipeline" {
    const M = Mat4(f32);
    const model = M.rotationY(std.math.pi / @as(f32, 4)).mul(M.translation(5, 0, 0));
    const view = M.lookAt(.{ .x = 0, .y = 5, .z = 10 }, .{ .x = 0, .y = 0, .z = 0 }, .{ .x = 0, .y = 1, .z = 0 });
    const proj = M.perspective(std.math.pi / @as(f32, 4), 16.0 / 9.0, 0.1, 100.0);
    const mvp = proj.mul(view).mul(model);
    // Transform a world-space point
    const clip = mvp.mulVec(.{ .x = 5, .y = 0, .z = 0, .w = 1 });
    // Should be within clip space
    try std.testing.expect(clip.w > 0);
    const ndc_x = clip.x / clip.w;
    try std.testing.expect(ndc_x > -2 and ndc_x < 2);
}

// --- Focused tests for previously untested public declarations ---

test "Vec2 unit and one constants" {
    const V = Vec2(f32);
    try std.testing.expectEqual(@as(f32, 1), V.one.x);
    try std.testing.expectEqual(@as(f32, 1), V.one.y);
    try std.testing.expectEqual(@as(f32, 1), V.unit_x.length());
    try std.testing.expectEqual(@as(f32, 1), V.unit_y.length());
    try std.testing.expectEqual(@as(f32, 0), V.unit_x.dot(V.unit_y));
}

test "Vec3 unit and one constants" {
    const V = Vec3(f32);
    try std.testing.expectEqual(@as(f32, 3), V.one.x + V.one.y + V.one.z);
    try std.testing.expectEqual(@as(f32, 1), V.unit_x.length());
    try std.testing.expectEqual(@as(f32, 1), V.unit_y.length());
    try std.testing.expectEqual(@as(f32, 1), V.unit_z.length());
    // Right-handed: unit_x cross unit_y = unit_z.
    const c = V.cross(V.unit_x, V.unit_y);
    try std.testing.expectApproxEqAbs(@as(f32, 1), c.z, 0.001);
}

test "Vec3 add sub scale neg" {
    const V = Vec3(f32);
    const a = V{ .x = 1, .y = 2, .z = 3 };
    const b = V{ .x = 4, .y = 5, .z = 6 };
    const sum = a.add(b);
    try std.testing.expectEqual(@as(f32, 5), sum.x);
    try std.testing.expectEqual(@as(f32, 9), sum.z);
    const diff = b.sub(a);
    try std.testing.expectEqual(@as(f32, 3), diff.x);
    const scaled = a.scale(2);
    try std.testing.expectEqual(@as(f32, 2), scaled.x);
    try std.testing.expectEqual(@as(f32, 6), scaled.z);
    const negated = a.neg();
    try std.testing.expectEqual(@as(f32, -1), negated.x);
    try std.testing.expectEqual(@as(f32, -3), negated.z);
}

test "Vec3 lerp midpoint" {
    const V = Vec3(f32);
    const a = V{ .x = 0, .y = 0, .z = 0 };
    const b = V{ .x = 10, .y = 20, .z = 30 };
    const mid = V.lerp(a, b, 0.5);
    try std.testing.expectApproxEqAbs(@as(f32, 5), mid.x, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 10), mid.y, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 15), mid.z, 0.001);
}

test "Vec4 add scale dot and zero" {
    const V = Vec4(f32);
    const a = V{ .x = 1, .y = 2, .z = 3, .w = 4 };
    const b = V{ .x = 5, .y = 6, .z = 7, .w = 8 };
    const sum = a.add(b);
    try std.testing.expectEqual(@as(f32, 6), sum.x);
    try std.testing.expectEqual(@as(f32, 12), sum.w);
    const scaled = a.scale(3);
    try std.testing.expectEqual(@as(f32, 3), scaled.x);
    try std.testing.expectEqual(@as(f32, 12), scaled.w);
    // dot = 5 + 12 + 21 + 32 = 70
    try std.testing.expectEqual(@as(f32, 70), V.dot(a, b));
    try std.testing.expectEqual(@as(f32, 0), V.zero.x + V.zero.w);
}

test "Vec4 normalize zero vector" {
    const n = Vec4(f32).zero.normalize();
    try std.testing.expectEqual(@as(f32, 0), n.x);
    try std.testing.expectEqual(@as(f32, 0), n.w);
}

test "Quat lenSq length and normalize" {
    const q = Quat(f32){ .x = 1, .y = 2, .z = 2, .w = 4 };
    // lenSq = 1 + 4 + 4 + 16 = 25
    try std.testing.expectEqual(@as(f32, 25), q.lenSq());
    try std.testing.expectEqual(@as(f32, 5), q.length());
    const n = q.normalize();
    try std.testing.expectApproxEqAbs(@as(f32, 1), n.length(), 0.001);
}

test "Quat normalize zero returns identity" {
    const q = Quat(f32){ .x = 0, .y = 0, .z = 0, .w = 0 };
    const n = q.normalize();
    try std.testing.expectEqual(@as(f32, 1), n.w);
    try std.testing.expectEqual(@as(f32, 0), n.x);
}

test "Quat neg flips all components" {
    const q = Quat(f32){ .x = 1, .y = -2, .z = 3, .w = -4 };
    const n = q.neg();
    try std.testing.expectEqual(@as(f32, -1), n.x);
    try std.testing.expectEqual(@as(f32, 2), n.y);
    try std.testing.expectEqual(@as(f32, -3), n.z);
    try std.testing.expectEqual(@as(f32, 4), n.w);
}

test "Quat fromEuler single angle is a unit rotation" {
    // A rotation about a single Euler axis has scalar part cos(angle/2)
    // and stays normalized, regardless of the axis convention used.
    const angle = std.math.pi / @as(f32, 3);
    const q = Quat(f32).fromEuler(angle, 0, 0);
    try std.testing.expectApproxEqAbs(@cos(angle / 2.0), q.w, 0.001);
    try std.testing.expectApproxEqAbs(@as(f32, 1), q.length(), 0.001);
}
