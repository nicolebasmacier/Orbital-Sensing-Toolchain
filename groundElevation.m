function elev = groundElevation( pEF0, sv_rEF )

%{
Given a ground location pEF0 in ECEF and sv location in ECEF (sv_rEF 
calculate the elevation angle from the ground at coordinates 
Output is elev in deg, aka elevation angle
%}
decef = sv_rEF-pEF0;
elev = 90-acosd((decef./vecnorm(decef))'*(sv_rEF/norm(pEF0)));

end

