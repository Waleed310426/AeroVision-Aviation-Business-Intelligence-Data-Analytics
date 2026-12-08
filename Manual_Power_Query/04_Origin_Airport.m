let
    Source = fxReadSheet("Origin Airport"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Airport Code", type text},
        {"Airport", type text},
        {"City", type text},
        {"State", type text},
        {"State Name", type text},
        {"Country", type text},
        {"Latitude", type number},
        {"Longitude", type number}
    }, "en-US")
in
    Typed
