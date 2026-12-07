-module(mytimer).
-export([loop/5]).
-export([start/3]).
-export([get/1]).

% Testing command:
% c(mytimer).
% T = mytimer:start(1000, 5, fun() -> io:format("Fertig!~n") end).

loop(Secs, Freq, Time, Fun, Pausiert) ->
    TimerPid = self(),
    TickRef = make_ref(),
    TickerPid = spawn(fun() -> ticker(TimerPid, Freq, TickRef) end),
    loop(Secs, Time, Fun, Pausiert, false, TickerPid, TickRef).

loop(Secs, Time, Fun, Pausiert, Logging, TickerPid, TickRef) ->
    receive
        stop ->
            TickerPid ! {stop, TickRef},
            log(Logging, "stop: ~w~n", [Secs]),
            stopped;
        pause ->
            log(Logging, "pause: ~w~n", [Secs]),
            loop(Secs, Time, Fun, true, Logging, TickerPid, TickRef);
        resume ->
            log(Logging, "resume: ~w~n", [Secs]),
            loop(Secs, Time, Fun, false, Logging, TickerPid, TickRef);
        {set, Value} ->
            log(Logging, "set: ~w -> ~w~n", [Secs, Value]),
            loop(Value, Time, Fun, Pausiert, Logging, TickerPid, TickRef);
        {get, Pid} ->
            log(Logging, "get: ~w~n", [Secs]),
            Pid ! {clock, Secs},
            loop(Secs, Time, Fun, Pausiert, Logging, TickerPid, TickRef);
        log_on ->
            loop(Secs, Time, Fun, Pausiert, true, TickerPid, TickRef);
        log_off ->
            loop(Secs, Time, Fun, Pausiert, false, TickerPid, TickRef);
        {new_fun, Fun1} ->
            loop(Secs, Time, Fun1, Pausiert, Logging, TickerPid, TickRef);
        {tick, TickRef} ->
            if
                Pausiert ->
                    loop(Secs, Time, Fun, true, Logging, TickerPid, TickRef);
                true ->
                    NextSecs = Secs + 1,
                    if
                        NextSecs == Time ->
                            TickerPid ! {stop, TickRef},
                            Fun();
                        true ->
                            log(Logging, "tick: ~w~n", [NextSecs]),
                            loop(NextSecs, Time, Fun, false, Logging, TickerPid, TickRef)
                    end
            end
    end.

% Nachrichten an die Uhr setzen den Timeout im Ticker nicht zurück.
ticker(TimerPid, Freq, TickRef) ->
    receive
        {stop, TickRef} ->
            stopped
    after Freq ->
        TimerPid ! {tick, TickRef},
        ticker(TimerPid, Freq, TickRef)
    end.

log(Logging, Format, Args) ->
    if
        Logging -> io:format(Format, Args);
        true -> ok
    end.

start(Freq, Time, Fun) ->
    spawn(fun() -> loop(0, Freq, Time, Fun, false) end).

get(TimerPid) ->
    TimerPid ! {get, self()},
    receive
        {clock, Time} ->
            Time
        end.

