Option Explicit

Dim shell, fso
Dim sourceFolder, destFolder
Dim count, deletedCount

Set shell = CreateObject("Shell.Application")
Set fso = CreateObject("Scripting.FileSystemObject")

count = 0
deletedCount = 0

sourceFolder = CreateObject("WScript.Shell").ExpandEnvironmentStrings( _
"%LOCALAPPDATA%\Packages\MicrosoftWindows.Client.CBS_cw5n1h2txyewy\LocalCache\Microsoft\IrisService")

If Not fso.FolderExists(sourceFolder) Then
    MsgBox "Dossier IrisService introuvable :" & vbCrLf & sourceFolder, vbCritical, "Erreur"
    WScript.Quit
End If

Set destFolder = shell.BrowseForFolder( _
    0, _
    "Choisissez le dossier où enregistrer les images Spotlight", _
    0)

If destFolder Is Nothing Then
    WScript.Quit
End If

ScanFolder sourceFolder, destFolder.Self.Path

MsgBox _
    count & " image(s) copiée(s)." & vbCrLf & _
    deletedCount & " image(s) 1x1 supprimée(s)." & vbCrLf & vbCrLf & _
    "Destination :" & vbCrLf & _
    destFolder.Self.Path, _
    vbInformation, _
    "Export Spotlight terminé"

Sub ScanFolder(folderPath, targetPath)

    Dim folder
    Dim file
    Dim subFolder
    Dim ext
    Dim targetFile

    Set folder = fso.GetFolder(folderPath)

    For Each file In folder.Files

        ext = LCase(fso.GetExtensionName(file.Name))

        If ext = "jpg" _
        Or ext = "jpeg" _
        Or ext = "png" _
        Or ext = "webp" Then

            ProcessImage file.Path, targetPath

        End If

    Next

    For Each subFolder In folder.SubFolders
        ScanFolder subFolder.Path, targetPath
    Next

End Sub

Sub ProcessImage(imagePath, targetPath)

    Dim img
    Dim width
    Dim height
    Dim targetFile

    On Error Resume Next

    Set img = CreateObject("WIA.ImageFile")
    img.LoadFile imagePath

    If Err.Number <> 0 Then
        Err.Clear
        Exit Sub
    End If

    width = img.Width
    height = img.Height

    On Error GoTo 0

    ' Supprime les fichiers 1x1
    If width = 1 And height = 1 Then

        On Error Resume Next
        fso.DeleteFile imagePath, True
        If Err.Number = 0 Then
            deletedCount = deletedCount + 1
        End If
        On Error GoTo 0

        Exit Sub
    End If

    ' Garde uniquement les images utiles
    If width >= 100 And height >= 100 Then

        targetFile = targetPath & "\" & fso.GetFileName(imagePath)

        On Error Resume Next
        fso.CopyFile imagePath, targetFile, True
        If Err.Number = 0 Then
            count = count + 1
        End If
        On Error GoTo 0

    End If

End Sub