classdef EarthConstants
%{

Used this reference for some of the constants
    -Earth Constants: Wold Geodetic System 1984
    http://www.unoosa.org/pdf/icg/2012/template/WGS_84.pdf

---------------------------------------------------------------------------
%}
	properties(Constant)

		%Earth Constants
        EARTH_RADIUS            = 6378.1363;             	% [km]
        EARTH_RADIUS_M          = 6378136.3;              	% [m]
        EARTH_ELLIPSOID_SMA  	= 6356.75160056;            % [km]
        EARTH_ELLIPSOID_SMA_M	= 6356751.60056;            % [m]
        EARTH_MASS              = 5.9742e24;                % [kg]
        EARTH_MU                = 398600.4418;              % [km^3/s^2]
        EARTH_MU_M 				= 3.9860043543609598e14;    % [m^3/s^2]
        EARTH_FLATTENING        = 1/298.257223563;
        EARTH_SURFACE_GRAVITY   = 9.80665;               	% [m/s^2]
        EARTH_ROTATION          = 7.292115e-5;              % [rad/s]
        EARTH_ROTATION_DAY      = 365.242199;               % [deg/day]
        EARTH_WGS_ECCENTRICITY      = 0.081819221456;
        EARTH_WGS_ECCENTRICITY_SQR  = 0.00669438499966597;
        J2                      = 0.00108262998905;
    end
end