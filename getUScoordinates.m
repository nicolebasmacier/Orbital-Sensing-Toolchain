
GT  = readgeotable("usastatehi.shp");
rows = GT.Name ~= "Alaska" & GT.Name ~= "Hawaii";
GT = GT(rows,:);
T = geotable2table(GT,["Lat","Lon"]); 
[lat,lon] = polyjoin(T.Lat,T.Lon);
lat(isnan(lat)) = [];
lon(isnan(lon)) = [];
plot(lon,lat,'.')
%%
s=0.8; %0 is convexhull
kbnd = boundary(lat,lon,s);
lonb = lon(kbnd);
latb = lat(kbnd);
hold on, plot(lonb,latb,'xr')

%% Create grid points
dx = 1;
dy = 1;
[xGridIn, yGridIn, ptsIn] = gridPointsInsidePolygon(latb, lonb, dx, dy);
hold on, plot(yGridIn,xGridIn,'xr')