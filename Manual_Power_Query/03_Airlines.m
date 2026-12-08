let
    Source = fxReadSheet("Airlines"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Airline Code", type text},
        {"Airline Name", type text},
        {"Airline", type text},
        {"Carrier Type", type text}
    }, "en-US")
in
    Typed
