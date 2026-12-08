(sheetName as text) as table =>
let
    Source = Excel.Workbook(File.Contents(pWorkbookPath), null, true),
    Sheet = Source{[Item=sheetName, Kind="Sheet"]}[Data],
    Headers = Table.PromoteHeaders(Sheet, [PromoteAllScalars=true])
in
    Headers
