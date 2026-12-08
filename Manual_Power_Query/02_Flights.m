let
    Source = fxReadSheet("Flights"),
    Typed = Table.TransformColumnTypes(Source, {
        {"Flight Date", type date},
        {"Airline Code", type text},
        {"Flight Number", Int64.Type},
        {"Tail Number", type text},
        {"Origin", type text},
        {"Destination", type text},
        {"Sched Dep Time", Int64.Type},
        {"Dep Delay", Int64.Type},
        {"Taxi Out", Int64.Type},
        {"Taxi In", Int64.Type},
        {"Air Time", Int64.Type},
        {"Distance", Int64.Type},
        {"Arr Delay", Int64.Type},
        {"Diverted", Int64.Type},
        {"Cancelled", Int64.Type},
        {"Cancellation Code", type text},
        {"NAS Delay", Int64.Type},
        {"Security Delay", Int64.Type},
        {"Carrier Delay", Int64.Type},
        {"Late Aircraft Delay", Int64.Type},
        {"Weather Delay", Int64.Type},
        {"Dep Hour", Int64.Type},
        {"Route", type text}
    }, "en-US"),
    Status = Table.AddColumn(Typed, "Flight Status", each
        if [Cancelled] = 1 then "Cancelled"
        else if [Diverted] = 1 then "Diverted"
        else if [Arr Delay] = null then "Unknown"
        else if [Arr Delay] >= 15 then "Delayed"
        else "On-time", type text),
    ReasonKey = Table.AddColumn(Status, "Cancellation Reason Key", each
        if [Cancelled] = 0 and [Cancellation Code] = null then "N/A"
        else if [Cancellation Code] = null then "UNKNOWN"
        else [Cancellation Code], type text),
    MissingCause = Table.AddColumn(ReasonKey, "QA Missing Delay Cause", each
        [Flight Status] = "Delayed" and List.Contains({[Carrier Delay], [Late Aircraft Delay], [NAS Delay], [Weather Delay], [Security Delay]}, null), type logical),
    CauseMismatch = Table.AddColumn(MissingCause, "QA Delay Cause Mismatch", each
        if [Flight Status] <> "Delayed" then false else
        [Arr Delay] <> List.Sum(List.Transform({[Carrier Delay], [Late Aircraft Delay], [NAS Delay], [Weather Delay], [Security Delay]}, each if _ = null then 0 else _)), type logical)
in
    CauseMismatch
