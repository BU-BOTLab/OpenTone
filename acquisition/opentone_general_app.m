function opentone_general_app
% OPENTONE_GENERAL_APP  Record readings of the general-use OpenTone firmware.
%   Opens a window that connects to a device running the opentone firmware.
%   Each reading the device sends is shown and written, with the ITA that the
%   device computed, to opentone_readings_<date>.csv in the current folder,
%   together with the sample and site entered in the window and the white and
%   dark references stored in the device.

%% Settings
BAUD = 250000;
SD_FLAG_COUNTS = 4.0;   % counts; a reading with a larger SD is flagged, as on the device
MONITOR_LINES = 200;    % lines kept in the serial monitor

%% Log file
logFile = "opentone_readings_" + string(datetime('now', 'Format', 'yyyy_MM_dd')) + ".csv";
headers = {'Reading', 'Timestamp', 'Sample', 'Site', 'Red', 'Green', 'Blue', ...
           'SD_R', 'SD_G', 'SD_B', 'ITA', 'Category', 'Flagged', ...
           'White_R', 'White_G', 'White_B', 'Dark_R', 'Dark_G', 'Dark_B'};

% Continue the numbering of a log file that already exists.
if isfile(logFile)
    readingNo = lastReadingNumber(logFile);
else
    readingNo = 0;
    writetable(cell2table(cell(0, numel(headers)), 'VariableNames', headers), logFile);
end

%% Lines the device sends
readingPattern = "ADC_R=(-?[\d.]+),\s*ADC_G=(-?[\d.]+),\s*ADC_B=(-?[\d.]+)," + ...
                 "\s*SD_R=([\d.]+),\s*SD_G=([\d.]+),\s*SD_B=([\d.]+)," + ...
                 "\s*SCALE_R=[\d.]+,\s*SCALE_G=[\d.]+,\s*SCALE_B=[\d.]+," + ...
                 "\s*ITA=(-?[\d.]+|NA)";
refPattern = "^REF_(WHITE|DARK) R=(-?[\d.]+), G=(-?[\d.]+), B=(-?[\d.]+)";
noRefPattern = "^REF_(WHITE|DARK) not stored";

%% State
ser = [];
closing = false;
refs = nan(2, 3);                              % white and dark: R, G, B in counts
refText = repmat({'not received: switch the device on after connecting'}, 1, 2);
shown = cell(0, 11);                           % this session's readings, as in the table
lastWritten = 0;                               % reading that Delete last reading removes; 0 if none

%% Window
fig = uifigure('Name', 'OpenTone', 'Position', [100 100 1200 760]);
fig.CloseRequestFcn = @(~, ~) onClosing();
main = uigridlayout(fig, [1 2]);
main.ColumnWidth = {420, '1x'};

left = uigridlayout(main, [5 1]);
left.RowHeight = {'fit', 'fit', '1x', 'fit', 'fit'};
left.Padding = [0 0 0 0];

pConn = uipanel(left, 'Title', 'Connection');
gConn = uigridlayout(pConn, [3 3]);
gConn.ColumnWidth = {50, '1x', 90};
gConn.RowHeight = {24, 24, 22};
place(uilabel(gConn, 'Text', 'Port'), 1, 1);
ddPort = place(uidropdown(gConn, 'Items', {'(no ports found)'}), 1, 2);
place(uibutton(gConn, 'Text', 'Refresh', 'ButtonPushedFcn', @(~, ~) refreshPorts()), 1, 3);
place(uibutton(gConn, 'Text', 'Connect', 'ButtonPushedFcn', @(~, ~) onConnect()), 2, [1 2]);
place(uibutton(gConn, 'Text', 'Disconnect', 'ButtonPushedFcn', @(~, ~) onDisconnect()), 2, 3);
lblStatus = place(uilabel(gConn, 'Text', sprintf('Disconnected (%d baud)', BAUD), ...
                          'FontColor', [0.8 0 0]), 3, [1 3]);

pSample = uipanel(left, 'Title', 'Sample (saved with each reading as it arrives)');
gSample = uigridlayout(pSample, [2 2]);
gSample.ColumnWidth = {50, '1x'};
gSample.RowHeight = {24, 24};
place(uilabel(gSample, 'Text', 'Sample'), 1, 1);
efSample = place(uieditfield(gSample, 'text'), 1, 2);
place(uilabel(gSample, 'Text', 'Site'), 2, 1);
efSite = place(uieditfield(gSample, 'text'), 2, 2);

