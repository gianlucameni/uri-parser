Membri del gruppo:
Meni Gianluca 866335
Midali Marco 868082

Parser di URI in Prolog.

La grammatica di questa libreria è stata svolta con l'utilizzo delle DCG (definite clause grammar),
che serve per la descrizione di una sequenza o per definirne semplicemente la struttura. 

Specifiche integrative del progetto:

1)Non è stata gestita la presenza degli spazi;
per esempio l'uri "http://disc o.unimib.it" viene accettata e
avrà nel campo 'host': "disc o.unimib.it".

2)Nello scheme zos la gestione del path è gestita in modo tale che:
se c'è il delimitatore '/' allora il path è obbligatorio, 
se non è presente allora non è obbligatorio, 
quindi per esempio "zos:" è accettata, "zos:/" non viene accettata,
mentre per gli altri scheme, sono accettati entrambi gli esempi.

3)Per richiamare le clausole DCG si utilizza phrase(nomeClausola, [list]).

4)Si utilizza la proprietà del cut che permette di utilizzare il not in modo implicito 
test(X) :- x > 50, !, ... .
test(X) :- qui sappiamo che X è <= a 50.

5)Se non è presente la port nell'uri (qualunque tipo sia uri1/uri2/zos) allora la port
è posta di default a 80, altrimenti viene estratta esattamente come ogni altro campo del uri_parse

Per quanto riguarda invece le restanti clausole ausiliarie sono:

1)extract/4: Separa la lista in due sottoliste tramite un simbolo passato come parametro.
Esempio extract([Y,o,u,r,F,o,c,u,s,D,e,t,e,r,m,i,n,e,s,'/',Y,o,u,r,R,e,a,l,i,t,y], X, Y, '/').
Darà come output X = [Y,o,u,r,F,o,c,u,s,D,e,t,e,r,m,i,n,e,s] Y = [Y,o,u,r,R,e,a,l,i,t,y].

2)parse/5: Serve in generale per estrarre dalla lista la sottolista 
contenente tutti gli elementi prima di un simbolo.
(per poi trasformarla in un atomo tramite la built-in atom_chars/2) 
e la seconda sottolista che conterrà tutti gli elementi dopo il simbolo.
La clausola ha 3 casistiche:
2.1)Nella lista è presente il simbolo: Usa la funzione extract, 
poi trasforma la prima sottolista in un atomo 
e l'altra lista è usata per tener traccia di ciò che c'è dopo il simbolo.
2.2)Nella lista non è presente il simbolo e non è vuota: 
Assegna l'intera lista alla sottolista che poi verrà trasformata in un
atomo e la RestList sarà la lista vuota.
2.3)Lista vuota: Sia la prima sottolista sia la seconda sono vuote.

3)uri_parse/2: Trasforma la stringa in input in una lista di caratteri, 
invoca la clausola sottostante per stabilire la tipologia dell'URI e estrapolare 
i suoi componenti per poi mandarli in output traminte il secondo parametro.

4)SceltaTipologiaURI/8: Distingue i diversi casi URI1, zos e URI2.
4.1)Se è accettato dalla clausola uri1 della grammatica e controlla 
se lo scheme è uguale all'atomo zos (Ndr. con case-insensitive), e visto che 
il comportamento di zos (al di fuori del path) coincide con quello 
di uri1 richiamo la clausola uri1, dopo aver verificato che sia effettivamente una uri zos.
4.2)Se è accettato dalla clausola uri1 della grammatica e lo scheme 
è diverso da zos allora si tratta di una uri1 normale senza special-scheme.
4.3)Se non è accettato dalla clausola uri1 allora controllo che corrisponda
al formato uri2 e valuto i vari casi  tramite la clausola parseUri2. 
Ndr. I parametri non utilizzati vengono direttamente posti = [] o nel caso di port = 80

5)parseUri1/8: Viene utilizzata per suddividere la lista in tutti i componenti
dell'uri (scheme, userinfo, host, port, path, query, fragment).
ci sono 3 casi:
5.1)La lista corrispondente all'uri inserita contiene l'authority: utilizzo la clausola
parseauthority/8 per estrarre userinfo, host e la porta. Verifica se sono accettati dalla 
grammatica e poi estrae dalla lista rimanente path, query e fragment tramite la funzione
parsepath/8
5.2)Se non è presente l'authority e la lista non è vuota:
I parametri userinfo, host e port, vengono impostati al loro valore di default. 
I valori dei parametri path, query e fragment vengono estratti come nel caso soprastante
5.3)La lista è vuota (l'uri era del tipo "scheme:"). Tutti i parametri assumono il loro
valore di default.

6)parseauthorithy/8: Distinguo i vari casi dell'authority:
6.1)Userinfo presente: separo la lista con la funzione parse con il simbolo '@', dopodichè 
richiamo la clausola parseHost/6.
6.2)Userinfo non presente: sappiamo che sicuramente host è presente, altrimenti non sarebbe un
uri valida e richiamo la clausola parseHost/6.

7)parseHost/6: Estraggo la sottolista che contiene l'host che c'è in 3 casi:
7.1)Se dopo host c'è la port allora l'host è separato da esso con i :, estraggo i valori di host
e richiamo la clausola parsePort/4.
7.2)Se dopo host c'è la path allora l'host è separato da esso con lo /, estraggo i valori di host
e richiamo la clausola parsePath/8.
7.3)L'host è l'ultimo elemento dell'uri, qui mi basta semplicemente inizializzare tutti i valori di 
default.

8)parseport/4: Estrae la porta. Ci sono solo due casi:
8.1)Dopo la port c'è il path, il separatore è lo slash '/' la estraggo con la clausola parse/5.
8.2)Dopo la port non c'è nulla.

9)parsepath/8: Estrae il path e ha due casi principali:
9.1)Lo scheme è zos allora quando verifico il path controllo che rispetti le restrizioni di path_zos
e richiamo la clausola parsepath2/7
9.2)Lo scheme è diverso da zos e quindi mi basta verificare che rispetti la grammatica di path
e richiamo la clausola parsepath2/7

10)parsepath2/7:controllo ed estraggo caso cosa il path e quel che c'è dopo (se query o fragment):
10.1)Se dopo il path è presente il '?' vuol dire che dopo il path c'è sicuramente la query.
10.2)Stesso caso di prima senza fragment.
10.3)Se dopo il path c'è lo sharp '#', vuol dire che dopo il path c'è il fragment.
10.4)Se nella lista non è presente ne '/' ne '?' allora l'intera lista è il path.

11)parseUri2/4: controllo che tipologia di uri2 è ed eseguo il parse di conseguenza.
11.1)Scheme speciale mailto: utilizzo la clausola appoggio/3 per separare userinfo e host
e li trasformo in atomi.
11.2)Scheme speciale news: controllo che sia accettato come host e trasformo in atomo.
11.3)Scheme speciale tel/fax: controllo che sia accettato come userinfo e trasformo in atomo.

















