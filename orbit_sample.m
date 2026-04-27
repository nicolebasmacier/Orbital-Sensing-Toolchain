clc;
clear;
close all;

% -----------------------------
% Input parameters
altitude = 1200;           % Altitude in km
inclination_deg = 30;     % Inclination in degrees
num_planes = 6;           % Number of orbital planes
sats_per_plane = 8;       % Number of satellites per plane
duration_hours = 2;      % Propagation time in hours
time_step_sec = 15;       % Time step for propagation (seconds)
% -----------------------------

% Define epoch for the orbit
epoch_datetime = datetime(2026, 11, 1, 0, 0, 0, 'TimeZone', 'UTC');
jd_epoch = juliandate(epoch_datetime);  % Julian date at epoch
% -----------------------------

% Constants
earth_radius_km = 6378.1;                    % Earth's radius in km
mu_earth = 398600;                           % Gravitational parameter (km^3/s^2)
semi_major_axis_km = earth_radius_km + altitude; % Semi-major axis in km
inclination_rad = deg2rad(inclination_deg);  % Inclination in radians
orbital_period_sec = 2 * pi * sqrt(semi_major_axis_km^3 / mu_earth); % Period in seconds
w_earth = 7.2921150e-5; % rad/sec

% Time vector for propagation
t_vec = 0:time_step_sec:duration_hours * 3600;
num_time_steps = length(t_vec);


