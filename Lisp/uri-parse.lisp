;;MENI GIANLUCA 866335
;;MIDALI MARCO 868082

;;funzioni ausiliarie usate piu' volte:

;;da lista a stringa
(defun list-to-string (list)
  (format nil "~{~A~}" list))


;;aggiunge elemento alla  lista
(defun add (element list)
  (cons element list))


;;inverte la lista
(defun invertiLista (l)
  (cond
   ((null l) '())
   (t (append (invertiLista (cdr l)) (list (car l))))))


;;verifica se nella lista e' presente un carattere speciale,
;;se si ritorna 0, altrimenti 1
(defun identificatori (list id)
  (cond ((null list) 1)
        ((contieneItem (coerce id 'list) (car list)) 0)
        (t (identificatori (rest list) (coerce id 'list)))))


;;controlla se item e' presente nella lista l
(defun contieneItem (l item)
  (cond ((null l) l)
	((eq (car l) item) t)
	(t (contieneItem (rest l) item))))


;;appiattisce lista
(defun app (lista)
  (cond ((null lista) nil)
	((listp (car lista))
	 (append (app (car lista)) (app (cdr lista))))
	(t (cons (car lista) (app (cdr lista))))))


;;controlla se dopo coerce elemento lista e' un numero
(defun isNum (num)
  (cond ((or (eq num #\0)
	     (eq num #\1)
	     (eq num #\2)
	     (eq num #\3)
	     (eq num #\4)
	     (eq num #\5)
	     (eq num #\6)
	     (eq num #\7)
	     (eq num #\8)
	     (eq num #\9))
	 t)))


;;scheme

(defun rimuovi_scheme (list result)
  (cond ((null list) result)
	((not (member #\: list)) result)
	((and (eq (car list) #\:)
	      (or (string-equal
		   (list-to-string (invertiLista result)) "fax")
		  (string-equal
		   (list-to-string (invertiLista result)) "tel")
		  (string-equal
		   (list-to-string (invertiLista result)) "news")
		  (string-equal
		   (list-to-string (invertiLista result)) "mailto")
		  (string-equal
		   (list-to-string (invertiLista result)) "zos")))
	 result)
	((and (eq (car list) #\:)
	      (and (not (eq (cadr list) nil))
		   (not (eq (cadr list) #\/))))
	 nil)
	((and (eq (car list) #\:)
	      (eq (cadr list) #\/)
	      (eq (caddr list) #\/)
	      (member (cadddr list) '(#\/ #\? #\# #\@ #\:)))
	 nil)
	((and (eq (car list) #\:)
	      (eq (cadr list) #\/)
	      (eq (caddr list) #\/)
	      (not (member (cadddr list) '(#\/ #\? #\# #\@ #\:))))
	 result)
	((and (eq (car list) #\:)
	      (eq (cadr list) nil))
	 result)
	((and (eq (car list) #\:)
	      (eq (cadr list) #\/))
	 result)
	(t (rimuovi_scheme (rest list)(add (car list) result)))))


;;check identificatore
(defun check_id (list)
  (identificatori (rimuovi_scheme list nil) '(#\/ #\? #\# #\@ #\:)))


(defun scheme (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((eq (rimuovi_scheme (coerce string 'list) nil) nil) nil)
	((eq (check_id (coerce string 'list)) 1)
	 (list-to-string (invertiLista
			  (rimuovi_scheme (coerce string 'list) nil))))))


;;scheme speciali
;;FAX e TEL

(defun rimuovi_special (list result) ;;per TEL-FAX, NEWS, MAILTO
  (cond ((null list) result)
	((not (member #\: list)) result)
	((and (eq (car list) #\:)
	      (not (member #\: (rest list))))
	 result)
	(t (rimuovi_special (rest list) (add (car list) result)))))


(defun rimuovi_special2 (list result)
  (cond ((null list) result)
	(t (rimuovi_special (invertiLista list) result))))


(defun check_id_userinfo_tf (list)
  (identificatori (rimuovi_special2 list nil) '(#\/ #\? #\# #\@ #\:)))


(defun tel-fax (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((eq (rimuovi_special2 (coerce string 'list) nil) nil) nil)
	((eq (check_id_userinfo_tf (coerce string 'list)) 1)
	 (list-to-string (rimuovi_special2 (coerce string 'list) nil)))))


;;NEWS

(defun check_id_news(list)
  (identificatori (invertiLista
		   (check_dot
		    (rimuovi_special2 list nil) nil))
		  '(#\. #\/ #\? #\# #\@ #\:)))


(defun news (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((eq (rimuovi_special2 (coerce string 'list) nil) nil) nil)
	((eq (check_id_news (coerce string 'list)) 1)
	 (list-to-string (rimuovi_special2 (coerce string 'list) nil)))))


;;MAILTO
;;uso presenzaUserinfo che mi dice se c'è @
;;se presente, ho anche Host, altrimenti ho solo user
;;se ho solo userinfo, si comporta come TEL-FAX
;;altrimenti devo scomporre user e host
(defun rimuovi_mailto_host (list result)
  (cond ((null list) nil)
	((eq (presenzaUserinfo list) 0) nil)
	((eq (car list) #\@) (app (add (rest list) result)))
	(t (rimuovi_mailto_host (rest list) result))))


;;prima di chiamare la funzione devo fare invertiLista
(defun rimuovi_mailto_user (list result)
  (cond ((null list) nil)
	((eq (presenzaUserinfo list) 0) nil)
	((eq (car list) #\@) (app (add (rest list) result)))
	(t (rimuovi_mailto_user (rest list) result))))


(defun check_id_mailto_host (list)
  (identificatori (invertiLista
		   (check_dot
		    (rimuovi_mailto_host
		     (rimuovi_special2 list nil) nil)
		    nil))
		  '(#\. #\/ #\? #\# #\@ #\:)))


(defun check_id_mailto_user (list)
  (identificatori (invertiLista
		   (rimuovi_mailto_user
		    (invertiLista
		     (rimuovi_special2 list nil))
		    nil))
		  '(#\/ #\? #\# #\@ #\:)))


(defun mailto-user (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((eq (rimuovi_special2 (coerce string 'list) nil) nil) nil)
	((eq (rimuovi_mailto_user
	      (invertiLista
	       (rimuovi_special2 (coerce string 'list) nil))
	      nil)
	     nil)
	 nil)
	((eq (check_id_mailto_user (coerce string 'list)) 1)
	 (list-to-string (invertiLista
			  (rimuovi_mailto_user
			   (invertiLista
			    (rimuovi_special2 (coerce string 'list) nil))
			   nil))))))


(defun mailto-host (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((eq (rimuovi_special2 (coerce string 'list) nil) nil) nil)
	((eq (rimuovi_mailto_host
	      (rimuovi_special2 (coerce string 'list) nil) nil)
	     nil)
	 nil)
	((eq (check_id_mailto_host (coerce string 'list)) 1)
	 (list-to-string (rimuovi_mailto_host
			  (rimuovi_special2 (coerce string 'list) nil)
			  nil)))))


;;ZOS
;;con rimuovi_special2 ho gia' in mano la stringa del path
;;se ho ( e ) devo dividere in id44 e id8,
;;altrimenti ho solo id44

;;flag indica se  è il primo char: 0 = si, 1 = no
(defun id8 (list flag)
  (cond ((null list) t)
	((> (list-length list) 8) nil)
	((and (not (alpha-char-p (car list)))
	      (= flag 0))
	 nil)
	((and (alpha-char-p (car list))
	      (= flag 0))
	 (id8 (rest list) 1))
	((not (alphanumericp (car list))) nil)
	(t (id8 (rest list) 1))))


;;controllo . (rispetto a host ammette punti consecutivi)
(defun check_dot_id44 (list result)
  (cond ((null list) result)
	((eq (car (last list)) #\.) nil)
	((eq (car list) #\.) (check_dot_id44 (rest list) result))
	(t (check_dot_id44 (rest list) (add (car list) result)))))


(defun id44 (list flag)
  (cond ((null list) t)
	((> (list-length list) 44) nil)
	((eq (check_dot_id44 list nil) nil) nil)
	((and (eq (car list) #\.)
	      (= flag 0))
	 nil)
	((and (not (alpha-char-p
		    (car
		     (invertiLista
		      (check_dot_id44 list nil)))))
	      (= flag 0))
	 nil)
	((and (alpha-char-p
	       (car
		(invertiLista
		 (check_dot_id44 list nil))))
	      (= flag 0))
	 (id44 (rest list) 1))
	((not (alphanumericp (car
			      (invertiLista
			       (check_dot_id44 list nil)))))
	 nil)
	(t (id44 (rest list) 1))))


(defun presenza_id8 (list)
  (cond ((null list) nil)
	((not (and (member #\( list)
		   (member #\) list)))
	 nil)
	((and (member #\( list)
	      (member #\) list)
	      (eq (car list) #\()
	      (not (eq (cadr list) #\)))
	      (equal (last list) '(#\))))
	 t)
	(t (presenza_id8 (rest list)))))

;;scompongo id8 da id44
(defun scomponi_id44 (list result)
  (cond ((null list) nil)
	((eq (car list) #\() result)
	(t (scomponi_id44 (rest list) (add (car list) result)))))

;;prima di usare la funzione serve invertiLista,
;;e parte da rest(invertiLista list) perche' la testa e' )
(defun scomponi_id8 (list result)
  (cond ((null list) nil)
	((eq (car list) #\() result)
	(t (scomponi_id8 (rest list) (add (car list) result)))))


(defun zos (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((eq (coerce (path string) 'list) nil) nil)
	((and (eq (presenza_id8
		   (coerce (path string) 'list))
		  nil)
	      (eq (id44 (coerce (path string) 'list) 0) t))
	 (list-to-string (coerce (path string) 'list)))
	((and (eq (presenza_id8
		   (coerce (path string) 'list))
		  t)
	      (eq (id44
		   (invertiLista
		    (scomponi_id44
		     (coerce (path string) 'list) nil))
		   0)
		  t)
	      (eq (id8
		   (scomponi_id8
		    (rest
		     (invertiLista
		      (coerce (path string) 'list)))
		    nil)
		   0)
		  t))
	 (list-to-string (coerce (path string) 'list)))))


;;;userinfo

;; ritorna 1 se presente @, 0 altrimenti
(defun presenzaUserinfo (list)
  (cond ((null list) '())
	((member #\@ list) 1)
	(t 0)))


(defun rimuovi_userinfo1 (list result)
  (cond ((eq (presenzaUserinfo list) 0) result)
	((eq (car list) #\@) result)
	(t (rimuovi_userinfo1 (rest list) (add (car list) result)))))


(defun rimuovi_userinfo2 (list result)
  (cond ((null list) result)
	((and (eq (car list) #\/)
	      (eq (cadr list) #\/))
	 result)
	(t (rimuovi_userinfo2 (rest list) (add (car list) result)))))


(defun check_id_userinfo (list)
  (identificatori (rimuovi_userinfo2
		   (rimuovi_userinfo1 list nil) nil)
		  '(#\/ #\? #\# #\@ #\:)))


(defun userinfo (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((eq (rimuovi_userinfo2
	      (rimuovi_userinfo1 (coerce string 'list) nil) nil)
	     nil)
	 nil)
	((and (eq (presenzaHost (coerce string 'list)) 1)
	      (eq (host string) nil))
	 nil)
	((eq (check_id_userinfo (coerce string 'list)) 1)
	 (list-to-string (rimuovi_userinfo2
			  (rimuovi_userinfo1
			   (coerce string 'list) nil)
			  nil)))))


;;host
;; tra @ e : oppure dopo // se non c'e' @

;; ritorna 1 se presente ://, 0 altrimenti
(defun presenzaHost (list)
  (cond ((null list) 0)
	((and (eq (car list) #\:)
	      (eq (cadr list) #\/)
	      (eq (caddr list) #\/)
	      (not (eq (cadddr list) #\/)))
	 1)
	(t (presenzaHost (rest list)))))


;;mi fermo se trovo / e non fa parte di //
;;(per saltare controllo del // uso un flag, 0 se non fa parte // 1 altrimenti)
;;oppure se trovo : e dopo ho digit
(defun rimuovi_host1 (list result flag)
  (cond ((null list) result)
	((or (and (eq (car list) #\/)
		  (not (eq (cadr list) #\/))
		  (> flag 0))
	     (and (eq (car list) #\:)
		  (isNum (cadr list))))
	 result)  
	((and (eq (car list) #\/)
	      (eq (cadr list) #\/))
	 (rimuovi_host1 (rest (rest list))
			(add (cadr list) (add (car list) result))
			(+ 1 flag)))
	(t (rimuovi_host1 (rest list) (add (car list) result) flag))))


;;rimuove dalla lista la parte di scheme prelevata
(defun rimuovi_host2 (list result)
  (cond ((eq (presenzaHost (invertiLista list)) 0) result)
	((and (eq (car list) #\/)
	      (eq (cadr list) #\/)
	      (eq (caddr list) #\:))
	 result)
	(t (rimuovi_host2 (rest list) (add (car list) result)))))


;;tolgo eventuale userinfo
(defun rimuovi_host3 (list result)
  (cond ((null list) result)
	((eq (presenzaUserinfo list) 0)  list)
	((eq (car  list) #\@) (app (add (rest list) result)))
	(t (rimuovi_host3 (rest list) result))))


;;controllo .
(defun check_dot (list result)
  (cond ((null list) result)
	((and (eq (car list) #\.) (null result)) nil)
	((eq (car (last list)) #\.) nil)
	((and (eq (car list) #\.)
	      (eq (cadr list) #\.))
	 nil)
	((eq (car list) #\.) (check_dot (rest list) result))
	(t (check_dot (rest list) (add (car list) result)))))


;;controllo caratteri host
(defun check_id_host (list)
  (identificatori (check_dot
		   (rimuovi_host3
		    (rimuovi_host2 (rimuovi_host1 list nil 0) nil)
		    nil)
		   nil)
		  '(#\. #\/ #\? #\# #\@ #\:)))


;;effettuo controllo su IP (ma inutile perchè IP non valido
;;viene accettato dalla grammatica dell'host)


;;con questo ho l'ip
(defun ottieni_ip (string)
  (rimuovi_host3 (rimuovi_host2
		  (rimuovi_host1 (coerce string 'list) nil 0) nil)
		 nil))


;;rimuovo i primi 3 numeri
(defun ip1 (list result)
  (cond ((null list) result)
	((eq (car (last list)) #\.) nil)
	((eq (car list) #\.) result)
	(t (ip1 (rest list) (add (car list) result)))))


;;ottengo i restanti 9 numeri
(defun rest_ip1 (list result)
  (cond ((null list) result)
	((eq (car (last list)) #\.) nil)
	((eq (car list) #\.) (app (add (rest list) result)))
	(t (rest_ip1 (rest list)  result))))


(defun ip2 (list result)
  (ip1 (rest_ip1 list result) result))


(defun rest_ip2 (list result)
  (rest_ip1 (rest_ip1 list result) result))


(defun ip3 (list result)
  (ip1 (rest_ip2 list result) result))


(defun rest_ip3 (list result)
  (rest_ip1 (rest_ip2 list result) result))


(defun ip4 (list result)
  (ip1 (rest_ip3 list result) result))


;;controllo che ogni terzetto sia compreso tra 0 e 255
(defun value_ip (list)
  (cond ((null list) nil)
	((or (> (parse-integer (list-to-string (invertiLista list))) 255)
	     (< (parse-integer (list-to-string (invertiLista list))) 0))
	 nil)
	(t)))  


;;controllo che ip sia formato da 4 blocchi da tre cifre
(defun length_ip (list)
  (cond ((null list) nil)
	((or (not (eq (list-length (ip1 list nil)) 3))
	     (not (eq (list-length (ip2 list nil)) 3))
	     (not (eq (list-length (ip3 list nil)) 3))
	     (not (eq (list-length (ip4 list nil)) 3)))
	 nil)
	(t)))


(defun ip (list)
  (cond ((null list) nil)
	((eq (length_ip list) nil) nil)
	((or (eq (value_ip (ip1 list nil)) nil)
	     (eq (value_ip (ip2 list nil)) nil)
	     (eq (value_ip (ip3 list nil)) nil)
	     (eq (value_ip (ip4 list nil)) nil))
	 nil)
	(t)))


(defun host (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((eq (rimuovi_host3
	      (rimuovi_host2
	       (rimuovi_host1 (coerce string 'list) nil 0) nil)
	      nil)
	     nil)
	 nil)
	((eq (check_dot
	      (rimuovi_host3
	       (rimuovi_host2
		(rimuovi_host1 (coerce string 'list) nil 0) nil)
	       nil)
	      nil)
	     nil)
	 nil)
	((eq (ip (ottieni_ip string)) t)
	 (list-to-string (ottieni_ip string)))
	((eq (check_id_host (coerce string 'list)) 1)
	 (list-to-string (rimuovi_host3
			  (rimuovi_host2
			   (rimuovi_host1 (coerce string 'list) nil 0) nil)
			  nil)))))




;;port --> se ho : seguito da un numero prendo il resto della stringa
(defun rimuovi_port1 (list result)
  (cond ((null list) result)
	((and (eq (car list) #\:)
	      (isNum (cadr list)))
	 (app (add (rest list) result)))
	(t (rimuovi_port1 (rest list) result))))


;; ricavo la porta (ma al contrario)
(defun rimuovi_port2 (list result)
  (cond ((null list) result)
	((and (isNum (car list))
	      (not (isNum (cadr list))))
	 (add (car list) result))
	((isNum (car list))
	 (rimuovi_port2 (rest list) (add (car list) result)))
	(t (rimuovi_port2 (rest list) result))))


(defun port (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((or (eq (scheme string) nil)
	     (and (eq (presenzaHost (coerce string 'list)) 1)
		  (eq (host string) nil)))
	 nil)
	((eq (rimuovi_port2
	      (rimuovi_port1 (coerce string 'list) nil) nil)
	     nil)
	 80)
	((parse-integer
	  (coerce
	   (invertiLista
	    (rimuovi_port2
	     (rimuovi_port1 (coerce string 'list) nil) nil))
	   'string)))))


;;path

;;controllo presenza del path (utilizzo in uri-parse)
(defun presenzaPath (list flag)
  (cond ((null list) flag)
	((and (eq (car list) #\/)
	      (eq (cadr list)#\/)
	      (= flag 0))
	 (presenzaPath (rest list) (+ 1 flag)))
	((and (eq (car list) #\/)
	      (eq (cadr list) #\/) 
	      (> flag 0))
	 nil)
	((and (eq (cadr list) #\/)
	      (not (eq (caddr list) nil))
	      (> flag 0))
	 2)
	((and (eq (car list) #\/)
	      (or (eq (cadr list) nil)
		  (member (cadr list) '(#\/ #\? #\# #\@ #\:)))
	      (= flag 0))
	 nil)
        ((and (eq (car list) #\/)
	      (not (eq (cadr list) #\/))
	      (= flag 0))
	 2)
	(t (presenzaPath (rest list) flag))))

;;path --> prendo tutto quello che trovo dopo /
;;(per saltare controllo del // uso un flag, 0 se non c'e' // 1 altrimenti)
(defun rimuovi_path1 (list result flag)
  (cond ((null list) result)
	((and (eq (car list) #\/)
	      (eq (cadr list) #\/)
	      (= flag 0))
	 (rimuovi_path1 (rest list) result (+ 1 flag)))

	((and (eq (car list) #\/)
	      (eq (cadr list)#\/) 
	      (> flag 0))
	 nil)
	((and (eq (cadr list) #\/)
	      (> flag 0))
	 (rest (app (add (rest list) result))))
	((and (eq (car list) #\/)
	      (not (eq (cadr list) #\/))
	      (= flag 0))
	 (app (add (rest list) result)))
	(t (rimuovi_path1 (rest list) result flag))))


;;se non ho ne ? ne # prendo tutto, altrimenti mi fermo a primo ? o al primo #
(defun rimuovi_path2 (list result)
  (cond ((null list) result)
	((not (or (member #\? list)
		  (member #\# list)))
	 (invertiLista list))
	((or (eq (car list) #\?)
	     (eq (car list) #\#))
	 result)
	(t (rimuovi_path2 (rest list) (add (car list) result)))))


;;controllo / interni
(defun check_slash (list result)
  (cond ((null list) result)
	((eq (car (last list)) #\/) nil)
	((and (eq (car list) #\/) (eq (cadr list) #\/)) nil)
	((eq (car list) #\/) (check_slash (rest list) result))
	(t (check_slash(rest list) (add (car list) result)))))


;;controllo caratteri path
(defun check_id_path (list)
  (identificatori (check_slash
		   (invertiLista
		    (rimuovi_path2
		     (rimuovi_path1 list nil 0) nil))
		   nil)
		  '(#\/ #\? #\# #\@ #\:)))


;;path
(defun path (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((or (eq (scheme string) nil)
	     (and (eq (presenzaHost (coerce string 'list)) 1)
		  (eq (host string) nil)))
	 nil)
	((eq (rimuovi_path1 (coerce string 'list) nil 0) nil) nil)
	((eq (rimuovi_path2
	      (rimuovi_path1
	       (coerce string 'list) nil 0)
	      nil)
	     nil)
	 nil)
	((eq (check_slash
	      (invertiLista
	       (rimuovi_path2
		(rimuovi_path1 (coerce string 'list) nil 0) nil))
	      nil)
	     nil)
	 nil)
	((eq (check_id_path (coerce string 'list)) 1)
	 (list-to-string (invertiLista
			  (rimuovi_path2
			   (rimuovi_path1
			    (coerce string 'list) nil 0)
			   nil))))))


;;query


;;devo avere / e ?
;;prendo tutto quello che trovo dopo /
;;(per saltare controllo del // uso un flag, 0 se non c'e' // 1 altrimenti)
(defun rimuovi_query1 (list result flag)
  (cond ((null list) result)
	((and (eq (car list) #\/)
	      (eq (cadr list) #\/)
	      (= flag 0))
	 (rimuovi_query1 (rest list) result (+ 1 flag)))
	((and (eq (car list) #\/)
	      (eq (cadr list) #\/)
	      (> flag 0))
	 nil)
	((and (eq (cadr list) #\/)
	      (> flag 0))
	 (rest (app (add (rest list) result))))
	((and (eq (car list) #\/)
	      (not (eq (cadr list) #\/))
	      (= flag 0))
	 (app (add (rest list) result)))
	(t (rimuovi_query1 (rest list) result flag))))


;;prendo quello che trovo dopo ? se c'e'
(defun rimuovi_query2 (list result)
  (cond ((null list) result)
	((eq (car list) #\?) (app (add (rest list) result)))
	(t (rimuovi_query2 (rest list) result))))


;;tolgo eventuale fragment, fermandomi al #
(defun rimuovi_query3 (list result)
  (cond ((null list) result)
	((eq (car list) #\#) result)
	(t (rimuovi_query3 (rest list) (add (car list) result)))))


;;controllo caratteri query
(defun check_id_query (list)
  (identificatori (invertiLista
		   (rimuovi_query3
		    (rimuovi_query2
		     (rimuovi_query1 list nil 0) nil)
		    nil))
		  '(#\#)))


;;query
(defun query (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((or (eq (scheme string) nil)
	     (and (eq (presenzaHost (coerce string 'list)) 1)
		  (eq (host string) nil)))
	 nil)
	((eq (rimuovi_query1 (coerce string 'list) nil 0) nil) nil)
	((eq (invertiLista
	      (rimuovi_query3
	       (rimuovi_query2
		(rimuovi_query1 (coerce string 'list) nil 0) nil)
	       nil))
	     nil)
	 nil)
	((eq (check_id_query (coerce string 'list)) 1)
	 (list-to-string (invertiLista
			  (rimuovi_query3
			   (rimuovi_query2
			    (rimuovi_query1
			     (coerce string 'list) nil 0)
			    nil)
			   nil))))))


;;fragment
;;devo avere / e #
;;prendo tutto quello che trovo dopo /
;;(per saltare controllo del // uso un flag, 0 se non c'e' // 1 altrimenti)
(defun rimuovi_fragment1 (list result flag)
  (cond ((null list) result)
	((and (eq (car list) #\/)
	      (eq (cadr list) #\/)
	      (= flag 0))
	 (rimuovi_fragment1 (rest list) result (+ 1 flag)))
	((and (eq (car list) #\/)
	      (eq (cadr list) #\/)
	      (> flag 0))
	 nil)
	((and (eq (cadr list) #\/)
	      (> flag 0))
	 (rest (app (add (rest list) result))))
	((and (eq (car list) #\/)
	      (not (eq (cadr list) #\/))
	      (= flag 0))
	 (app (add (rest list) result)))
	(t (rimuovi_fragment1 (rest list) result flag))))


;;prendo tutto quello che trovo dopo # se c'e'
(defun rimuovi_fragment2 (list result)
  (cond ((null list) result)
	((eq (car list) #\#) (app (add (rest list) result)))
	(t (rimuovi_fragment2 (rest list) result))))


;;fragment
(defun fragment (string)
  (cond ((eq (coerce string 'list) nil) nil)
	((or (eq (scheme string) nil)
	     (and (eq (presenzaHost (coerce string 'list)) 1)
		  (eq (host string) nil)))
	 nil)
	((eq (rimuovi_fragment1 (coerce string 'list) nil 0) nil) nil)
	((eq (rimuovi_fragment2
	      (rimuovi_fragment1
	       (coerce string 'list) nil 0)
	      nil)
	     nil)
	 nil)
	((list-to-string (rimuovi_fragment2
			  (rimuovi_fragment1
			   (coerce string 'list) nil 0)
			  nil)))))


;;controllo query-frag
(defun check_qf (list)
  (cond ((null list) t)
	((and (eq (car (last list)) #\?)
	      (not (member #\# list))
	      (not (member #\? (rest (invertiLista list)))))
	 nil)
	((and (eq (car (last list)) #\#)
	      (not (member #\# (rest (invertiLista list)))))
	 nil)
	(t)))


;;uri-parse
;;controllo se uri e' valido prima di creare la struttura
;;prima parte controlla presenza dei campi obbligatori negli scheme normali
(defun uri-parse (string)
  (cond ((or (eq (scheme string) nil)
	     (and (not (string-equal (scheme string) "fax"))
		  (not (string-equal (scheme string) "tel"))
		  (not (string-equal (scheme string) "news"))
		  (not (string-equal (scheme string) "mailto"))
		  (eq (presenzaHost (coerce string 'list)) 1)
		  (eq (host string) nil)))
	 (error "URI non valido"))
	
	((and (not (string-equal (scheme string) "fax"))
	      (not (string-equal (scheme string) "tel"))
	      (not (string-equal (scheme string) "news"))
	      (not (string-equal (scheme string) "mailto"))
	      (eq (presenzaUserinfo (coerce string 'list)) 1)
	      (eq (userinfo string) nil))
	 (error "URI non valido"))
	
	;;controlla presenza path
	((and (not (string-equal (scheme string) "fax"))
	      (not (string-equal (scheme string) "tel"))
	      (not (string-equal (scheme string) "news"))
	      (not (string-equal (scheme string) "mailto"))
	      (eq (presenzaPath (coerce string 'list) 0) 2)
	      (eq (path string) nil))
	 (error "URI non valido"))
	;;controlla validita query e fragment
	((and (not (string-equal (scheme string) "fax"))
	      (not (string-equal (scheme string) "tel"))
	      (not (string-equal (scheme string) "news"))
	      (not (string-equal (scheme string) "mailto"))
	      (or (eq (presenzaPath (coerce string 'list) 0) 2)
		  (eq (check_qf
		       (rimuovi_path1 (coerce string 'list) nil 0))
		      nil))
	      (or (eq (presenzaPath (coerce string 'list) 0) nil)
		  (eq (check_qf (coerce string 'list)) nil)))
	 (error "URI non valido"))

	;;controlla validita' scheme speciali
	((and (not (eq (rimuovi_special2 (coerce string 'list) nil) nil))
	      (or (and (string-equal (scheme string) "fax")
		       (eq (tel-fax string) nil))
		  (and (string-equal (scheme string) "tel")
		       (eq (tel-fax string) nil))
		  (and (string-equal (scheme string) "news")
		       (eq (news string) nil))
		  (and (string-equal (scheme string) "mailto")
		       (eq (presenzaUserinfo (coerce string 'list)) 0)
		       (eq (tel-fax string) nil))
		  (and (string-equal (scheme string) "mailto")
		       (eq (presenzaUserinfo (coerce string 'list)) 1)
		       (eq (mailto-user string) nil))
		  (and (string-equal (scheme string) "mailto")
		       (eq (presenzaUserinfo (coerce string 'list)) 1)
		       (eq (mailto-host string) nil))
		  (and (string-equal (scheme string) "zos")
		       (eq (zos string) nil))))
       	 (error "URI non valido"))	   
	(t (uri-structure string))))



;;distinguo i controlli da svolgere tra scheme speciali e non
(defun check_user (string)
  (cond ((or (string-equal (scheme string) "tel")
	     (string-equal (scheme string) "fax"))
	 (tel-fax string))
	((and (string-equal (scheme string) "mailto")
	      (eq (presenzaUserinfo (coerce string 'list)) 0))
	 (tel-fax string))
	((and (string-equal (scheme string) "mailto")
	      (eq (presenzaUserinfo (coerce string 'list)) 1))
	 (mailto-user string))
	(t (userinfo string))))


(defun check_host (string)
  (cond ((string-equal (scheme string) "news")
	 (news string))
	((and (string-equal (scheme string) "mailto")
	      (eq (presenzaUserinfo (coerce string 'list)) 1))
	 (mailto-host string))
	(t (host string))))


(defun check_path (string)
  (cond ((string-equal (scheme string) "zos")
	 (zos string))
	(t (path string))))


;;stampa
(defun uri-display (uri-structure &optional stream)
  (cond ((streamp stream)
	 (princ  "Scheme:   " stream)
	 (princ (uri-scheme uri-structure) stream)
	 (fresh-line stream)
	 (princ "Userinfo: " stream)
	 (princ (uri-userinfo uri-structure) stream)
	 (fresh-line stream)
	 (princ "Host:     " stream)
	 (princ (uri-host uri-structure) stream)
	 (fresh-line stream)
	 (princ "Port:     " stream)
	 (princ (uri-port uri-structure) stream)
	 (fresh-line stream)
	 (princ "Path:     " stream)
	 (princ (uri-path uri-structure) stream)
	 (fresh-line stream)
	 (princ "Query:    " stream)
	 (princ (uri-query uri-structure) stream)
	 (fresh-line stream)
	 (princ "Fragment: " stream)
	 (princ (uri-fragment uri-structure) stream)
	 (fresh-line stream))
	(t (stampa uri-structure))))

(defun stampa (uri-structure)
  (princ "Scheme:   ")
  (princ (uri-scheme uri-structure))
  (fresh-line)
  (princ "Userinfo: ")
  (princ (uri-userinfo uri-structure))
  (fresh-line)
  (princ "Host:     ")
  (princ (uri-host uri-structure))
  (fresh-line)
  (princ "Port:     ")
  (princ (uri-port uri-structure))
  (fresh-line)
  (princ "Path:     ")
  (princ (uri-path uri-structure))
  (fresh-line)
  (princ "Query:    ")
  (princ (uri-query uri-structure))
  (fresh-line)
  (princ "Fragment: ")
  (princ (uri-fragment uri-structure))
  (fresh-line))


;;creo la struttura
(defstruct uri 
  scheme 
  userinfo
  host
  port
  path
  query
  fragment
  )


(defun uri-structure(string)
  (make-uri :scheme (scheme string)
	    :userinfo (check_user string)	    
	    :host (check_host string)
	    :port (port string)
	    :path (check_path string)
	    :query (query string)
	    :fragment (fragment string)))
