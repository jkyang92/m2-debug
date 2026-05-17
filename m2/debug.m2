-- Just enough code to talk via DAP
needsPackage "JSON"
needsPackage "Parsing"

readLSPHeaderLine = method();
readLSPHeaderLine File := (file) -> (
    line := "";
    while not atEndOfFile file do (
        currChar := getc file;
        if currChar == "\r" then (
            if atEndOfFile file then return line | currChar;
            nextChar := getc file;
            if nextChar == "\n" then return line;
            line |= (currChar | nextChar);
            )
        else line |= currChar
        );
    line
    )

readLSPHeaders = method();
readLSPHeaders File := (file) -> (
    headers := while true list (
        headerLine := readLSPHeaderLine file;
        if headerLine=="" then break;
        headerLine);
    hashTable apply(headers, h -> (
            firstColon := first first regex("[:]",h);
            --TODO this is supposed to be case insensitive
            headerName := substring(0,firstColon, h);
            headerValue := substring(firstColon+1, h);
            (headerName, replace("\\s+$","",replace("^\\s+","",headerValue)))
            ))
    )

listener = openListener("$localhost");
file = openInOut(listener);

makeResponse = (req,succ,body) -> (
    if req#"type" != "request" then error "makeResponse expects a request";
    if body =!= null then (
        hashTable {
            "type" => "response",
            "success" => true,
            "reqest_seq" => req#"seq",
            "command" => req#"command",
            "body" => body
        }
    )
    else (
        hashTable {
            "type" => "response",
            "success" => true,
            "reqest_seq" => req#"seq",
            "command" => req#"command",
        }
    )
)

makeEvent = (eventName, body) -> (
    if body =!= null then (
        hashTable {
            "type" => "event",
            "event" => eventName,
            "body" => body
        }
    )
    else (
        hashTable {
            "type" => "event",
            "event" => eventName
        }
    )
)

sendMessage = (msg) -> (
    content := toJSON msg;
    file << "Content-Length: " << length content << "\r\n";
    file << "\r\n";
    file << content;
    file << flush;

)


