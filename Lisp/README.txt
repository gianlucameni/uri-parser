Membri del gruppo:
Meni Gianluca 866335
Midali Marco 868082

Parser di URI in Lisp.

Specifiche integrative del progetto:

1) Non è stata gestita la presenza degli spazi;
per esempio l'uri "http://disc o.unimib.it" viene accettata e
avrà nel campo 'host': "disc o.unimib.it".

2) Nello scheme zos la gestione del path è gestita in modo tale che:
se c'è il delimitatore '/' allora il path è obbligatorio, 
se non è presente allora non è obbligatorio; 
quindi per esempio "zos:" è accettata, "zos:/"
non viene accettata. 
Per gli altri scheme, sono accettati entrambi gli esempi.

3) Se non è presente la port nell'uri (qualunque tipo sia uri1/uri2/zos) allora la port
è posta di default a 80, altrimenti viene estratta esattamente come ogni altro campo del uri_parse.

Funzioni ausiliarie:
list-to-string --> trasforma una lista in stringa
add --> aggiunge elemento alla lista
invertiLista --> inverte la lista
identificatori --> verifica se nella lista è presente un carattere speciale,
		   se sì torna 0, altrimenti 1
contieneItem --> controlla se elemento è presente nella lista
app --> appiatisce la lista
isNum --> controlla se dopo l'uso di coerce, l'elemento della lista è un numero


Scheme:
rimuovi_scheme --> preleva lo scheme dell'URI fino a :, ma al contrario
check_id --> controlla se nello scheme sono presenti /, ?, #, @, :
scheme --> controlla la presenza dello scheme, e se i caratteri sono corretti, lo restituisce

Scheme speciali:
rimuovi_special, rimuovi_special2 --> si ottiene URI senza lo scheme e :

TEL-FAX:
check_id_userinfo_tf --> controlla se nello userinfo sono presenti /, ?, #, @, :
tel-fax --> se controlli validi, restituisce lo user per TEL-FAX

NEWS:
check_id_news --> controlla se nell'host sono presenti ., /, ?, #, @, :
news --> se controlli validi, restituisce l'host per NEWS

MAILTO:
uso presenzaUserinfo *definita sotto userinfo* per verificare la presenza di @:
-se presente, ho anche Host, altrimenti ho solo user.
-se ho solo userinfo, si comporta come TEL-FAX,
altrimenti devo scomporre user e host.

rimuovi_mailto_host --> ritorna host dell'URI
rimuovi_mailto_user --> ritorna userinfo dell'URI (al contrario, prima dell'utilizzo si richiama invertiLista)
rimuovi_mailto_host --> controlla se nell'host sono presenti ., /, ?, #, @, :
check_id_mailto_user -->  controlla se nello userinfo sono presenti /, ?, #, @, :
mailto-user --> se controlli validi, restituisce userinfo per MAILTO
mailto-host --> se controlli validi, restituisce host per MAILTO

ZOS:
si lavora sul path di URI.
Se presenti ( e ) bisogna dividere in id44 e id8,
altrimenti presente solo id44.

id8 --> controlla validità id8, con lunghezza <= 8 e chars alfanumerici.
	Il flag indica se primo char alfabetico: 0 = sì, 1 = no. 

check_dot_id44 --> controlla i ., rispetto ad host ammette punti consecutivi.
		   Se ultimo char = ., ritorna nil.
id44 --> controlla validità id44, con lunghezza <= 44 e chars alfanumerici.
	Il flag indica se primo char alfabetico: 0 = sì, 1 = no. 
presenza_id8 --> controlla la presenza di id8 tramite verifica su ( e )
scomponi_id44 --> dal path ritorna id44
scomponi_id8 --> dal path ritorna id8; prima di usare la funzione si richiama invertiLista,
		 e parte da rest(invertiLista list) perche' la testa della lista è ).
zos --> se controlli validi, restituisce path per ZOS

Userinfo:
presenzaUserinfo --> ritorna 1 se presente @, 0 altrimenti
rimuovi_userinfo1 --> ritorna tutto ciò prima di @, compreso scheme
rimuovi_userinfo2 --> ritorna user senza scheme://
check_id_userinfo --> controlla se nello userinfo sono presenti /, ?, #, @, :
userinfo --> se controlli validi, restituisce userinfo

