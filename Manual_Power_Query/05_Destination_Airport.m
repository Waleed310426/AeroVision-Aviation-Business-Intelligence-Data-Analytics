let
    Source = fxReadSheet("Destination Airport"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Dest Airport Code", type text},
        {"Dest Airport", type text},
        {"Dest City", type text},
        {"Dest State", type text},
        {"Dest State Name", type text},
        {"Dest Country", type text},
        {"Dest Latitude", type number},
        {"Dest Longitude", type number}
    }, "en-US")
in
    Typed
