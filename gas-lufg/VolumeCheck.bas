Attribute VB_Name = "VolumeCheck"
Option Explicit

' Gas Volume Check Tool
' Reads every row on the Readings sheet and writes a reason in column H
' when a reading needs a second look.

Sub FlagReadings()

    Dim ws As Worksheet, st As Worksheet
    Dim lastRow As Long, r As Long, flagged As Long
    Dim reason As String
    Dim meterAvg As Double

    Set ws = ThisWorkbook.Worksheets("Readings")
    Set st = ThisWorkbook.Worksheets("Settings")

    lastRow = ws.Cells(ws.Rows.Count, 1).End(xlUp).Row
    ws.Range("H2:H" & lastRow).ClearContents

    For r = 2 To lastRow

        reason = ""

        ' Rule 1: no volume was recorded
        If ws.Cells(r, 4).Value = "" Then
            reason = reason & "Missing volume. "

        ' Rule 2: a customer cannot use zero or negative gas on a normal day
        ElseIf ws.Cells(r, 4).Value <= 0 Then
            reason = reason & "Zero or negative volume. "

        ' Rule 3: the day is far above this meter's own average
        Else
            meterAvg = Application.WorksheetFunction.AverageIf( _
                ws.Range("B2:B" & lastRow), ws.Cells(r, 2).Value, _
                ws.Range("D2:D" & lastRow))
            If ws.Cells(r, 4).Value > meterAvg * st.Range("B9").Value Then
                reason = reason & "Spike. "
            End If
        End If

        ' Rule 4: pressure outside the normal range
        If ws.Cells(r, 5).Value < st.Range("B5").Value Or ws.Cells(r, 5).Value > st.Range("B6").Value Then
            reason = reason & "Pressure out of range. "
        End If

        ' Rule 5: temperature outside the normal range
        If ws.Cells(r, 6).Value < st.Range("B7").Value Or ws.Cells(r, 6).Value > st.Range("B8").Value Then
            reason = reason & "Temperature out of range. "
        End If

        If reason <> "" Then
            ws.Cells(r, 8).Value = Trim(reason)
            flagged = flagged + 1
        End If

    Next r

    MsgBox flagged & " readings flagged out of " & (lastRow - 1)

End Sub