Host:
si divide tra indirizzo IP e host tramite identificatore e .,
ma se IP non valido viene comunque accettato come host.
presenzaHost --> ritorna 1 se presente ://, 0 altrimenti
rimuovi_host1 --> ritorna URI fino a / se non fa parte di //
		(per saltare controllo del // si utilizza un flag, 
		0 se non fa parte // 1 altrimenti)
		oppure ritorna URI fino a : se dopo presente digit
rimuovi_host2 --> rimuove dalla lista la parte di scheme prelevata
rimuovi_host3 --> rimuove eventuale userinfo
check_dot --> controlla . ; se ultimo char . torna nil;
	      se due char consecutivi sono . torna nil.
check_id_host --> controlla se nell'host sono presenti ., /, ?, #, @, :

ottieni_ip --> ottiene indirizzo IP richiamando (rimuovi_host3 (rimuovi_host2 (rimuovi_host1)))
ip1 --> ottiene il primo terzetto
rest_ip1 --> ottiene i rimanenti tre terzetti
ip2 --> ottiene secondo terzetto
rest_ip2 --> ottiene i rimanenti due terzetti
ip3 --> ottiene terzo terzetto
rest_ip3 --> ottiene il rimanente terzetto
ip4 --> ottiene quarto terzetto
value_ip --> controlla che ogni terzetto sia compreso tra 0 e 255
length_ip --> controlla che IP sia formato da 4 blocchi da tre cifre
ip --> se controlli su value e length sono validi, ritorna IP corretto
host --> se controlli validi, restituisce host.
	Se IP invalido, viene accettato comunque come host.

Port:
rimuovi_port1 --> se presente : seguito da un numero ritorna il resto della stringa
rimuovi_port2 --> estrae la porta scandendo la lista al contrario (utilizza invertiLista)
port --> se controlli validi, restituisce la porta; se non presente, è 80 di default.

Path:
presenzaPath --> controlla presenza del path (utilizzata poi in *uri-parse*).
		 flag = 0 -> path non presente,
		 flag = 1 -> path non presente ma presente // di authority,
		 flag = 2 -> path presente.
rimuovi_path1 --> restituisce tutto quello che trova dopo /
		  (per saltare controllo del // utilizza un flag, 
		  0 se non c'e' //, 1 altrimenti).
rimuovi_path2 --> se non presenti ne ? ne # restituisce tutto, 
		  altrimenti stop a primo ? o primo #
check_slash --> controlla / interni al path; se ultimo char = /, ritorna nil
check_id_path --> controlla se nel path sono presenti /, ?, #, @, :
path --> se controlli validi, restituisce path

Query:
rimuovi_query1 --> ritorna tutto quello che trova dopo /
		  (per saltare controllo del // uso un flag, 
		   0 se non c'e' // 1 altrimenti)
rimuovi_query2 --> ritorna ciò che c'è dopo ?, se è presente
rimuovi_query3 --> rimuove eventuale fragment, fermandosi al #
check_id_query --> controlla se nella query è presente #
query --> se controlli validi, restituisce query

Fragment:
rimuovi_fragment1 --> ritorna tutto quello che trova dopo /
		     (per saltare controllo del // uso un flag, 
		      0 se non c'e' // 1 altrimenti)
rimuovi_fragment2 --> ritorna ciò che c'è dopo # se presente
fragment --> se controlli validi, restituisce fragment

check_qf --> controlla che l'ultimo char di uri non sia # che indichi il fragment
	     ne il ? che indichi query.

Uri-parse:
uri-parse --> controlla se uri e' valido prima di creare la struttura.
	      - prima parte controlla presenza dei campi obbligatori negli scheme normali,
	      - seconda parte controlla presenza path,
	      - terza parte controlla validità scheme speciali.

Controlli:
check_user --> distingue i controlli da svolgere su userinfo tra scheme speciali (TEL-FAX, MAILTO) e non.
	       Viene richiamata poi nella costruzione della struttura.
check_host --> distingue i controlli da svolgere su userinfo tra scheme speciali (NEWS, MAILTO) e non.
	       Viene richiamata poi nella costruzione della struttura.
check_path --> distingue i controlli da svolgere su userinfo tra scheme speciale ZOS e non.
	       Viene richiamata poi nella costruzione della struttura.

Stampa:
uri-display --> stampa la struttura creata dall'uri-parse;
		se presente uno stream, stampa su di esso,
		altrimenti stampa sul terminale tramite *stampa*.
stampa --> stampa la struttura sul terminale.

Creazione struttura:
viene definita una struct *uri* di 7 campi:
- scheme
- userinfo
- host
- port
- path
- query
- fragment
uri-structure --> con make-uri ogni campo della struttura viene riempito chiamando le rispettive funzioni.









