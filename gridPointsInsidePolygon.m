function [xGridIn, yGridIn, ptsIn] = gridPointsInsidePolygon(xPoly, yPoly, dx, dy)
%GRIDPOINTSINSIDEPOLYGON Generate grid points inside a polygon
%
% Inputs:
%   xPoly, yPoly : polygon boundary vertices (same length)
%   dx, dy       : grid spacing in x and y
%
% Outputs:
%   xGridIn      : x-coordinates of grid points inside polygon
%   yGridIn      : y-coordinates of grid points inside polygon
%   ptsIn        : Nx2 array of [x y] points inside polygon
%
% Example:
%   xPoly = [0 4 5 3 1];
%   yPoly = [0 1 4 5 3];
%   [xg, yg, pts] = gridPointsInsidePolygon(xPoly, yPoly, 0.25, 0.25);

    % Make sure inputs are column vectors
    xPoly = xPoly(:);
    yPoly = yPoly(:);

    if length(xPoly) ~= length(yPoly)
        error('xPoly and yPoly must have the same length.');
    end

    if nargin < 4
        dy = dx; % same spacing in both directions if dy not given
    end

    % Close polygon if needed
    if xPoly(1) ~= xPoly(end) || yPoly(1) ~= yPoly(end)
        xPoly = [xPoly; xPoly(1)];
        yPoly = [yPoly; yPoly(1)];
    end

    % Bounding box
    xmin = min(xPoly);
    xmax = max(xPoly);
    ymin = min(yPoly);
    ymax = max(yPoly);

    % Create full grid over bounding box
    xVec = xmin:dx:xmax;
    yVec = ymin:dy:ymax;
    [X, Y] = meshgrid(xVec, yVec);

    % Keep only points inside or on boundary
    in = inpolygon(X, Y, xPoly, yPoly);

    xGridIn = X(in);
    yGridIn = Y(in);

    % Nx2 list of points
    ptsIn = [xGridIn, yGridIn];
end