-- The structure of this block and the descriptions of each
-- field is taken from the specification 
capabilities = hashTable {
  --
  -- The debug adapter supports the `configurationDone` request.
  --
  "supportsConfigurationDoneRequest" => true,

  --
  -- The debug adapter supports function breakpoints.
  --
 "supportsFunctionBreakpoints" => false,

  --
  -- The debug adapter supports conditional breakpoints.
  --
 "supportsConditionalBreakpoints" => false,

  --
  -- The debug adapter supports breakpoints that break execution after a
  -- specified number of hits.
  --
 "supportsHitConditionalBreakpoints" => false,

  --
  -- The debug adapter supports a (side effect free) `evaluate` request for data
  -- hovers.
  --
 "supportsEvaluateForHovers" => false,

  --
  -- Available exception filter options for the `setExceptionBreakpoints`
  -- request.
  --
 "exceptionBreakpointFilters" => {},

  --
  -- The debug adapter supports stepping back via the `stepBack` and
  -- `reverseContinue` requests.
  --
 "supportsStepBack" => false,

  --
  -- The debug adapter supports setting a variable to a value.
  --
 "supportsSetVariable" => false,

  --
  -- The debug adapter supports restarting a frame.
  --
 "supportsRestartFrame" => false,

  --
  -- The debug adapter supports the `gotoTargets` request.
  --
 "supportsGotoTargetsRequest" => false,

  --
  -- The debug adapter supports the `stepInTargets` request.
  --
 "supportsStepInTargetsRequest" => false,

  --
  -- The debug adapter supports the `completions` request.
  --
 "supportsCompletionsRequest" => false,

  --
  -- The set of characters that should trigger completion in a REPL. If not
  -- specified, the UI should assume the `.` character.
  --
 "completionTriggerCharacters" => {},

  --
  -- The debug adapter supports the `modules` request.
  --
 "supportsModulesRequest" => false,

  --
  -- The set of additional module information exposed by the debug adapter.
  --
 "additionalModuleColumns" => {},

  --
  -- Checksum algorithms supported by the debug adapter.
  --
 "supportedChecksumAlgorithms" => {},

  --
  -- The debug adapter supports the `restart` request. In this case a client
  -- should not implement `restart` by terminating and relaunching the adapter
  -- but by calling the `restart` request.
  --
 "supportsRestartRequest" => false,

  --
  -- The debug adapter supports `exceptionOptions` on the
  -- `setExceptionBreakpoints` request.
  --
 "supportsExceptionOptions" => false,

  --
  -- The debug adapter supports a `format` attribute on the `stackTrace`,
  -- `variables`, and `evaluate` requests.
  --
 "supportsValueFormattingOptions" => false,

  --
  -- The debug adapter supports the `exceptionInfo` request.
  --
 "supportsExceptionInfoRequest" => false,

  --
  -- The debug adapter supports the `terminateDebuggee` attribute on the
  -- `disconnect` request.
  --
 "supportTerminateDebuggee" => false,

  --
  -- The debug adapter supports the `suspendDebuggee` attribute on the
  -- `disconnect` request.
  --
 "supportSuspendDebuggee" => false,

  --
  -- The debug adapter supports the delayed loading of parts of the stack, which
  -- requires that both the `startFrame` and `levels` arguments and the
  -- `totalFrames` result of the `stackTrace` request are supported.
  --
 "supportsDelayedStackTraceLoading" => false,

  --
  -- The debug adapter supports the `loadedSources` request.
  --
 "supportsLoadedSourcesRequest" => false,

  --
  -- The debug adapter supports log points by interpreting the `logMessage`
  -- attribute of the `SourceBreakpoint`.
  --
 "supportsLogPoints" => false,

  --
  -- The debug adapter supports the `terminateThreads` request.
  --
 "supportsTerminateThreadsRequest" => false,

  --
  -- The debug adapter supports the `setExpression` request.
  --
 "supportsSetExpression" => false,

  --
  -- The debug adapter supports the `terminate` request.
  --
 "supportsTerminateRequest" => false,

  --
  -- The debug adapter supports data breakpoints.
  --
 "supportsDataBreakpoints" => false,

  --
  -- The debug adapter supports the `readMemory` request.
  --
 "supportsReadMemoryRequest" => false,

  --
  -- The debug adapter supports the `writeMemory` request.
  --
 "supportsWriteMemoryRequest" => false,

  --
  -- The debug adapter supports the `disassemble` request.
  --
 "supportsDisassembleRequest" => false,

  --
  -- The debug adapter supports the `cancel` request.
  --
 "supportsCancelRequest" => false,

  --
  -- The debug adapter supports the `breakpointLocations` request.
  --
 "supportsBreakpointLocationsRequest" => false,

  --
  -- The debug adapter supports the `clipboard` context value in the `evaluate`
  -- request.
  --
 "supportsClipboardContext" => false,

  --
  -- The debug adapter supports stepping granularities (argument `granularity`)
  -- for the stepping requests.
  --
 "supportsSteppingGranularity" => false,

  --
  -- The debug adapter supports adding breakpoints based on instruction
  -- references.
  --
 "supportsInstructionBreakpoints" => false,

  --
  -- The debug adapter supports `filterOptions` as an argument on the
  -- `setExceptionBreakpoints` request.
  --
 "supportsExceptionFilterOptions" => false,

  --
  -- The debug adapter supports the `singleThread` property on the execution
  -- requests (`continue`, `next`, `stepIn`, `stepOut`, `reverseContinue`,
  -- `stepBack`).
  --
 "supportsSingleThreadExecutionRequests" => false,

  --
  -- The debug adapter supports the `asAddress` and `bytes` fields in the
  -- `dataBreakpointInfo` request.
  --
 "supportsDataBreakpointBytes" => false,

  --
  -- Modes of breakpoints supported by the debug adapter, such as 'hardware' or
  -- 'software'. If present, the client may allow the user to select a mode and
  -- include it in its `setBreakpoints` request.
  -- 
  -- Clients may present the first applicable mode in this array as the
  -- 'default' mode in gestures that set breakpoints.
  --
  "breakpointModes" => {},

  -- The debug adapter supports ANSI escape sequences in styling of
  -- `OutputEvent.output` and `Variable.value` fields.
  "supportsANSIStyling" => false --TODO should this be true?
};

requestFunc := (req) -> (
    print req;
    if req#"type" == "request"
    then (
        if req#"command" == "initialize"
        then (
            print "INITIALIZING";
            sendMessage makeResponse(req,true,capabilities);
            sendMessage makeEvent("initialized",null);
            return null;
        )
        else if req#"command" == "disconnect"
        then (
            print "DISCONNECTING";
            return makeResponse(req,true,null)
        )
        else if req#"command" == "setExceptionBreakpoints"
        then (
            -- TODO
            return makeResponse(req,true,hashTable {"breakpoints" => {}})
        )
        else if req#"command" == "configurationDone"
        then (
            -- TODO
            return makeResponse(req,true,null)
        )

    )
    else (
        print ("Unexpected message type" | req#"type");
        return makeResponse(req,false,null)
    )
)

try (
while true do (
    wait file;
    if atEndOfFile file then break;
    if isReady file then (
        headers := readLSPHeaders file;
        stderr << headers << endl;
        requestLength := (NNParser : charAnalyzer) headers#"Content-Length";
        requestBody := concatenate while requestLength > 0 list (
            block := read(file,requestLength);
            if length block == 0 then (
                stderr << "Truncated Request" << endl;
                return);
            requestLength -= length block;
            block
            );
        response := requestFunc (fromJSON requestBody);
        print response;
        if response =!= null then (
            sendMessage(response);
        );
        )
    )
)

close(file);
close(listener);