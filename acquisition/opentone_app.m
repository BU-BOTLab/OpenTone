function opentone_app
% OPENTONE_APP  Record OpenTone readings from the serial port.
%   Opens a window that connects to the device and shows each reading.
%   Saved readings go to colorimeter_log_<date>.csv in the current folder.
%   The Calibrate button records a white and a dark reference reading in
%   colorimeter_refs_<date>.csv.

%% Settings
QC_SD_THRESHOLD = 4.0;   % counts; a reading with a larger SD is flagged

%% Log files
sessionID = char(string(datetime('now','Format','yyyyMMdd_HHmmss')));
logFile   = "colorimeter_log_" + ...
            string(datetime('now','Format','yyyy_MM_dd')) + ".csv";
refFile   = "colorimeter_refs_" + ...
            string(datetime('now','Format','yyyy_MM_dd')) + ".csv";

headers = {'SessionID','MeasurementID','Participant','BodySite','Rep', ...
           'Red','Green','Blue','SD_R','SD_G','SD_B', ...
           'Scale_R','Scale_G','Scale_B','ITA','Timestamp'};

refHeaders = {'SessionID','RefID','RefType','Red','Green','Blue', ...
              'SD_R','SD_G','SD_B','Scale_R','Scale_G','Scale_B','Timestamp'};

% Continue the numbering of a log file that already exists.
measurementID = 0;
if isfile(logFile)
    fid = fopen(logFile, 'r');
    if fid ~= -1
        nLines = 0;
        while ~feof(fid), fgetl(fid); nLines = nLines + 1; end
        fclose(fid);
        measurementID = max(0, nLines - 1);
    end
else
    writetable(cell2table(cell(0, numel(headers)), ...
               'VariableNames', headers), logFile);
end

refID = 0;
if isfile(refFile)
    fid = fopen(refFile, 'r');
    if fid ~= -1
        nLines = 0;
        while ~feof(fid), fgetl(fid); nLines = nLines + 1; end
        fclose(fid);
        refID = max(0, nLines - 1);
    end
else
    writetable(cell2table(cell(0, numel(refHeaders)), ...
               'VariableNames', refHeaders), refFile);
end

%% Body sites
bodySites = { ...
    'Dorsal Wrist', ...
    'Volar Wrist', ...
    'Dorsal Forearm', ...
    'Volar Forearm', ...
    'Dorsal Hand', ...
    'Finger Tip', ...
    'Finger Dorsal', ...
    'Forehead', ...
    'Sole of Foot'};

REPS_PER_SITE = 3;
HISTORY_MAX   = 10;

%% Pattern of a reading line
pattern = "ADC_R=([\d.]+),\s*ADC_G=([\d.]+),\s*ADC_B=([\d.]+)," + ...
          "\s*SD_R=([\d.]+),\s*SD_G=([\d.]+),\s*SD_B=([\d.]+)," + ...
          "\s*SCALE_R=([\d.]+),\s*SCALE_G=([\d.]+),\s*SCALE_B=([\d.]+)," + ...
          "\s*ITA=([-]?[\d.]+|NA)";

%% Window
fig  = uifigure('Name','OpenTone', ...
                'Position',[100 100 1400 900]);
main = uigridlayout(fig, [1 2]);
main.ColumnWidth = {'1x','1.3x'};

%% Left panel: references and history
leftPanel = uipanel(main, 'Title','Measurement History');
leftGrid  = uigridlayout(leftPanel, [2 1]);
leftGrid.RowHeight = {90, '1x'};
leftGrid.Padding = [5 5 5 5];

calStatusPanel = uipanel(leftGrid, 'Title','Current References');
calStatusGrid = uigridlayout(calStatusPanel, [2 1]);
calStatusGrid.Padding = [5 2 5 2];
calStatusGrid.RowSpacing = 1;

lblWhiteRef = uilabel(calStatusGrid, 'Text','White: not set', ...
    'FontName','Consolas', 'FontSize',11, 'FontColor',[0.5 0.5 0.5]);
lblDarkRef  = uilabel(calStatusGrid, 'Text','Dark:  not set', ...
    'FontName','Consolas', 'FontSize',11, 'FontColor',[0.5 0.5 0.5]);

historyTable = uitable(leftGrid);
historyTable.ColumnName  = {'#','Site','Rep','R','G','B','SDmax','Time'};
historyTable.ColumnWidth = {35, 'auto', 35, 50, 50, 50, 55, 65};
historyTable.RowStriping = 'on';
historyTable.FontSize    = 13;
historyTable.FontName    = 'Consolas';
historyTable.Data        = {};

