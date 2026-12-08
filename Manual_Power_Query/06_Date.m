let
    Source = fxReadSheet("Date"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Date", type date},
        {"Week", type text},
        {"Year", Int64.Type},
        {"Quarter", type text},
        {"Month No", Int64.Type},
        {"Month", type text},
        {"Month Start", type date},
        {"Week No", Int64.Type},
        {"Weekday No", Int64.Type},
        {"Weekday", type text},
        {"Day Type", type text}
    }, "en-US")
in
    Typed
