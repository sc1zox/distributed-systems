-module(clock).
-export([loop/3]).
-export([start/1]).
-export([get/1]).

loop(Secs, Freq, Pausiert) ->
    ClockPid = self(),
    TickRef = make_ref(),
    TickerPid = spawn(fun() -> ticker(ClockPid, Freq, TickRef) end),
    loop(Secs, Pausiert, false, TickerPid, TickRef).

loop(Secs, Pausiert, Logging, TickerPid, TickRef) ->
    receive
        stop ->
            TickerPid ! {stop, TickRef},
            log(Logging, "stop: ~w~n", [Secs]),
            stopped;
        pause ->
            log(Logging, "pause: ~w~n", [Secs]),
            loop(Secs, true, Logging, TickerPid, TickRef);
        resume ->
            log(Logging, "resume: ~w~n", [Secs]),
            loop(Secs, false, Logging, TickerPid, TickRef);
        {set, Value} ->
            log(Logging, "set: ~w -> ~w~n", [Secs, Value]),
            loop(Value, Pausiert, Logging, TickerPid, TickRef);
        {get, Pid} ->
            log(Logging, "get: ~w~n", [Secs]),
            Pid ! {clock, Secs},
            loop(Secs, Pausiert, Logging, TickerPid, TickRef);
        log_on ->
            loop(Secs, Pausiert, true, TickerPid, TickRef);
        log_off ->
            loop(Secs, Pausiert, false, TickerPid, TickRef);
        {tick, TickRef} ->
            if
                Pausiert ->
                    loop(Secs, true, Logging, TickerPid, TickRef);
                true ->
                    NextSecs = Secs + 1,
                    log(Logging, "tick: ~w~n", [NextSecs]),
                    loop(NextSecs, false, Logging, TickerPid, TickRef)
            end
    end.

% Nachrichten an die Uhr setzen den Timeout im Ticker nicht zurück.
ticker(ClockPid, Freq, TickRef) ->
    receive
        {stop, TickRef} ->
            stopped
    after Freq ->
        ClockPid ! {tick, TickRef},
        ticker(ClockPid, Freq, TickRef)
    end.

log(Logging, Format, Args) ->
    if
        Logging -> io:format(Format, Args);
        true -> ok
    end.

start(Freq) ->
    spawn(fun() -> loop(0,Freq,false) end).

get(ClockPID) ->
    ClockPID ! {get, self()},
    receive
        {clock, Time} ->
            Time
        end.

