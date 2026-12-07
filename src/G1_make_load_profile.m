function T = G1_make_load_profile(dailyKWh, yr)
%G1_MAKE_LOAD_PROFILE  Synthetic hourly load for a Malaysian university building

if nargin < 1, dailyKWh = 421.55; end
if nargin < 2, yr = 2023; end

% ---- ASSUMPTION 1: weekday shape, fraction of peak (hour 0 = 00:00)
wk = [.30 .30 .30 .30 .30 .30 .32 .50 .85 1.00 1.00 1.00 ...
      .90 1.00 1.00 1.00 1.00 .85 .60 .45 .40 .40 .34 .32];
% Weekend and public holiday: base load with a small daytime bump
we = [repmat(.30,1,9) repmat(.38,1,8) repmat(.30,1,7)];

% ---- ASSUMPTION 2: monthly cooling factor
mon = [.97 .98 1.02 1.05 1.05 1.02 1.00 1.00 .99 .99 .98 .97];

% ---- ASSUMPTION 3: public holidays 2023
hol = datetime({'2023-01-01','2023-01-22','2023-01-23','2023-01-24', ...
    '2023-04-22','2023-04-23','2023-04-24','2023-05-01','2023-05-04', ...
    '2023-06-05','2023-06-29','2023-07-19','2023-08-31','2023-09-16', ...
    '2023-09-28','2023-11-12','2023-11-13','2023-12-25'});
if yr ~= 2023
    warning('Holiday list is for 2023; update it for %d.', yr);
end

% ---- ASSUMPTION 4: semester breaks, daytime load at 70%
breaks = [datetime(2023,7,1)   datetime(2023,8,13);
          datetime(2023,12,11) datetime(2023,12,31)];
breakFactor = 0.70;
base = 0.30;

days = (datetime(yr,1,1):caldays(1):datetime(yr,12,31))';
raw  = zeros(numel(days)*24, 1);
for i = 1:numel(days)
    d = days(i);
    isWeekend = any(weekday(d) == [1 7]);          % 1 = Sunday, 7 = Saturday
    if isWeekend || any(d == hol)
        sh = we;
    else
        sh = wk;
        if any(d >= breaks(:,1) & d <= breaks(:,2))
            sh = base + (sh - base) * breakFactor;
        end
    end
    sh = sh * mon(month(d));
    raw((i-1)*24 + (1:24)) = sh;
end

% Scale so the yearly average equals dailyKWh
k = dailyKWh * numel(days) / sum(raw);
load_kW = raw * k;
Time = days(1) + hours(0:numel(raw)-1)';
T = timetable(Time, load_kW);
end
