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
Rx = Re; Ry = Re; Rz = Re*(1-EarthConstants.EARTH_FLATTENING); %for ellipsoidal earth

%% Get unit vectors of rays at the ONA and compute the rEF positions of 
% points intersecting with Earth at the border of the ONA cone

angle_range = linspace(0,2*pi,nPts);
xrange = sin(ONA) *cos(angle_range);
yrange = sin(ONA) *sin(angle_range);
uvec_borders = unit([xrange; yrange; -cos(ONA)*ones(1,nPts)],1);

% global nadir pointing
uvec_zECEF = [0 0 -1]';
% sv track unit vector (pointing), sv nadir pointing
uvec_nadir = unit(-sv_rEF(1:3));

ang = angle_between_uvec(uvec_nadir, uvec_zECEF);
rotaxis = cross(uvec_nadir, uvec_zECEF);
uvec_ECEF_borders = axangxform(uvec_borders,rotaxis,ang);
rEF_ONA = LineEllipsoidIntersection(sv_rEF(1:3),uvec_ECEF_borders,Rx,Ry,Rz); %[km]

LLA_ONA = ecef2lla(rEF_ONA*1e3); % this is [0 to 2*pi] so adjust
lat = LLA_ONA(1,:); 
lon = LLA_ONA(2,:);
lon = wrapToPi(unwrap(lon));

if nargout==0
 % Plot results
end
end
