function s = myObjConstr_coverage(x,targetCoverage,minRevisits,maxTime)
    planes = x(1);
    sats   = x(2);

    [coverage,revisits,timeTaken] = coverageFcn(planes,sats);

    % Objective: minimize total satellites
    s.Fval = planes*sats;

    % Nonlinear inequalities must satisfy Ineq <= 0
    s.Ineq = [ ...
        targetCoverage - coverage;   % coverage >= targetCoverage
        minRevisits    - revisits;   % revisits >= minRevisits
        timeTaken      - maxTime     % timeTaken <= maxTime
    ];
end