pLast = uipanel(left, 'Title', 'Latest reading');
gLast = uigridlayout(pLast, [5 1]);
gLast.RowHeight = {64, 28, 22, 22, 22};
lblITA = uilabel(gLast, 'Text', 'ITA --', 'FontSize', 36, 'FontWeight', 'bold', ...
                 'HorizontalAlignment', 'center');
lblCat = uilabel(gLast, 'Text', '', 'FontSize', 18, 'HorizontalAlignment', 'center');
lblRGB = uilabel(gLast, 'Text', 'R --   G --   B --', 'HorizontalAlignment', 'center');
lblSD = uilabel(gLast, 'Text', 'Largest SD --', 'HorizontalAlignment', 'center');
lblTime = uilabel(gLast, 'Text', '', 'HorizontalAlignment', 'center');

pRef = uipanel(left, 'Title', 'References stored in the device');
gRef = uigridlayout(pRef, [2 2]);
gRef.ColumnWidth = {50, '1x'};
gRef.RowHeight = {22, 22};
place(uilabel(gRef, 'Text', 'White'), 1, 1);
lblWhite = place(uilabel(gRef, 'Text', ''), 1, 2);
place(uilabel(gRef, 'Text', 'Dark'), 2, 1);
lblDark = place(uilabel(gRef, 'Text', ''), 2, 2);

btnDelete = uibutton(left, 'Text', 'Delete last reading', 'Enable', 'off', ...
                     'ButtonPushedFcn', @(~, ~) onDeleteLast());

right = uigridlayout(main, [2 1]);
right.RowHeight = {'2x', '1x'};
right.Padding = [0 0 0 0];
tbl = uitable(right, 'Data', shown, 'ColumnName', {'Reading', 'Time', 'Sample', 'Site', ...
              'Red', 'Green', 'Blue', 'Largest SD', 'ITA', 'Category', 'Flagged'});
monitor = uitextarea(right, 'Editable', 'off', 'Value', {''});

refreshPorts();
showRefs();

%% Serial connection

    function refreshPorts
        ports = serialportlist("available");
        if isempty(ports)
            ddPort.Items = {'(no ports found)'};
        else
            ddPort.Items = cellstr(ports);
        end
    end

    function onConnect
        closeSerial();
        try
            ser = serialport(ddPort.Value, BAUD);
            configureTerminator(ser, "LF");
            configureCallback(ser, "terminator", @onSerialData);
            lblStatus.Text = sprintf('Connected (%s)', ddPort.Value);
            lblStatus.FontColor = [0 0.6 0];
        catch ME
            uialert(fig, ME.message, 'Connection error');
        end
    end

    function onDisconnect
        closeSerial();
        lblStatus.Text = sprintf('Disconnected (%d baud)', BAUD);
        lblStatus.FontColor = [0.8 0 0];
    end

    function closeSerial
        if ~isempty(ser) && isvalid(ser)
            configureCallback(ser, "off");
            delete(ser);
        end
        ser = [];
    end

