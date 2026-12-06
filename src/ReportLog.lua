ReportLog = {}

function ReportLog.Setup()
    ReportLog.CurrentSession = os.date("%d-%m-%Y %H%M%S")
    ReportLog.TargetFolder = "crash/"..ReportLog.CurrentSession.."/"
end

function ReportLog.Write(Name, Data)
    love.filesystem.createDirectory(ReportLog.TargetFolder)
    love.filesystem.write(ReportLog.TargetFolder..Name, Data)
end

function ReportLog.GetDir()
    return love.filesystem.getSaveDirectory().."/"..ReportLog.TargetFolder
end

function ReportLog.ReportError()
    ReportLog.Write("Crash.log", table.concat(PrintLogs, "\n"))
    print("Saved log, You can find the Crash.log at "..ReportLog.GetDir())
end

function ReportLog.ReportLatest()
    love.filesystem.write("Latest.log", table.concat(PrintLogs, "\n"))
    print("Saved log, You can find the Latest.log at "..love.filesystem.getSaveDirectory())
end

ReportLog.Setup()
return ReportLog