% Iterate through planes and satellites
sv_idx = 1; %Space Vehicle (SV) index
xECI = {};
vECI = {};
xEF = {};
vEF = {};
lla = {};
for plane_idx = 0:num_planes-1
    RAAN_deg = 360 / num_planes * plane_idx; % RAAN spacing between planes
    RAAN_rad = deg2rad(RAAN_deg);

    for sat_idx = 0:sats_per_plane-1
        % True anomaly of each satellite in the plane
        true_anomaly_deg = 360 / sats_per_plane * sat_idx;
        true_anomaly_rad = deg2rad(true_anomaly_deg);
        
        % Initial orbital elements
        a = semi_major_axis_km;    % Semi-major axis (km)
        e = 0;                     % Eccentricity (circular orbit)
        inc = inclination_rad;       % Inclination (radians)
        RAAN = RAAN_rad;           % Right ascension of ascending node (radians)
        omega = 0;                 % Argument of perigee (radians)
        % theta = true_anomaly_rad;  % True anomaly (radians)

        M0 = true_anomaly_rad;     % Initial mean anomaly for circular orbit

        % Propagate orbit over time
        pos_eci = zeros(3,num_time_steps);
        pos_ecef = zeros(3,num_time_steps);
        for t_idx = 1:num_time_steps
            % Mean motion and mean anomaly
            n = sqrt(mu_earth / a^3);               % Mean motion (rad/s)
            % M = n * t_vec(t_idx);                   % Mean anomaly
            % theta = mod(true_anomaly_rad + M, 2*pi); % Updated true anomaly

            % Mean anomaly after t seconds
            M = mod(M0 + n * t_vec(t_idx), 2*pi);
            theta = M;

            % Position in orbital plane
            % start at perifocal reference frame (PQW)
            % P - towards periapsis, Q - orbit normal, W = P X Q
            p = a * (1- e^2); % semilatus rectum
            r = p / (1 + e * cos(theta));
            x_orb = r * cos(theta);
            y_orb = r * sin(theta);
            z_orb = 0;
            vx_orb = -sqrt(mu_earth/p)*sin(theta);
            vy_orb = sqrt(mu_earth/p)*(e + cos(theta));
            vz_orb = 0;

            % Rotation matrices using RAAN, inclination and argument of
            % perigee
            R3_W = [cos(-RAAN), sin(-RAAN), 0; -sin(-RAAN), cos(-RAAN), 0; 0, 0, 1]; % Rotation by RAAN
            R1_i = [1, 0, 0; 0, cos(-inc), sin(-inc); 0, -sin(-inc), cos(-inc)];            % Rotation by inclination
            R3_w = [cos(-omega), sin(-omega), 0; -sin(-omega), cos(-omega), 0; 0, 0, 1]; % Rotation by argument of perigee

            % Final rotation matrix
            R = R3_W * R1_i * R3_w;
            pos_eci(:,t_idx) = R * [x_orb; y_orb; z_orb];
            vel_eci(:,t_idx) = R * [vx_orb; vy_orb; vz_orb];

                        % --------------------------
            % Convert ECI to ECEF
            jd_current = jd_epoch + t_vec(t_idx) / 86400;  % Julian date at current time
            GST_deg = mod(280.46061837 + 360.98564736629 * (jd_current - 2451545.0), 360);
            GST_rad = deg2rad(GST_deg);

            % Rotation matrix for Earth's rotation (ECEF transformation)
            R_Earth = [cos(GST_rad), sin(GST_rad), 0; 
                       -sin(GST_rad), cos(GST_rad), 0; 
                       0, 0, 1];

            % Convert ECI to ECEF
            pos_ecef(:,t_idx) = R_Earth * pos_eci(:,t_idx);
            vel_ecef(:,t_idx) = R_Earth * vel_eci(:,t_idx) - cross([0;0;w_earth],pos_ecef(:,t_idx));

            
        end
        xECI{sv_idx} = pos_eci;
        vECI{sv_idx} = vel_eci;
        xEF{sv_idx} = pos_ecef;
        vEF{sv_idx} = vel_ecef;
        llatemp = ecef2lla(pos_ecef'*1e3);
        lla{sv_idx} = llatemp;
        coe{sv_idx} = [a,e,inc,rad2deg(RAAN),omega,M0];
        sv_idx = sv_idx +1;
    end
end

sv = struct('t',t_vec,'xECI',xECI,'vECI',vECI,'xEF',xEF,'vEF',vEF,'lla',lla,'coe',coe);

%% Visualize orbit
% sv number to visualize
svnum = 10;
fprintf('Orbital Parameters %f\n',sv(svnum).coe)
ax = axes(figure);
set(ax, 'NextPlot','add', 'Visible','off');
axis equal;
axis auto;
axis vis3d;
hold on; rotate3d on
Re = 6378.14; % equatorial radius (km)
[x, y, z] = ellipsoid(0, 0, 0, Re, Re, Re, 180);
h = surf(x, y, -z, 'FaceColor', 'none', 'EdgeColor', 0.5*[1 1 1]);
img = imread('blue_marble_fix.png');
set(h, 'FaceColor', 'texturemap', 'CData', img, 'FaceAlpha', 1, 'EdgeColor', 'none');
cameratoolbar

% plot ECEF coordinates for given SV
sv_pos = sv(svnum).xEF;
sv_vel = sv(svnum).vEF;
if mod(svnum,num_planes)
    dname = sprintf('SV %d Plane %d Orbit',rem(svnum,num_planes),ceil(svnum/num_planes));
else
    dname = sprintf('SV %d Plane %d Orbit',1,ceil(svnum/num_planes));
end
% dname
plot3(sv_pos(1,:),sv_pos(2,:),sv_pos(3,:),'-g','LineWidth',1,'displayname', dname)

% legend({'',dname})

%velocity index
vel_idx = 1;
quiver3(sv_pos(1,vel_idx),sv_pos(2,vel_idx),sv_pos(3,vel_idx),...
    sv_vel(1,vel_idx),sv_vel(2,vel_idx),sv_vel(3,vel_idx),150,'r','LineWidth',1.5,'MaxHeadSize',1);
legend({'',dname,'Velocity'})
%% 2D Plot
% Plot Earth with Lat and Lon
img = imread('blue_marble_fix.png');
% Figure in full screen
fig = figure('units','normalized','outerposition',[0 0 1 1]);
ax = axes(fig);
[xsiz,ysiz]=size(img);
plot(ax,0,0), hold on
axis(ax,[-180 180 -90 90])
x=linspace(-180,180,xsiz);
y=linspace(90,-90,ysiz);
image(ax,x,y,img);

axis equal, axis tight
ax.DataAspectRatio = [1 1 1];
ax.DataAspectRatioMode = "manual";
xlabel(ax,'Longitude (deg)')
ylabel(ax,'Latitude (deg)')

grid(ax,'on');
grid minor
set(ax,'GridColor','w','GridLineStyle','--','MinorGridColor','w','MinorGridLineStyle','--')
% set(ax,'LineWidth',1.5)
set(ax,'Layer','top')

sv_lla = sv(svnum).lla;
hold on
plot(sv_lla(:,2),sv_lla(:,1),'g.','LineWidth',2)

