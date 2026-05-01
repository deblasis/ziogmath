# ziogmath

> Game math library for Zig: Vec2/3/4, Mat4, Quat with operator overloading. Pure Zig, comptime generic over f32/f64.

Part of the [zio-zig](https://github.com/deblasis/zio-zig) ecosystem.

## Quick start

```zig
const gmath = @import("ziogmath");

const V2 = gmath.Vec2(f32);
const V3 = gmath.Vec3(f32);
const M4 = gmath.Mat4(f32);
const Q = gmath.Quat(f32);

// Vector operations
const a = V2{ .x = 3, .y = 4 };
const b = V2{ .x = 1, .y = 2 };
const sum = a.add(b);            // { 4, 6 }
const len = a.length();          // 5.0
const dist = a.dist(b);          // distance between a and b
const dot = a.dot(b);            // dot product
const norm = a.normalize();      // unit vector

// Matrix operations
const model = M4.translation(10, 20, 0).mul(M4.rotationZ(3.14159 / 4));
const view = M4.lookAt(.{.x=0,.y=0,.z=5}, .{.x=0,.y=0,.z=0}, .{.x=0,.y=1,.z=0});
const proj = M4.perspective(std.math.pi / 4, 16.0/9.0, 0.1, 1000);

// Quaternion operations
const q = Q.fromAxisAngle(.{.x=0,.y=1,.z=0}, std.math.pi / 2);
const combined = q.mul(Q.fromEuler(0.1, 0.2, 0));
const mat = combined.toMat4();
```

```bash
zig build test          # Run 56 tests
zig build run-example   # Run example
```

## Example output
```
$ zig build run-example
Vec2 add(3,4)+(1,2) = (4, 6)
Vec2 length(3,4) = 5.0
Vec2 dist = 2.83
Vec2 dot = 11
Vec2 normalize = (0.60, 0.80)
Cross (1,0,0)×(0,1,0) = (0, 0, 1)
Model[0][0] = 0.707
View[2][2] = 1.000
Proj[0][0] = 1.358
Quat fromAxisAngle(Y, 90°) w=0.707
```
## API

### Vec2(T) / Vec3(T) / Vec4(T)

Generic vector types with `.x`, `.y`, `.z`, `.w` fields.

| Method | Description |
|--------|-------------|
| `add(b)`, `sub(b)` | Vector addition/subtraction |
| `scale(s)` | Scalar multiplication |
| `neg()` | Negation |
| `dot(b)` | Dot product |
| `length()`, `lenSq()` | Length and squared length |
| `normalize()` | Unit vector |
| `dist(b)` | Distance to another vector |
| `lerp(b, t)` | Linear interpolation |
| `reflect(n)` | Reflection off normal |

Vec3 also has `cross(b)` (static: `Vec3(f32).cross(a, b)`).

### Mat4(T)

4×4 column-major matrix stored as `data: [16]T`.

| Method | Description |
|--------|-------------|
| `identity` | Identity matrix |
| `mul(b)` | Matrix multiplication |
| `mulVec(v)` | Transform a Vec4 |
| `get(col, row)` | Element access |
| `translation(tx, ty, tz)` | Translation matrix |
| `scaling(sx, sy, sz)`, `uniformScaling(s)` | Scale matrices |
| `rotationX/Y/Z(angle)` | Rotation matrices |
| `lookAt(eye, target, up)` | View matrix |
| `perspective(fov, aspect, near, far)` | Perspective projection |
| `ortho(left, right, bottom, top, near, far)` | Orthographic projection |

### Quat(T)

Quaternion with `.x`, `.y`, `.z`, `.w` fields.

| Method | Description |
|--------|-------------|
| `identity` | Identity quaternion (0,0,0,1) |
| `fromAxisAngle(axis, angle)` | Axis-angle to quaternion |
| `fromEuler(pitch, yaw, roll)` | Euler angles to quaternion |
| `mul(b)` | Quaternion multiplication |
| `conjugate()` | Conjugate |
| `normalize()` | Unit quaternion |
| `slerp(b, t)` | Spherical linear interpolation |
| `toMat4()` | Convert to rotation matrix |

## License

MIT. Copyright (c) 2026 Alessandro De Blasis.
