let
    Source = fxReadSheet("Delay Threshold"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Threshold (min)", Int64.Type}
    }, "en-US")
in
    Typed
