let
    Source = fxReadSheet("Metric"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Metric", type text},
        {"Metric No", Int64.Type}
    }, "en-US")
in
    Typed
