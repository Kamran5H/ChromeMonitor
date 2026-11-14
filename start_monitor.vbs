Set WshShell = CreateObject("WScript.Shell")
Set FSO = CreateObject("Scripting.FileSystemObject")

scriptPath = FSO.GetParentFolderName(WScript.ScriptFullName) & "\chrome_monitor.py"

' Auto-detect Python from PATH
pythonPath = ""
On Error Resume Next
Set oExec = WshShell.Exec("cmd /c where python")
pythonPath = Trim(oExec.StdOut.ReadLine())
On Error GoTo 0

' Fallback to user-local Python install location if detection fails
If pythonPath = "" Or InStr(pythonPath, "INFO:") > 0 Or InStr(pythonPath, "ERROR") > 0 Then
    Dim localAppData, pyBaseDir, subFolder
    localAppData = WshShell.ExpandEnvironmentStrings("%LOCALAPPDATA%")
    pyBaseDir = localAppData & "\Programs\Python"
    pythonPath = "python.exe"
    If FSO.FolderExists(pyBaseDir) Then
        For Each subFolder In FSO.GetFolder(pyBaseDir).SubFolders
            If FSO.FileExists(subFolder.Path & "\python.exe") Then
                pythonPath = subFolder.Path & "\python.exe"
            End If
        Next
    End If
End If

cmd = """" & pythonPath & """ """ & scriptPath & """"
WshShell.Run cmd, 0, false
