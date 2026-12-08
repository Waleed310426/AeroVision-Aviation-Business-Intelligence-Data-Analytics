let
    Source = fxReadSheet("Forecast Calendar"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Date", type date},
        {"Period", type text}
    }, "en-US")
in
    Typed
