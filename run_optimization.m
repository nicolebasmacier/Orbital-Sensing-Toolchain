lb = [1 1];       % lower bounds
ub = [20 60];     % example upper bounds
intcon = [1 2];   % both variables must be integers

targetCoverage = 0.95;
minRevisits = 3;
maxTime = 24;     % example units

objconstr = @(x) myObjConstr(x,targetCoverage,minRevisits,maxTime);

[xbest,fbest] = surrogateopt(objconstr,lb,ub,intcon);