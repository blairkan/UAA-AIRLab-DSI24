% triggerCheck_0_exploratory.m
% -----------------------------
% Blair - Dec 2026
%
% Looking at DSI-24 triggers for ERP (Im Cl) and continuous auditory (ISCV)
% recordings.

clear; close all; clc

stimTable = table( ...
    {'Visual_ERP_Test_raw.edf'; 'Audio_Test_raw.edf'; '20261002_x_0001_raw.edf'}, ...
    {'ImClERP'; 'ISCV'; 'ImClERP'}, ...
    'VariableNames', {'Filename', 'Experiment'})

%         Filename             Experiment
% _________________________    __________
% 'Visual_ERP_Test_raw.edf'    'ImClERP'
% 'Audio_Test_raw.edf'         'ISCV'
% '20261002_x_0001_raw.edf'    'ImClERP'

%%%%%%%%%%%% Edit here %%%%%%%%%%%%
eUse = 3; % Specify row number to use from above table
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

disp(['Input file: ' stimTable.Filename{eUse} newline ...
    'Experiment: ' stimTable.Experiment{eUse}])

% Designate active trigger labels

% Read in the file
[X, h] = readedf(stimTable.Filename{eUse});

% Data size: 28 x t
    
%  Header fields
%      length: 7424
%     records: 161
%    duration: 2
%    channels: 28
% channelname: [28×16 char]
%  transducer: [28×80 char]
%    physdime: [28×8 char]
%     physmin: [28×1 double]
%     physmax: [28×1 double]
%     digimin: [28×1 double]
%     digimax: [28×1 double]
%     prefilt: [28×80 char]
%  samplerate: [28×1 double]

% Get acquisition sampling rate and nChannels
fs = h.samplerate;
nChannels = size(X, 1);

%%  Visualize data one channel at a time

% figure()
% for i = 1:nChannels
%     plot(X(i, :));
%     title(['Channel ' num2str(i) ' — ' h.channelname(i,:)]) 
%     pause
% end

%% Confirm row 27 is cleaned triggers
clc 

h.channelname(26,:); % 'Trigger'
h.channelname(27,:); % 'Event'

% 'Event' row appears to be just the first instance of consecutive numbered
% trigger events, with subsequent events set to zero. For example:
    %  Trigger  Event
    %  0     0
    %  0     0
    % 18    18
    % 18     0
    % 18     0
    % 18     0
    % 18     0
    % 18     0
    %  2     2 % Not sure what this is
    %  0     0
    %  0     0

% Confirm that row 27 is in fact row 26 with repeated trigger events
% omitted

x26 = X(26,:); % Row 26
x26diff = x26(2:end) - x26(1:end-1); % diff == 0 for repeated
x26fix = x26; % Will store our manually fixed version of row 26 here
x26diff = [-1 x26diff]; % Add element to start of diff to re-align elements
x26fix(x26diff == 0 & x26 > 0) = 0; % set repeated positive elements -> 0

% check
if isequal(x26fix, X(27,:)) 
    disp(':D Row 27 is the repeat-trigger corrected version of Row 26!')
else disp('D: Row 27 is not the repeat-trigger corrected version of Row 26'); end