%% Lines from the device

    function onSerialData(src, ~)
        if closing, return; end
        try
            handleLine(char(strtrim(readline(src))));
        catch ME
            disp("Serial error: " + ME.message);
        end
    end

    function handleLine(raw)
        received = [monitor.Value(:); {raw}];
        received(cellfun(@isempty, received)) = [];
        monitor.Value = received(max(1, end - MONITOR_LINES + 1):end);
        scroll(monitor, 'bottom');

        if startsWith(raw, 'OPENTONE_STUDY')
            lblStatus.Text = 'This is the study firmware: use opentone_app.';
            lblStatus.FontColor = [0.8 0 0];
        elseif startsWith(raw, 'OPENTONE_')
            % The device has started and sends its references next.
            refs(:) = NaN;
            refText = {'not received', 'not received'};
            showRefs();
        end

        tk = regexp(raw, refPattern, 'tokens', 'once');
        if ~isempty(tk)
            k = 1 + strcmp(tk{1}, 'DARK');
            refs(k, :) = str2double(tk(2:4));
            refText{k} = sprintf('R %.2f   G %.2f   B %.2f', refs(k, :));
            showRefs();
            return
        end
        tk = regexp(raw, noRefPattern, 'tokens', 'once');
        if ~isempty(tk)
            k = 1 + strcmp(tk{1}, 'DARK');
            refs(k, :) = NaN;
            refText{k} = 'not stored in the device';
            showRefs();
            return
        end

        tk = regexp(raw, readingPattern, 'tokens', 'once');
        if ~isempty(tk)
            handleReading(str2double(tk(1:6)), str2double(tk{7}));
        end
    end

    function handleReading(v, ita)
        sdMax = max(v(4:6));
        flagged = sdMax > SD_FLAG_COUNTS;
        category = itaCategory(ita);
        readingNo = readingNo + 1;
        stamp = char(string(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
        row = [{readingNo, stamp, char(efSample.Value), char(efSite.Value)}, num2cell(v), ...
               {ita, category, double(flagged)}, num2cell(refs(1, :)), num2cell(refs(2, :))];
        writetable(cell2table(row, 'VariableNames', headers), logFile, ...
                   'WriteMode', 'append', 'WriteVariableNames', false, 'QuoteStrings', true);
        lastWritten = readingNo;
        btnDelete.Enable = 'on';

        shown(end + 1, :) = {readingNo, stamp(12:end), row{3}, row{4}, sprintf('%.1f', v(1)), ...
                             sprintf('%.1f', v(2)), sprintf('%.1f', v(3)), sprintf('%.2f', sdMax), ...
                             itaText(ita), category, yesNo(flagged)};
        tbl.Data = shown;
        scroll(tbl, 'bottom');

        lblITA.Text = ['ITA ' itaText(ita)];
        if isnan(ita)
            lblCat.Text = 'No ITA: a reference is missing in the device';
        else
            lblCat.Text = category;
        end
        lblRGB.Text = sprintf('R %.1f   G %.1f   B %.1f', v(1:3));
        if flagged
            lblSD.Text = sprintf('Largest SD %.2f, above %g counts: retake', sdMax, SD_FLAG_COUNTS);
            lblSD.FontColor = [0.8 0 0];
        else
            lblSD.Text = sprintf('Largest SD %.2f', sdMax);
            lblSD.FontColor = [0 0 0];
        end
        lblTime.Text = sprintf('Reading %d at %s', readingNo, stamp(12:end));
    end

    function showRefs
        lblWhite.Text = refText{1};
        lblDark.Text = refText{2};
    end

%% Deleting the last reading

    function onDeleteLast
        if lastWritten == 0, return; end
        content = string(fileread(logFile));
        eol = "\n";
        if contains(content, sprintf('\r\n')), eol = "\r\n"; end
        fileLines = splitlines(content);
        fileLines(strtrim(fileLines) == "") = [];
        if numel(fileLines) > 1 && startsWith(fileLines(end), lastWritten + ",")
            fid = fopen(logFile, 'w');
            fprintf(fid, "%s" + eol, fileLines(1:end - 1));
            fclose(fid);
            shown(end, :) = [];
            tbl.Data = shown;
            readingNo = readingNo - 1;
            lblTime.Text = sprintf('Reading %d deleted', lastWritten);
        end
        lastWritten = 0;
        btnDelete.Enable = 'off';
    end

%% Closing the window

    function onClosing
        closing = true;
        closeSerial();
        delete(fig);
    end

end

%% Utilities

function c = place(c, row, column)
c.Layout.Row = row;
c.Layout.Column = column;
end

function c = itaCategory(ita)
% The categories of calibration/README.md
if isnan(ita),     c = '';
elseif ita > 55,   c = 'Very light';
elseif ita > 41,   c = 'Light';
elseif ita > 28,   c = 'Intermediate';
elseif ita > 10,   c = 'Tan';
elseif ita > -30,  c = 'Brown';
else,              c = 'Dark';
end
end

function t = itaText(ita)
if isnan(ita), t = 'NA'; else, t = sprintf('%.2f', ita); end
end

function t = yesNo(flag)
if flag, t = 'yes'; else, t = ''; end
end

function n = lastReadingNumber(file)
fileLines = splitlines(string(fileread(file)));
fileLines(strtrim(fileLines) == "") = [];
n = 0;
if numel(fileLines) > 1
    n = str2double(extractBefore(fileLines(end) + ",", ","));
    if isnan(n), n = 0; end
end
end
