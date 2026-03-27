function lla2 = llwrap(lla)
%LLWRAP Wrap [lat lon] in radians to standard intervals:
%   lat -> [-pi/2,  pi/2)
%   lon -> [-pi,    pi)
%
% Input/Output: N-by-2 [lat lon] radians

    if size(lla,2) ~= 2
        error('lla must be N-by-2 as [lat lon] in radians.');
    end

    lat = lla(:,1);
    lon = lla(:,2);

    % Wrap lat to [-pi/2, pi/2) using period pi
    lat = mod(lat + pi/2, pi) - pi/2;

    % Wrap lon to [-pi, pi) using period 2*pi
    lon = mod(lon + pi, 2*pi) - pi;

    lla2 = [lat lon];
end
