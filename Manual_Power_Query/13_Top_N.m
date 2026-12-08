let
    Source = fxReadSheet("Top N"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Top N", Int64.Type}
    }, "en-US")
in
    Typed
