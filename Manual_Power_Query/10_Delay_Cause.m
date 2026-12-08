let
    Source = fxReadSheet("Delay Cause"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Delay Cause", type text},
        {"Cause No", Int64.Type}
    }, "en-US")
in
    Typed
