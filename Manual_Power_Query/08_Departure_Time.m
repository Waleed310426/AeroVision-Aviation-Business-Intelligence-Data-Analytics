let
    Source = fxReadSheet("Departure Time"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Hour", Int64.Type},
        {"Hour Label", type text},
        {"Day Part No", Int64.Type},
        {"Day Part", type text}
    }, "en-US")
in
    Typed
