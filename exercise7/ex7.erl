-module(ex7).
-export([convert/2]).
-export([maxitem/1]).
-export([diff/3]).
% a
convert(Amount, inch) -> 
    {cm,Amount * 2.54};

convert(Amount, cm) ->
    {inch, Amount / 2.54}.


%4> ex7:convert(10,miles).
%** exception error: no function clause matching ex7:convert(10,miles) (ex7.erl:4)
%----------------------------------------------------------------------------------------

%b,c
maxitem([]) ->
    io:format("maxitem([]) -> 0~n"),
    0;
maxitem([Kopf | Rest]) ->
    io:format("maxitem(~w)~n", [[Kopf | Rest]]),
    maxitem(Rest, Kopf).

maxitem([Kopf | Rest], Max) ->
    io:format("maxitem(~w, ~w)~n", [[Kopf | Rest], Max]),
    if
        Kopf > Max ->
            maxitem(Rest, Kopf);
        true ->
            maxitem(Rest, Max)
    end;

maxitem([], Max) ->
    io:format("maxitem([], ~w) -> ~w~n", [Max, Max]),
    Max.
    
%-------------------------------------------------------------------------------------------
%d

diff(F,X,H) ->
    (F(X + H) - F(X - H)) / (2 * H).