%% Right panel
right = uigridlayout(main, [4 1]);
right.RowHeight = {105, 105, 185, '1x'};

%% Controls
controls = uigridlayout(right, [3 6]);
controls.RowHeight     = {28, 28, 28};
controls.ColumnWidth   = {80, 130, 55, 150, 120, '1x'};
controls.Padding       = [10 10 5 5];
controls.RowSpacing    = 6;
controls.ColumnSpacing = 10;

lblPort = uilabel(controls, 'Text','Port:', 'HorizontalAlignment','right');
lblPort.Layout.Row = 1; lblPort.Layout.Column = 1;

ddPort = uidropdown(controls, 'Items',{'(scanning...)'});
ddPort.Layout.Row = 1; ddPort.Layout.Column = 2;

lblBaud = uilabel(controls, 'Text','Baud:', 'HorizontalAlignment','right');
lblBaud.Layout.Row = 1; lblBaud.Layout.Column = 3;

ddBaud = uidropdown(controls, 'Items',{'250000','9600'}, 'Value','250000');
ddBaud.Layout.Row = 1; ddBaud.Layout.Column = 4;

btnConnect = uibutton(controls, 'push', 'Text','Connect');
btnConnect.Layout.Row = 1; btnConnect.Layout.Column = 5;

btnRefresh = uibutton(controls, 'push', 'Text','Refresh Ports');
btnRefresh.Layout.Row = 1; btnRefresh.Layout.Column = 6;

lblPartLabel = uilabel(controls, 'Text','Participant:', 'HorizontalAlignment','right');
lblPartLabel.Layout.Row = 2; lblPartLabel.Layout.Column = 1;

efParticipant = uieditfield(controls, 'text');
efParticipant.Layout.Row = 2; efParticipant.Layout.Column = 2;

lblSiteLabel = uilabel(controls, 'Text','Site:', 'HorizontalAlignment','right');
lblSiteLabel.Layout.Row = 2; lblSiteLabel.Layout.Column = 3;

ddBodySite = uidropdown(controls, 'Items',bodySites, 'Value',bodySites{1});
ddBodySite.Layout.Row = 2; ddBodySite.Layout.Column = 4;

lblRep = uilabel(controls, 'Text','Rep: 1/3', ...
    'FontWeight','bold', 'FontSize',13);
lblRep.Layout.Row = 2; lblRep.Layout.Column = 5;

lblStatus = uilabel(controls, 'Text','Disconnected', ...
    'FontWeight','bold', 'FontColor',[0.8 0 0]);
lblStatus.Layout.Row = 2; lblStatus.Layout.Column = 6;

btnLock = uibutton(controls, 'push', 'Text','Lock Participant', ...
    'FontSize',11, 'BackgroundColor',[0.85 0.85 0.85]);
btnLock.Layout.Row = 3; btnLock.Layout.Column = [1 2];

btnCalibrate = uibutton(controls, 'push', 'Text','Calibrate (White/Dark)', ...
    'FontSize',11, 'BackgroundColor',[0.7 0.85 1], 'FontWeight','bold');
btnCalibrate.Layout.Row = 3; btnCalibrate.Layout.Column = [3 4];

btnUndo = uibutton(controls, 'push', 'Text','Undo Last Save', ...
    'FontSize',11, 'BackgroundColor',[1 0.85 0.6], 'Enable','off');
btnUndo.Layout.Row = 3; btnUndo.Layout.Column = 5;

lblProgress = uilabel(controls, 'Text','Progress: 0 / 0', 'FontSize',12);
lblProgress.Layout.Row = 3; lblProgress.Layout.Column = 6;

%% Serial monitor
serialPanel = uipanel(right, 'Title','Serial Monitor');
sGrid = uigridlayout(serialPanel, [1 2]);
sGrid.ColumnWidth = {'1x', 110};
sGrid.Padding = [5 5 5 5];

serialBox = uitextarea(sGrid, 'Editable','off', ...
    'FontName','Consolas', 'FontSize',10);
serialBox.Value = {'--- Waiting for serial data ---'};
serialBox.Layout.Column = 1;

btnDisconnect = uibutton(sGrid, 'push', 'Text','Disconnect');
btnDisconnect.Layout.Column = 2;

