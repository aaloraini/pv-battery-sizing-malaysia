function [xBest, fBest, hist] = G1_pso(f, lb, ub, nP, nIt, seed)
%G1_PSO  Particle swarm optimisation with bounds (minimisation)

if nargin < 6, seed = 1; end
rng(seed);                                   % repeatable results
d = numel(lb);  lb = lb(:)';  ub = ub(:)';
w = 0.72;  c1 = 1.49;  c2 = 1.49;            % standard constriction values
x = lb + rand(nP, d) .* (ub - lb);
x(1,:) = lb;                                 % include the no-battery corner
v = zeros(nP, d);
fx = arrayfun(@(k) f(x(k,:)), (1:nP)');
pb = x;  pbF = fx;
[fBest, k] = min(fx);  xBest = x(k,:);
hist = zeros(nIt, 1);
for it = 1:nIt
    r1 = rand(nP, d);  r2 = rand(nP, d);
    v = w*v + c1*r1.*(pb - x) + c2*r2.*(xBest - x);
    v = max(min(v, 0.3*(ub-lb)), -0.3*(ub-lb));
    x = max(min(x + v, ub), lb);
    fx = arrayfun(@(k) f(x(k,:)), (1:nP)');
    better = fx < pbF;
    pb(better,:) = x(better,:);  pbF(better) = fx(better);
    [fm, k] = min(pbF);
    if fm < fBest, fBest = fm; xBest = pb(k,:); end
    hist(it) = fBest;
    fprintf('.');
end
fprintf('\n');
end
