function S = G1_read_pvgis(file, yr)
%G1_READ_PVGIS  Read a PVGIS 5.3 hourly CSV and convert it to Malaysian time

if nargin < 2, yr = 2023; end
lines = splitlines(fileread(file));
iHead = find(startsWith(lines, 'time,'), 1);
if isempty(iHead)
    error('No "time," header found. Is this the PVGIS hourly CSV?');
end
hdr  = strtrim(strsplit(lines{iHead}, ','));
rows = lines(iHead+1:end);
rows = rows(~cellfun(@isempty, regexp(rows, '^\d{8}:\d{4},', 'once')));

n = numel(rows);
vals = zeros(n, numel(hdr)-1);
for i = 1:n
    parts = strsplit(rows{i}, ',');
    vals(i,:) = str2double(parts(2:end));
end

col = @(name) find(strcmp(hdr(2:end), name), 1);
G  = vals(:, col('G(i)'));
Ta = vals(:, col('T2m'));
WS = vals(:, col('WS10m'));
iP = col('P');
if isempty(iP), P = nan(n,1); else, P = vals(:, iP); end

% PVGIS time stamps are UTC. Malaysia is UTC+8, so shift every series
% forward 8 hours. The first 8 local hours of 1 January wrap from the end
% of the year
shiftH = 8;
G = circshift(G, shiftH); Ta = circshift(Ta, shiftH);
WS = circshift(WS, shiftH); P = circshift(P, shiftH);

Time = datetime(yr,1,1) + hours(0:n-1)';
S = timetable(Time, P, G, Ta, WS, ...
    'VariableNames', {'P_1kWp_W','G_poa','T_air','WS'});
end