%% Reading waiting to be saved
reviewPanel = uipanel(right, 'Title','Pending Measurement');
rgrid = uigridlayout(reviewPanel, [3 6]);
rgrid.RowHeight     = {32, 38, 44};
rgrid.ColumnWidth   = {'1x','1x','1x','1x','1x','1x'};
rgrid.Padding       = [15 15 15 15];
rgrid.RowSpacing    = 10;
rgrid.ColumnSpacing = 12;

lblPendPart = uilabel(rgrid, 'Text','Participant: --', ...
    'FontWeight','bold', 'FontSize',12);
lblPendPart.Layout.Row = 1; lblPendPart.Layout.Column = [1 2];

lblPendSite = uilabel(rgrid, 'Text','Site: --', ...
    'FontWeight','bold', 'FontSize',12);
lblPendSite.Layout.Row = 1; lblPendSite.Layout.Column = [3 4];

lblPendITA = uilabel(rgrid, 'Text','ITA: pending cal', ...
    'FontWeight','bold', 'FontSize',14);
lblPendITA.Layout.Row = 1; lblPendITA.Layout.Column = [5 6];

lblPendRGB = uilabel(rgrid, 'Text','R: --  G: --  B: --', ...
    'FontWeight','bold', 'FontSize',14, 'FontColor',[0.1 0.1 0.7]);
lblPendRGB.Layout.Row = 2; lblPendRGB.Layout.Column = [1 3];

lblPendSD = uilabel(rgrid, 'Text','SD: --', ...
    'FontWeight','bold', 'FontSize',12);
lblPendSD.Layout.Row = 2; lblPendSD.Layout.Column = [4 5];

lblPendTime = uilabel(rgrid, 'Text','Time: --', ...
    'FontWeight','bold', 'FontSize',12);
lblPendTime.Layout.Row = 2; lblPendTime.Layout.Column = 6;

btnSave = uibutton(rgrid, 'push', 'Text','SAVE', ...
    'BackgroundColor',[0.5 0.92 0.5], 'FontWeight','bold', 'FontSize',14);
btnSave.Layout.Row = 3; btnSave.Layout.Column = [1 2];

btnRetake = uibutton(rgrid, 'push', 'Text','RETAKE', ...
    'FontWeight','bold', 'FontSize',13);
btnRetake.Layout.Row = 3; btnRetake.Layout.Column = [3 4];

btnDiscard = uibutton(rgrid, 'push', 'Text','DISCARD', ...
    'BackgroundColor',[1 0.5 0.5], 'FontWeight','bold', 'FontSize',13);
btnDiscard.Layout.Row = 3; btnDiscard.Layout.Column = [5 6];

%% Session log
logPanel = uipanel(right, 'Title','Session Log');
lGrid = uigridlayout(logPanel, [1 1]);
lGrid.Padding = [5 5 5 5];

sessionTable = uitable(lGrid);
sessionTable.ColumnName  = headers;
sessionTable.RowStriping = 'on';
sessionTable.FontSize    = 11;
sessionTable.Data        = {};

%% State
ser              = [];
closing          = false;
appMode          = 'measure';   % 'measure', 'cal_white' or 'cal_dark'
pendingRow       = {};
pendingSDmax     = 0;
sessionRows      = {};
historyData      = {};
currentParticipant = '';
currentRep       = 1;
participantSaves = 0;
participantLocked = false;
undoState        = [];

% Latest references: [R G B SD_R SD_G SD_B SCALE_R SCALE_G SCALE_B]
whiteRef = [];
darkRef  = [];

%% Callbacks
btnConnect.ButtonPushedFcn    = @(~,~) onConnect();
btnDisconnect.ButtonPushedFcn = @(~,~) onDisconnect();
btnRefresh.ButtonPushedFcn    = @(~,~) refreshPorts();
btnSave.ButtonPushedFcn       = @(~,~) onSave();
btnRetake.ButtonPushedFcn     = @(~,~) onRetake();
btnDiscard.ButtonPushedFcn    = @(~,~) onDiscard();
btnLock.ButtonPushedFcn       = @(~,~) onToggleLock();
btnUndo.ButtonPushedFcn       = @(~,~) onUndo();
btnCalibrate.ButtonPushedFcn  = @(~,~) onCalibrate();
efParticipant.ValueChangedFcn = @(~,~) onParticipantChanged();
ddBodySite.ValueChangedFcn    = @(~,~) onSiteChanged();
fig.CloseRequestFcn           = @(~,~) onClosing();

