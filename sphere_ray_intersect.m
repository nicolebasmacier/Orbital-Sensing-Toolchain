function [hit, t, q] = sphere_ray_intersect(p, d, s_center, s_radius)
%SPHERE_RAY_INTERSECT  Ray–sphere intersection (nearest hit along a ray).
%
%   [hit, t, q] = sphere_ray_intersect(p, d, s_center, s_radius)
%
% Ray model (parametric line):
%   X(t) = p + t*d
%   p : ray origin (3x1 or 1x3)
%   d : ray direction (3x1 or 1x3)  (does NOT need to be unit length here)
%   t : scalar parameter ("distance" if d is unit length)
%
% Sphere model:
%   ||X - c||^2 = r^2
%   c : sphere center (3x1 or 1x3)
%   r : sphere radius (scalar)
%
% Derivation sketch (why a quadratic appears):
%   Plug X(t)=p+t*d into sphere equation:
%     ||(p + t*d) - c||^2 = r^2
%   Let m = p - c (vector from center to ray origin), then:
%     ||m + t*d||^2 = r^2
%     (m + t*d)·(m + t*d) = r^2
%     (d·d)t^2 + 2(m·d)t + (m·m - r^2) = 0
%   This is a quadratic:  a t^2 + b t + c0 = 0
%     a  = d·d
%     b  = 2(m·d)
%     c0 = m·m - r^2
%   Discriminant:
%     Δ = b^2 - 4ac0
%     Δ < 0  -> no real intersection
%     Δ = 0  -> tangent (1 intersection)
%     Δ > 0  -> two intersections (enter/exit)
%
% Output convention:
%   - hit = true if the ray intersects the sphere at any real t.
%   - We return the *nearest* intersection in the ray's forward direction:
%       smallest t >= 0 (within a small epsilon).
%   - If the ray starts inside the sphere, the "entry" root is negative and
%     the "exit" root is positive; we return the exit root.
%
% Notes:
%   - If you guarantee d is unit-length, you can simplify the math:
%       a = 1, bHalf = m·d, c0 = m·m - r^2, and Δ = bHalf^2 - c0
%     which matches common optimized forms in real-time collision / ray tracing.
%
% Reference (online):
%   - Wikipedia “Line–sphere intersection” (vector expansion + discriminant cases)

% -----
% I/O cleanup (accept row or column vectors)
% -----
p = p(:);
d = d(:);
c = s_center(:);
r = s_radius;

hit = false;
t   = NaN;
q   = [NaN, NaN, NaN];

% Basic validation
if numel(p) ~= 3 || numel(d) ~= 3 || numel(c) ~= 3
    error('p, d, and s_center must be 3-element vectors.');
end
if ~isscalar(r) || r <= 0
    error('s_radius must be a positive scalar.');
end

% -----
% Quadratic coefficients
% -----
m  = p - c;                 % from sphere center to ray origin
a  = dot(d, d);             % d·d  ( = 1 if d is unit)
b  = 2 * dot(m, d);         % 2(m·d)
c0 = dot(m, m) - r^2;       % m·m - r^2

% If direction is near-zero, ray is ill-defined
if a < 1e-15
    return;
end

% Optional fast reject:
% If origin is outside sphere (c0 > 0) and ray points away from sphere, no hit.
% Condition "points away" is m·d > 0 (since m points from center to origin).
% Using b = 2(m·d):  m·d > 0  <=>  b > 0
if (c0 > 0) && (b > 0)
    return;
end

% -----
% Discriminant: tells whether there are real intersection(s)
% -----
disc = b*b - 4*a*c0;        % Δ = b^2 - 4ac0

if disc < 0
    return;                 % misses the sphere
end

sqrt_disc = sqrt(disc);

% Two roots (could be equal if tangent):
t0 = (-b - sqrt_disc) / (2*a);   % "near" intersection
t1 = (-b + sqrt_disc) / (2*a);   % "far"  intersection

% -----
% Choose the appropriate root for a ray (not an infinite line)
% -----
eps_t = 1e-12;              % small tolerance for numerical noise

% Prefer smallest nonnegative root (closest hit in front of origin)
if t0 >= eps_t
    t = t0;
elseif t1 >= eps_t
    t = t1;                 % started inside sphere or near-root is behind origin
else
    return;                 % both intersections are behind the ray origin
end

hit = true;

% Intersection point on the sphere surface
q_col = p + t*d;
q = q_col.';                % return as 1x3 row, like your original

end
