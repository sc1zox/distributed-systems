-module(clock).
-export([loop/3]).
-export([start/1]).
-export([get/1]).

loop(Secs, Freq, Pausiert) ->
    loop(Secs, Freq, Pausiert, false).

loop(Secs, Freq, Pausiert, Logging) ->
    receive
        stop ->
            log(Logging, "stop: ~w~n", [Secs]),
            stopped;
        pause ->
            log(Logging, "pause: ~w~n", [Secs]),
            loop(Secs, Freq, true, Logging);
        resume ->
            log(Logging, "resume: ~w~n", [Secs]),
            loop(Secs, Freq, false, Logging);
        {set, Value} ->
            log(Logging, "set: ~w -> ~w~n", [Secs, Value]),
            loop(Value, Freq, Pausiert, Logging);
        {get, Pid} ->
            log(Logging, "get: ~w~n", [Secs]),
            Pid ! {clock, Secs},
            loop(Secs, Freq, Pausiert, Logging);
        log_on ->
            loop(Secs, Freq, Pausiert, true);
        log_off ->
            loop(Secs, Freq, Pausiert, false)
% solange eine nachricht rein kommt, die auf das pattern matching passt wird der tick(Secs) nie hochgezählt weil freq immer wieder
% von vorne los zählt
    after Freq ->
        if
            Pausiert ->
                loop(Secs, Freq, true, Logging);
            true ->
                NextSecs = Secs + 1,
                log(Logging, "tick: ~w~n", [NextSecs]),
                loop(NextSecs, Freq, false, Logging)
        end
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

