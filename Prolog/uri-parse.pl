%GIANLUCA MENI 866335
%MARCO MIDALI 868082

%%authorithy
authorithy --> [/], [/], userinfo, [@], host, [:], port.
authorithy --> [/], [/], host, [:], port.
authorithy --> [/], [/], userinfo, [@], host.
authorithy --> [/], [/], host.

%%digit
digit --> digit(_N).
digit(N) --> [N],
	     {char_type(N, digit)}, !.
digit(N) --> [N], {number(N)},{N >= 0, N =< 9}.


%%identificatore

identificatore --> identificatore(_X).
identificatore([X | Xs]) --> {char_type(X, ascii)},
			     {X \= '/', X \= '?', X \= '#',
			      X \= '@', X \= ':'},
			     [X],
			     identificatore(Xs), !.
identificatore(X) --> {char_type(X, ascii)},
		      {X \= '/', X \= '?', X \= '#', X \= '@', X \= ':'},
		      [X].

%%identificatore_host
identificatore_host --> identificatore_host(_X).
identificatore_host([X | Xs]) --> {char_type(X, ascii)},
				  {X \= '.', X \= '/', X \= '?', X \= '#',
				   X \= '@', X \= ':'},
				  [X],
				  identificatore_host(Xs), !.
identificatore_host(X) --> {char_type(X, ascii)},
			   {X \= '.', X \= '/', X \= '?',
			    X \= '#', X \= '@', X \= ':'},
			   [X], !.

%%fragment
fragment --> fragment(_X).
fragment([X | Xs]) --> {char_type(X, ascii)},
		       [X],
		       fragment(Xs), !.
fragment(X) --> {char_type(X, ascii)},
		[X].
fragment(X) --> {X = []}, !.

%%query
query --> query(_X).
query([X | Xs]) --> {char_type(X, ascii)},
		    {X \= '#'},
		    [X],
		    query(Xs), !.
query(X) --> {char_type(X, ascii)},
	     {X \= '#'},
	     [X].
query(X) --> {X = []}, !.

%%path
path --> identificatore, [/], path, !.
path --> identificatore, !.
path --> [].

%%userinfo
userinfo --> identificatore.
userinfo --> [], !.

%%host
host --> identificatore_host, [.], host, !.
host --> identificatore_host, !.
host --> indirizzo_IP.

%%digit (per verifica degli IP)
digitIP1 --> digitIP1(_N). 
digitIP1(N) --> [N],
		{char_type(N, digit)}, {atom_number(N, M), M < 2}.
digitIP1(N) --> [N], {number(N)},{N >= 0, N =< 9}.
digitIP2 --> digitIP2(_N). 
digitIP2(N) --> [N],
		{char_type(N, digit)}, {atom_number(N, M), M =:= 2}.
digitIP2(N) --> [N], {number(N)},{N >= 0, N =< 9}.
digitIP3 --> digitIP3(_N). 
digitIP3(N) --> [N],
		{char_type(N, digit)}, {atom_number(N, M), M =< 5}.
digitIP3(N) --> [N], {number(N)},{N >= 0, N =< 9}.

%%indirizzo_IP
indirizzo_IP --> token, [.],
		 token, [.],
		 token, [.],
		 token, !.

token --> digit.
token --> digit, digit.
token --> digitIP1, digit, digit.
token --> digitIP2, digitIP3, digitIP3.

%%port
port --> digit, port, !.
port --> digit.



%%scheme
scheme --> identificatore.


%%uri
uri --> uri1.
uri --> uri2.

