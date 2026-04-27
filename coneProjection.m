function [lat,lon,rEFb] = coneProjection(sv_rEF,ONA,nPts)


%{
  - Compute a cone projection on Earth based an off nadir angle from an SV orbit
    ECEF state. Outputs the lat, lon, and corresponding ECEF
    points of the boundary that it's intersecting Earth (WGS84 ellipsoid)
-------------------------------------------------------------------------
INPUTS:
  -sv_rEF                (3,1)   [km]
      Earth-fixed position of the SV 
  -ONA            (1,1)   [rad]
      Off-Nadir-Angle of boresight. 
  -nPts                (1,1)      {optional}          
      Number of points to use to project cone. Default is 50
-------------------------------------------------------------------------
OUTPUTS:
  -lat        (1,:)       [rad]
      Latitude of the projected FOV boundary on Earth
  -lon        (1,:)       [rad]
      Longitude of the projected FOV boundary on Earth
  -rEFb    (3,:)         [rad]
      ECEF position of the projected off nadir restriction boundary on Earth

%}
if nargin<3
    nPts = 50; %default number of points
end

if nargin<1

% Create unit testing

    return
end

%% Constants
Re = EarthConstants.EARTH_RADIUS; %(km)
% TODO:  UPDATE FOR ELLIPSOIDAL EARTH
% Rx = Re; Ry = Re; Rz = Re*(1-EarthConstants.EARTH_FLATTENING); 
%% Get unit vectors of rays at the ONA and compute the rEF positions of 
% points intersecting with Earth at the border of the ONA cone

angle_range = linspace(0,2*pi,nPts);
xrange = sin(ONA) *cos(angle_range);
yrange = sin(ONA) *sin(angle_range);
% angular space
borders_ang = unit([xrange; yrange; -cos(ONA)*ones(1,nPts)],1);

% global nadir pointing
pzECEF = [0 0 -1]';
% sv track unit vector (pointing), sv nadir pointing
unadir_ecef = norm(-sv_rEF(1:3));

% angle betweent vectors
ang = calc_ang(unadir_ecef, pzECEF);
rotaxis = cross(unadir_ecef, pzECEF);
% get unit vectors in ECEF for spherical intersection
borders_ecef = axangxform(borders_ang,rotaxis,ang);

% [hit, t, q] = sphere_ray_intersect(p, d, s_center, s_radius)
e_cent = [0;0;0];
rEF_ONA = sphere_ray_intersect(sv_rEF(1:3),borders_ecef,e_cent,Re); %[km]

% convert ECEF intersection points rEF_ONA to lla for ONA vector
lat = LLA_ONA(1,:); 
lon = LLA_ONA(2,:);
lon = wrapToPi(unwrap(lon));

end