updateProgress();
drawnow;
tStartup = timer('StartDelay',0.1, 'ExecutionMode','singleShot', ...
                 'TimerFcn', @(~,~) refreshPorts());
start(tStartup);

%% ITA

    function ita = computeITA(r, g, b) %#ok<INUSD>
        % ITA is not computed here; see calibration/opentone_ita.m.
        ita = NaN;
    end

%% Serial connection

    function refreshPorts
        try
            ports = serialportlist("available");
            if isempty(ports)
                ddPort.Items = {'(no ports found)'};
            else
                ddPort.Items = cellstr(ports);
            end
        catch
            ddPort.Items = {'(error scanning)'};
        end
    end

    function onConnect
        try
            port = ddPort.Value;
            baud = str2double(ddBaud.Value);
            ser = serialport(port, baud);
            configureTerminator(ser, "LF");
            configureCallback(ser, "terminator", @onSerialData);
            lblStatus.Text      = sprintf('Connected (%s)', port);
            lblStatus.FontColor = [0 0.6 0];
        catch ME
            uialert(fig, ME.message, 'Connection Error');
        end
    end

    function onDisconnect
        closeSerial();
        lblStatus.Text      = 'Disconnected';
        lblStatus.FontColor = [0.8 0 0];
    end

    function closeSerial
        try
            if ~isempty(ser) && isvalid(ser)
                configureCallback(ser, "off");
                pause(0.1);
                delete(ser);
            end
        catch
        end
        ser = [];
    end

