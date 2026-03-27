function [lla2, info] = llcont(lla, which)
%LLCONT Make [lat lon] continuous using angular continuity by shifting
% values 
%
% Assumes input already wrapped:
%   lat in ~[-pi/2, pi/2], lon in ~[-pi, pi]
%
% Output is a continuous branch encoding (may shift numerically):
%   lat_out in [0, pi) plus possibly +pi
%   lon_out in [0, 2*pi) plus possibly +2*pi
%
% which: 'both' (default), 'lat', or 'lon'

    if nargin < 2, which = 'both'; end
    if size(lla,2) ~= 2
        error('lla must be N-by-2 as [lat lon] in radians.');
    end

    lat = lla(:,1);
    lon = lla(:,2);

    info = struct();

    switch lower(which)
        case 'lat'
            [lat2, iLat] = ang_cont(lat, pi,   pi/2);   % wrap boundary at +/-pi/2, period pi
            lla2 = [lat2 lon];
            info.lat = iLat;

        case 'lon'
            [lon2, iLon] = ang_cont(lon, 2*pi, pi);     % wrap boundary at +/-pi, period 2*pi
            lla2 = [lat lon2];
            info.lon = iLon;

        case 'both'
            [lat2, iLat] = ang_cont(lat, pi,   pi/2);
            [lon2, iLon] = ang_cont(lon, 2*pi, pi);
            lla2 = [lat2 lon2];
            info.lat = iLat;
            info.lon = iLon;

        otherwise
            error('which must be ''both'', ''lat'', or ''lon''.');
    end
end

function [xOut, info] = ang_cont(xIn, period, offset)
% ang_cont  continuity:
%  1) map to [0,period) via mod(x+offset,period)
%  2) find largest gap in dataset
%  3) pick start after largest gap
%  4) add +period to values < startMod (so all lie in one continuous interval)
%
% Output stays in that shifted [0,period)+k*period domain (does NOT subtract offset),
% matching the old lon-only style.

    x = xIn(:);

    info = struct();
    info.didShift = false;

    if numel(x) <= 1
        xOut = xIn;
        info.span = 0;
        return;
    end

    % Map to [0, period)
    xP = mod(x + offset, period);

    % Largest gap including wrap-around
    xS   = sort(xP);
    % Last element is added so that if there is no discontinuity nothing
    % happens
    xExt = [xS; xS(1) + period];
    gaps = diff(xExt);
    [maxGap, idx] = max(gaps);

    % Start after largest gap
    start    = xExt(idx+1);
    startMod = mod(start, period);

    % Shift to one continuous interval [start, start+period)
    xShift = xP;
    mask = xShift < startMod;
    xShift(mask) = xShift(mask) + period;

    xOut = reshape(xShift, size(xIn));

    info.didShift = any(mask);
    info.maxGap   = maxGap;
    info.start    = startMod;
    info.span     = max(xShift) - min(xShift);
end
