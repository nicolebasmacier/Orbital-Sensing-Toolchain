
%{ Calculate SV access windows based on a region of interest (ROI)
%}




%% Setup main parameters
dT      = 1;
simn_length = 72*3600; % sec
numSVs
maxONA = 60; % calculate based on orbit altitude


%% Propagate and get ECEF trajectories

nT = %number of time data points

%% Define an ROI

%% Get ground elevation for ROI center to get a reference point to do search
el = zeros(numSVs,nT);
roi_ecef0 = %convert to ECEF [roi_lat0;roi_lon0;0]); %(km)
for j=1:nSV
    el(j,:) = grounElevation(roi_ecef0,sv(j).rEF); %(deg)
end

%% 
% 
%{ 
DO THE FOLLOWING
      For each sv orbit track, compute times when any part of ROI is visible
          - if any ROI boundary point is in SV FOR OR
          - if any SV FOR boundary point is in ROI polygon

      Divide ROI into N grid points
      For each sv orbit track, compute whether each grid point of ROI is
      visible over time
          - grid point of ROI is in SV FOR polygon

%}

%Initialize output arrays

roiVisible = zeros(nSV,nT);
[nLat,nLon] = size(lonROIGrid);
nROI = nLat*nLon;
roiPartsVisible = zeros(nROI,nT);

fprintf(1,'Computing ROI Visibility Window Times for %d SVs across %d time points...\n',numSVs,nT)
fprintf(1,'And computing ROI GRID Visibility Times for %d SVs and %d grid points across %d time points...\n',nSV,nROI,nT)



% May need to add a layer for constellation plane
for j=1:nSV
    x0EF = [sv(j).rEF;sv(j).vEF];
    sv(j).roiPartsVisible = zeros(nAOISP2,nT);
    % Only evaluate projected boxes if the SV is above the
    % horizon (w.r.t. to the ROI center) at this time as reference  

    for k=find(el(j,:)>0) % May need to check more points not just center
                
        [sv_latFOR,sv_lonFOR,~] = coneProjection(x0EF(:,k),maxONA*pi/180);

        svFOR(j).sv_latFOR = sv_latFOR;
        svFOR(j).sv_lonFOR = sv_lonFOR;

        % GENERAL ROI VISIBILTY
        % determine if intersection is true using intersect function
        if 1 %vis is true
            roiVisible(j,k)=1;
            
        end

        %  ROI GRID POINT VISIBILTY TO CALCULATE COVERAGE PERCENTAGE
        % Determine regions in ROI that were visibile using in inpolygon
        % function
        roiPartsVisible(:,k)=roiPartsVisible(:,k)+vis(:);

        sv(j).roiPartsVisible(:,k) = vis(:);
        
        
    end % k=find(el(j,:)>0)
end %j=1:nSV

fprintf(1,'DONE.\n');


%% Compute percent viewed vs time
roiVis = roiPartsVisible;
kft = zeros(1,nAOISP2);
for i=1:nROI
    index = find(roiVis(i,:)>0,1);
    if ~isempty(index)
        kft(i) = index;
        roiVis(i,kft(i):end)=1;
    end
end
percVis = sum(roiVis,1)/nROI*100;
if max(percVis)>=100
    visTime = sv(1).t(find(percVis>=100,1))/3600;
    fprintf(1,'%2.1f %% of the AOI visible in %2.1f hrs\n',max(percVis),visTime);
else
    visTime = sv(1).t(end)/3600;
    fprintf(1,'%2.1f %% of the AOI visible in %2.1f hrs\n',max(percVis),visTime);
end    