%% Serial data

    function onSerialData(src, ~)
        if closing, return; end
        try
            raw = char(strtrim(readline(src)));

            lines = serialBox.Value;
            lines = [lines; {raw}];
            if numel(lines) > 200, lines = lines(end-199:end); end
            serialBox.Value = lines;
            drawnow limitrate;
            scroll(serialBox, 'bottom');

            tokens = regexp(raw, pattern, 'tokens');
            if isempty(tokens), return; end
            tk = tokens{1};
            vals = [str2double(tk{1}), str2double(tk{2}), str2double(tk{3}), ...
                    str2double(tk{4}), str2double(tk{5}), str2double(tk{6}), ...
                    str2double(tk{7}), str2double(tk{8}), str2double(tk{9})];

            % A reading is a measurement or a reference, depending on the mode.
            switch appMode
                case 'measure'
                    handleMeasurement(vals);
                case 'cal_white'
                    handleCalCapture(vals, 'white');
                case 'cal_dark'
                    handleCalCapture(vals, 'dark');
            end
        catch ME
            disp("Serial callback error: " + ME.message);
        end
    end

    function handleMeasurement(vals)
        adcR = vals(1); adcG = vals(2); adcB = vals(3);
        sdR  = vals(4); sdG  = vals(5); sdB  = vals(6);
        scR  = vals(7); scG  = vals(8); scB  = vals(9);

        ita = computeITA(adcR, adcG, adcB);
        sdMax = max([sdR, sdG, sdB]);

        part = strtrim(char(efParticipant.Value));
        if isempty(part), part = 'Unknown'; end
        site = char(ddBodySite.Value);
        ts   = char(string(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

        checkParticipant(part);

        pendingRow = {sessionID, '--', part, site, currentRep, ...
                      adcR, adcG, adcB, sdR, sdG, sdB, ...
                      scR, scG, scB, ita, ts};
        pendingSDmax = sdMax;

        lblPendPart.Text  = "Participant: " + string(part);
        lblPendSite.Text  = sprintf('Site: %s  (Rep %d/%d)', ...
                                    site, currentRep, REPS_PER_SITE);
        if isnan(ita)
            lblPendITA.Text = 'ITA: pending cal';
        else
            lblPendITA.Text = sprintf('ITA: %.2f', ita);
        end
        lblPendRGB.Text   = sprintf('R: %.1f   G: %.1f   B: %.1f', ...
                                    adcR, adcG, adcB);

        if sdMax > QC_SD_THRESHOLD
            lblPendSD.Text      = sprintf('SD: %.2f  HIGH - retake?', sdMax);
            lblPendSD.FontColor = [0.8 0 0];
            beep2();
        else
            lblPendSD.Text      = sprintf('SD: %.2f  ok', sdMax);
            lblPendSD.FontColor = [0 0.55 0];
        end

        lblPendTime.Text  = "Time: " + ...
            string(datetime('now','Format','HH:mm:ss'));
    end

    function beep2
        try, beep; catch, end
    end

%% White and dark references

    function onCalibrate
        if isempty(ser) || ~isvalid(ser)
            uialert(fig, 'Connect to the device first.', 'Not connected');
            return;
        end
        % white first, then dark
        appMode = 'cal_white';
        updateReviewForCal();
    end

    function updateReviewForCal
        switch appMode
            case 'cal_white'
                reviewPanel.Title = 'CALIBRATION - White Reference';
                lblPendPart.Text  = 'Place WHITE reference (PTFE),';
                lblPendSite.Text  = 'then press the device button.';
                lblPendITA.Text   = 'Step 1 of 2';
                lblPendRGB.Text   = 'Waiting for white reading...';
                lblPendSD.Text    = '';
                lblPendTime.Text  = '';
                btnSave.Text      = 'CANCEL CAL';
                btnSave.BackgroundColor = [1 0.8 0.4];
                btnRetake.Enable  = 'off';
                btnDiscard.Enable = 'off';
            case 'cal_dark'
                reviewPanel.Title = 'CALIBRATION - Dark Reference';
                lblPendPart.Text  = 'Place DARK reference,';
                lblPendSite.Text  = 'then press the device button.';
                lblPendITA.Text   = 'Step 2 of 2';
                lblPendRGB.Text   = 'Waiting for dark reading...';
                lblPendSD.Text    = '';
                lblPendTime.Text  = '';
        end
    end

    function handleCalCapture(vals, refType)
        refID = refID + 1;
        ts = char(string(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

        refRow = [{sessionID, refID, refType}, num2cell(vals(:)'), {ts}];
        writetable(cell2table(refRow, 'VariableNames', refHeaders), ...
                   refFile, 'WriteMode','append', 'WriteVariableNames',false);

        if strcmp(refType, 'white')
            whiteRef = vals;
            lblWhiteRef.Text = sprintf('White: R%.0f G%.0f B%.0f  %s', ...
                vals(1), vals(2), vals(3), datestr(now,'HH:MM'));
            lblWhiteRef.FontColor = [0 0.5 0];
            appMode = 'cal_dark';
            updateReviewForCal();
        else
            darkRef = vals;
            lblDarkRef.Text = sprintf('Dark:  R%.0f G%.0f B%.0f  %s', ...
                vals(1), vals(2), vals(3), datestr(now,'HH:MM'));
            lblDarkRef.FontColor = [0 0.5 0];
            finishCal();
        end
    end

    function finishCal
        appMode = 'measure';
        reviewPanel.Title = 'Pending Measurement';
        btnSave.Text      = 'SAVE';
        btnSave.BackgroundColor = [0.5 0.92 0.5];
        btnRetake.Enable  = 'on';
        btnDiscard.Enable = 'on';
        clearReview();
        lblPendITA.Text = 'Calibration saved';
    end

%% Participant and site

    function checkParticipant(name)
        if ~strcmp(currentParticipant, name)
            currentParticipant = name;
            currentRep         = 1;
            participantSaves   = 0;
            historyData        = {};
            historyTable.Data  = {};
            ddBodySite.Value   = bodySites{1};
            updateRepLabel();
            updateProgress();
        end
    end

    function onParticipantChanged
        newPart = strtrim(char(efParticipant.Value));
        if ~isempty(newPart)
            checkParticipant(newPart);
        end
    end

    function onSiteChanged
        currentRep = 1;
        updateRepLabel();
    end

    function updateRepLabel
        lblRep.Text = sprintf('Rep: %d/%d', currentRep, REPS_PER_SITE);
    end

    function updateProgress
        total = numel(bodySites) * REPS_PER_SITE;
        if participantSaves >= total
            lblProgress.Text      = sprintf('Progress: %d/%d  COMPLETE', ...
                                            participantSaves, total);
            lblProgress.FontColor = [0 0.7 0];
        else
            lblProgress.Text      = sprintf('Progress: %d/%d', ...
                                            participantSaves, total);
            lblProgress.FontColor = [0 0 0];
        end
    end

%% Save, retake, discard, undo

    function onSave
        % While references are being taken, this button cancels.
        if ~strcmp(appMode, 'measure')
            finishCal();
            lblPendITA.Text = 'Calibration cancelled';
            return;
        end

        if isempty(pendingRow), return; end

        undoState = struct( ...
            'measurementID', measurementID, ...
            'currentRep',    currentRep, ...
            'bodySiteValue', char(ddBodySite.Value), ...
            'participantSaves', participantSaves, ...
            'sessionRows',   {sessionRows}, ...
            'historyData',   {historyData});

        measurementID  = measurementID + 1;
        pendingRow{2}  = measurementID;

        writetable(cell2table(pendingRow, 'VariableNames', headers), ...
                   logFile, 'WriteMode','append', ...
                   'WriteVariableNames',false);

        safeRow = cellfun(@toStr, pendingRow, 'UniformOutput',false);
        sessionRows(end+1,:) = safeRow;
        sessionTable.Data = sessionRows;
        scroll(sessionTable, 'bottom');

        histEntry = { ...
            num2str(measurementID), ...
            char(ddBodySite.Value), ...
            num2str(currentRep), ...
            sprintf('%.1f', pendingRow{6}), ...
            sprintf('%.1f', pendingRow{7}), ...
            sprintf('%.1f', pendingRow{8}), ...
            sprintf('%.2f', pendingSDmax), ...
            char(string(datetime('now','Format','HH:mm:ss')))};
        historyData(end+1,:) = histEntry;
        if size(historyData,1) > HISTORY_MAX
            historyData = historyData(end-HISTORY_MAX+1:end, :);
        end
        historyTable.Data = historyData;
        scroll(historyTable, 'bottom');

        participantSaves = participantSaves + 1;
        advanceRepAndSite();

        pendingRow = {};
        clearReview();
        updateProgress();

        btnUndo.Enable = 'on';
    end

    function advanceRepAndSite
        if currentRep < REPS_PER_SITE
            currentRep = currentRep + 1;
        else
            currentRep = 1;
            idx = find(strcmp(bodySites, ddBodySite.Value), 1);
            if ~isempty(idx) && idx < numel(bodySites)
                ddBodySite.Value = bodySites{idx + 1};
            end
        end
        updateRepLabel();
    end

    function onRetake
        if ~strcmp(appMode, 'measure'), return; end
        pendingRow = {};
        clearReview();
    end

    function onDiscard
        if ~strcmp(appMode, 'measure'), return; end
        pendingRow = {};
        clearReview();
    end

    function onUndo
        if isempty(undoState), return; end

        try
            allText = fileread(logFile);
            lines = strsplit(allText, newline);
            while ~isempty(lines) && isempty(strtrim(lines{end}))
                lines(end) = [];
            end
            if numel(lines) > 1
                lines(end) = [];
                fid = fopen(logFile, 'w');
                if fid ~= -1
                    fprintf(fid, '%s\n', lines{:});
                    fclose(fid);
                end
            end
        catch ME
            disp("Undo CSV error: " + ME.message);
        end

        measurementID    = undoState.measurementID;
        currentRep       = undoState.currentRep;
        participantSaves = undoState.participantSaves;
        sessionRows      = undoState.sessionRows;
        historyData      = undoState.historyData;
        ddBodySite.Value = undoState.bodySiteValue;

        sessionTable.Data = sessionRows;
        historyTable.Data = historyData;
        updateRepLabel();
        updateProgress();
        clearReview();

        undoState = [];
        btnUndo.Enable = 'off';
    end

    function onToggleLock
        if participantLocked
            participantLocked       = false;
            efParticipant.Editable  = true;
            efParticipant.BackgroundColor = [1 1 1];
            btnLock.Text            = 'Lock Participant';
            btnLock.BackgroundColor  = [0.85 0.85 0.85];
        else
            participantLocked       = true;
            efParticipant.Editable  = false;
            efParticipant.BackgroundColor = [0.92 0.92 0.92];
            btnLock.Text            = 'Unlock';
            btnLock.BackgroundColor  = [0.6 0.85 1];
        end
    end

    function clearReview
        lblPendPart.Text  = 'Participant: --';
        lblPendSite.Text  = 'Site: --';
        lblPendITA.Text   = 'ITA: pending cal';
        lblPendRGB.Text   = 'R: --  G: --  B: --';
        lblPendSD.Text     = 'SD: --';
        lblPendSD.FontColor = [0 0 0];
        lblPendTime.Text  = 'Time: --';
    end

%% Closing the window

    function onClosing
        closing = true;
        closeSerial();
        try stop(tStartup); delete(tStartup); catch; end
        delete(fig);
    end

%% Utilities

    function out = toStr(x)
        if isnumeric(x)
            if isnan(x), out = 'NaN';
            else, out = num2str(x); end
        elseif isstring(x),  out = char(x);
        elseif ischar(x),    out = x;
        else,                out = '';
        end
    end

end
