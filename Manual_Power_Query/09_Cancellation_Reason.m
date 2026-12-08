let
    Source = fxReadSheet("Cancellation Reason"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Code", type text},
        {"Cancellation Reason", type text}
    }, "en-US"),
    Members = Table.InsertRows(Typed, Table.RowCount(Typed), {[Code="N/A", #"Cancellation Reason"="Not applicable"], [Code="UNKNOWN", #"Cancellation Reason"="Unknown"]})
in
    Members