uri1 --> scheme, [:], authorithy, [/], path, [?], query, [#], fragment, !.
uri1 --> scheme, [:], authorithy, [/], [?], query, [#], fragment, !.
uri1 --> scheme, [:], authorithy, [/], path, [#], fragment, !.
uri1 --> scheme, [:], authorithy, [/], path, [?], query, !.
uri1 --> scheme, [:], authorithy, [/], [#], fragment, !.
uri1 --> scheme, [:], authorithy, [/], path, !.
uri1 --> scheme, [:], authorithy, [/], [?], query, !.
uri1 --> scheme, [:], authorithy, !.

uri1 --> scheme, [:], [/], path, [?], query, [#], fragment, !.
uri1 --> scheme, [:], [/], [?], query, [#], fragment, !.
uri1 --> scheme, [:], [/], path, [#], fragment, !.
uri1 --> scheme, [:], [/], path, [?], query, !.
uri1 --> scheme, [:], [/], [#], fragment, !.
uri1 --> scheme, [:], [/], path, !.
uri1 --> scheme, [:], [/], [?], query, !.
uri1 --> scheme, [:], !.

uri2 --> scheme, [:], scheme_syntax, !.

scheme_syntax --> mailto, !.
scheme_syntax --> news, !.
scheme_syntax --> tel, !.
scheme_syntax --> fax, !.
scheme_syntax --> zos, !.

%mailto
mailto --> userinfo, [@], host, !.
mailto --> userinfo.

%news
news --> host.

%tel
tel --> userinfo.

%fax
fax --> userinfo.

%zos
lunghezza([X | Xs], Min, Max) :-  length([X | Xs], L),
				  L >= Min, L =< Max, !.

caratteri_alfanumerici --> caratteri_alfanumerici(_X).

caratteri_alfanumerici([X | Xs]) --> [X],
				     {char_type(X, alnum)},
				     caratteri_alfanumerici(Xs), !.
caratteri_alfanumerici(X) --> [X],
			      {char_type(X, alnum)}, !.

caratteri_alfanumerici_dot --> caratteri_alfanumerici_dot(_X).		   

caratteri_alfanumerici_dot([X | Xs]) --> [X],
					 {char_type(X, ascii)},
					 {atom_codes(X, N)},
					 {N >= 46, N =< 122},
					 {N \= 47, N \= 58, N \= 59,
					  N \= 60, N \= 61, N \= 62,
					  N \= 63, N \= 64, N \= 91,
					  N \= 92, N \= 93, N \= 94,
					  N \= 95, N \= 96},
					 caratteri_alfanumerici_dot(Xs), !.
caratteri_alfanumerici_dot(X) --> [X],
				  {char_type(X, ascii)},
				  {atom_codes(X, N)},
				  {N >= 48, N =< 122},
				  {N \= 58, N \= 59,
				   N \= 60, N \= 61, N \= 62,
				   N \= 63, N \= 64, N \= 91,
				   N \= 92, N \= 93, N \= 94,
				   N \= 95, N \= 96}, !.

id8_check([X | Xs]):- lunghezza([X | Xs], 1, 8),
		      atom_codes(X, N),
		      N >= 65, N=< 122,
		      phrase(caratteri_alfanumerici,[X | Xs]).

id8 --> id8(_X).
id8([X | Xs]) --> [X | Xs], {id8_check([X | Xs])}.

id44_check([X | Xs]):- lunghezza([X | Xs], 1, 44),
		       atom_codes(X, N),
		       N >= 65, N=< 122,
		       last(L, [X | Xs]),
		       L \= '.', !,
		       phrase(caratteri_alfanumerici_dot,[X | Xs]), !.

id44 --> id44(_X).
id44([X | Xs]) --> [X | Xs], {id44_check([X | Xs])}.

path_zos --> id44.
path_zos --> id44, [ '(' ], id8, [')' ], !.

zos -->  authorithy, [/], path_zos, [?], query, [#], fragment.
zos -->  authorithy, [/], path_zos, [#], fragment.
zos -->  authorithy, [/], path_zos, [?], query.
zos -->  authorithy, [/], path_zos.
zos -->  authorithy.

zos --> [/], path_zos, [?], query, [#], fragment.
zos --> [/], path_zos, [#], fragment.
zos --> [/], path_zos, [?], query.
zos --> [/], path_zos.

extract([X | Lx], [], Lx, X).
extract([X | Lx], [X | Ly], Y, C):-
    %controllo elemento per elemento se è diverso da C(carattere separatore)
    X \= C,
    extract(Lx, Ly, Y, C), !.

delChar([_ | Lx], Lx). %cancella l'elemento in testa alla lista

parse(EntireList, UriPart, UriPartVerified,RestList, Separator) :-
    member(Separator, EntireList),
    !,
    extract(EntireList, UriPart, RestList, Separator),
    atom_chars(UriPartVerified, UriPart).

parse(EntireList, UriPart, UriPartVerified, RestList, _Separator) :-
    EntireList \= [],
    !,
    UriPart = EntireList,
    RestList = [],
    atom_chars(UriPartVerified, UriPart), !.

parse(_EntireList, UriPart, UriPartVerified, _RestList, _Separator) :-
    UriPart = [],
    UriPartVerified = [].

uri_parse(URIString, URI) :-
    atom_chars(URIString, URIList),
    sceltaTipologiaURI(URIList, VerifiedScheme,
		       VerifiedUserinfo, VerifiedHost,
		       VerifiedPort, VerifiedPath,
		       VerifiedQuery, VerifiedFragment),
    %%Stampa
    URI = uri(VerifiedScheme,
	      VerifiedUserinfo,
	      VerifiedHost,
	      VerifiedPort,
	      VerifiedPath,
	      VerifiedQuery,
	      VerifiedFragment),
    !.

uri([],[],[],[],[],[],[]).

uri_display(uri(Scheme, Userinfo, Host, Port, Path, Query, Fragment)) :-
    write("Scheme: "),
    write(Scheme), nl,
    write("Userinfo: "),
    write(Userinfo), nl,
    write("Host: "),
    write(Host), nl,
    write("port: "),
    write(Port), nl,
    write("Path: "),
    write(Path), nl,
    write("Query: "),
    write(Query), nl,
    write("Fragment: "),
    write(Fragment), !.

uri_display2(uri(Scheme, Userinfo, Host, Port, Path,
		 Query, Fragment), Stream) :-
    write(Stream, "Scheme: "),
    writeln(Stream, Scheme), 
    write(Stream, "Userinfo: "),
    writeln(Stream, Userinfo), 
    write(Stream, "Host: "),
    writeln(Stream, Host), 
    write(Stream, "port: "),
    writeln(Stream, Port), 
    write(Stream, "Path: "),
    writeln(Stream, Path), 
    write(Stream, "Query: "),
    writeln(Stream, Query), 
    write(Stream, "Fragment: "),
    writeln(Stream, Fragment), !.

sceltaTipologiaURI(URIL, VerifiedScheme, VUI, VH, VPO, VPA, VQ, VF) :-
    phrase(uri1, URIL),
    parse(URIL, VerifyScheme, VerifiedScheme, RestList, ':'),
    phrase(scheme, VerifyScheme),
    downcase_atom(VerifiedScheme, zos),
    member('/', RestList),
    VerifiedScheme \= mailto, VerifiedScheme \= news,
    VerifiedScheme \= tel, VerifiedScheme \= fax,
    !,
    phrase(zos, RestList),
    %%funzione che verifica presenza dell'authorithy estrapola tutto il parse
    parseUri1(RestList, VerifiedScheme, VUI, VH,
	      VPO, VPA, VQ, VF).

sceltaTipologiaURI(URIL, VerifiedScheme, VUI, VH, VPO, VPA, VQ, VF) :-
    phrase(uri1, URIL),
    parse(URIL, VerifyScheme, VerifiedScheme, RestList, ':'),
    VerifiedScheme \= mailto, VerifiedScheme \= news,
    VerifiedScheme \= tel, VerifiedScheme \= fax,
    !,
    phrase(scheme, VerifyScheme),
    parseUri1(RestList, VerifiedScheme, VUI, VH,
	      VPO, VPA, VQ, VF).

sceltaTipologiaURI(URIL, VerifiedScheme, VUI, VH, VPO, VPA, VQ, VF) :-
    phrase(uri2, URIL),
    parse(URIL, VerifyScheme, VerifiedScheme, RestList, ':'),
    phrase(scheme, VerifyScheme),
    %%funzione che estrapola i componenti dell'uri2
    parseUri2(RestList, VerifiedScheme, VUI, VH),
    VPO = 80, VPA = [], VQ = [], VF = [].

parseUri1([X, Y | Lx], VerifiedScheme, VUI, VH, VPO, VPA, VQ, VF) :-
    List = [X, Y],
    parse(Lx, Listapp, _VerifiedAuthorithy, RL2, '/'),
    append(List, Listapp, VerifyAuthorithy),
    phrase(authorithy, VerifyAuthorithy),
    !,
    %%Userinfo-Host-port
    delChar(VerifyAuthorithy, RestList1),
    delChar(RestList1, RestList2),
    parseauthorithy(RestList2,
		    VerifyUserinfo, VUI,
		    VerifyHost, VH,
		    VerifyPort, VPO, _),
    phrase(userinfo, VerifyUserinfo),
    phrase(host, VerifyHost),
    phrase(port, VerifyPort),
    
    %%path-query-fragment
    parsepath(RL2,
	      _VerifyPath, VPA,
	      _VerifyQuery, VQ,
	      _VerifyFragment,VF,
	      VerifiedScheme).

parseUri1([X, Y | Lx], VerifiedScheme, VUI, VH, VPO, VPA, VQ, VF) :-
    [X, Y | Lx] \= [],
    !,
    VUI = [],
    VH = [],
    VPO = 80,
    %%path-query-fragment
    parsepath([Y | Lx],
	      _VerifyPath, VPA,
	      _VerifyQuery, VQ,
	      _VerifyFragment,VF,
	      VerifiedScheme).

parseUri1(_List, _VerifiedScheme, VUI, VH, VPO, VPA, VQ, VF) :-
    VUI = [], VH = [], VPO = 80,
    VPA = [], VQ = [], VF = [].

appoggio(List, V2, V3):-
    member('@', List),
    !,
    parse(List, VUI, V2, VH, '@'),
    phrase(userinfo, VUI),
    phrase(host, VH),
    atom_chars(V3, VH).

appoggio(List, V2, V3):-
    parse(List, VUI, V2, V3, ''),
    phrase(userinfo, VUI).

parseUri2(List, VS, VUI, VH) :-
    downcase_atom(VS, mailto),
    !,
    appoggio(List, VUI, VH).

parseUri2(List, VS, VUI, VH) :-
    downcase_atom(VS, news),
    !,
    phrase(host, List),
    atom_chars(VH, List),
    VUI = [].

parseUri2(List, _VS, VUI, VH) :-
    phrase(userinfo, List),
    atom_chars(VUI, List),
    VH = [].

parseauthorithy(List, VUI, VerifiedUI, VerifyHost,
		VerifiedHost, VPort, VerifiedPort, Rest) :-
    member('@', List),
    !,
    parse(List, VUI, VerifiedUI, RL, '@'),
    parseHost(RL, VerifyHost, VerifiedHost, VPort, VerifiedPort, Rest).

parseauthorithy(List, VUI, VerifiedUI, VerifyHost,
		VerifiedHost, VPort, VerifiedPort, Rest) :-
    VerifiedUI = [],
    VUI = VerifiedUI,
    parseHost(List, VerifyHost, VerifiedHost, VPort, VerifiedPort, Rest).

parseHost(List, VerifyHost, VerifiedHost, VPort, VerifiedPort, Rest) :-
    member(':', List),
    !,
    parse(List, VerifyHost, VerifiedHost, RL, ':'),
    parseport(RL, VPort, VerifiedPort, Rest).

parseHost(List, VerifyHost, VerifiedHost, VPort, VerifiedPort, Rest) :-
    member('/', List),
    !,
    parse(List, VerifyHost, VerifiedHost, Rest, '/'),
    VPort = [8,0],
    VerifiedPort = 80.

parseHost(List, VerifyHost, VerifiedHost, VPort, VerifiedPort, _Rest) :-
    VerifyHost = List,
    atom_chars(VerifiedHost, VerifyHost),
    VPort = [8,0],
    VerifiedPort = 80.

parseport(List, VerifyPort, VerifiedPort, Rest) :-
    member('/', List),
    !,
    parse(List, VerifyPort, VerifiedPort, Rest, '/'),
    number_chars(VerifiedPort, VerifyPort).

parseport(List, VerifyPort, VerifiedPort, _Rest) :-
    VerifyPort = List,
    number_chars(VerifiedPort, VerifyPort).

parsepath(List, VerifyPath, VerifiedPath, VerifyQuery, VerifiedQuery,
	  VerifyFragment, VerifiedFragment, VerifiedScheme) :-
    downcase_atom(VerifiedScheme, zos),
    member('/', List),
    !,
    parsepath2(List, VerifyPath, VerifiedPath, VerifyQuery,
	       VerifiedQuery, VerifyFragment, VerifiedFragment),
    phrase(path_zos, VerifyPath),
    phrase(query, VerifyQuery),
    phrase(fragment, VerifyFragment).

parsepath(List, VerifyPath, VerifiedPath, VerifyQuery, VerifiedQuery,
	  VerifyFragment, VerifiedFragment, _VerifiedScheme) :-
    parsepath2(List, VerifyPath, VerifiedPath, VerifyQuery,
	       VerifiedQuery, VerifyFragment, VerifiedFragment),
    phrase(path, VerifyPath),
    phrase(query, VerifyQuery),
    phrase(fragment, VerifyFragment), !.

parsepath2(List, VerifyPath, VerifiedPath, VerifyQuery,
	   VerifiedQuery, VerifyFragment, VerifiedFragment) :-
    member('?', List),
    parse(List, VerifyPath, _, RL, '?'),
    VerifyPath = [],
    !,
    VerifiedPath = [],
    parse(RL, VerifyQuery, VerifiedQuery, RL1, '#'),
    parse(RL1, VerifyFragment, VerifiedFragment, _RL2, '').

parsepath2(List, VerifyPath, VerifiedPath, VerifyQuery,
	   VerifiedQuery, VerifyFragment, VerifiedFragment) :-
    member('#', List),
    parse(List, VerifyPath, _, RL, '#'),
    VerifyPath = [],
    !,
    VerifiedPath = [],
    VerifyQuery = [], VerifiedQuery = [],
    parse(RL, VerifyFragment, VerifiedFragment, _, '').

parsepath2(List, VerifyPath, VerifiedPath, VerifyQuery,
	   VerifiedQuery, VerifyFragment, VerifiedFragment) :-
    member('?', List),
    !,
    parse(List, VerifyPath, VerifiedPath, RL, '?'),
    parse(RL, VerifyQuery, VerifiedQuery, RL1, '#'),
    parse(RL1, VerifyFragment, VerifiedFragment, _RL2, '').

parsepath2(List, VerifyPath, VerifiedPath, VerifyQuery,
	   VerifiedQuery, VerifyFragment, VerifiedFragment) :-
    member('?', List),
    !,
    parse(List, VerifyPath, VerifiedPath, RL, '?'),
    parse(RL, VerifyQuery, VerifiedQuery, RL1, ''),
    VerifyFragment = RL1, VerifiedFragment = RL1.

parsepath2(List, VerifyPath, VerifiedPath, VerifyQuery,
	   VerifiedQuery, VerifyFragment, VerifiedFragment) :-
    member('#', List),
    !,
    parse(List, VerifyPath, VerifiedPath, RL, '#'),
    parse(RL, VerifyFragment, VerifiedFragment, _RL1, ''),
    VerifyQuery = [], VerifiedQuery = [].

parsepath2(List, VerifyPath, VerifiedPath, VerifyQuery,
	   VerifiedQuery, VerifyFragment, VerifiedFragment) :-
    parse(List, VerifyPath, VerifiedPath, _, ''),
    VerifyQuery = [], VerifiedQuery = [],
    VerifyFragment = [], VerifiedFragment = [], !.
