## Entorno:

    Apache2


## Requisitos:

    Presentación: explicar quiénes somos, qué ofrecemos y dónde organizamos actividades,
    con la identidad de Punto de Juego.
	Actividades: mostrar juego, descripción, fecha, municipio, lugar, plazas y estado de encuentros y torneos.
	Participantes: consultar y, en las fases correspondientes, gestionar las inscripciones.
	Torneos: mostrar rondas y enfrentamientos presenciales, registrar resultados y calcular clasificaciones.
	Datos: conservar la información cuando se cierre la aplicación o se reinicien los servicios.
	Funcionamiento: desplegar los componentes que requiere cada funcionalidad y verificar su comunicación.
	Mantenimiento: disponer de documentación que permita reproducir el despliegue y diagnosticar incidencias.

## Procedimiento:

    Creacion de las evidencias.


	Punto Extra (Comandos usados):

        sudo ln -s "/home/joel/Escritorio/Desplegament/AEA2/Punto-De-Juego/portal" "/var/www/html/portal" && sudo chmod o+x /home/joel /home/joel/Escritorio /home/joel/Escritorio/Desplegament /home/joel/Escritorio/Desplegament/AEA2 /home/joel/Escritorio/Desplegament/AEA2/Punto-De-Juego /home/joel/Escritorio/Desplegament/AEA2/Punto-De-Juego/portal && sudo chmod -R o+r "/home/joel/Escritorio/Desplegament/AEA2/Punto-De-Juego/portal"

        systemctl status apache2 (lo que hace es mirar el proceso de apache en que estado esta ahora mismo)

        systemctl start apache2 (enciende el servicio de apache temporalmente hasta que se apague el ordenador)

        mv (para renombrar o mover cosas)

        cp -r (para hacer copias recursivas sin afectar al origen)


	Encargo 3:

		1. Organizar el trabajo y reconocer las piezas:
		Se ha integrado la nueva version del encargo 3 en el repositorio.
		La entrega anterior queda identificable con el tag "entrega-2" y con una copia del index.php antiguo en "portal/public/index-encargo2.php".
		Se han localizado las piezas: la carpeta publica es "portal/public", la conexion y el ranking estan en "portal/src/funciones.php" (db(), h() y classificacio()), las consultas estan en "portal/public/index.php" y en "portal/sql/03-consultas.sql", y el formulario de resultados en "portal/public/resultats.php".
		El ranking lo calcula PHP con classificacio(): victoria 3 puntos, empate 1 y derrota 0. No lo calcula MariaDB.

		2. Preparar el servidor de datos:
		2.1. Se instalaron los paquetes de Ubuntu con "sudo apt install -y mariadb-server mariadb-client". Galera-4 ya viene como dependencia de mariadb-server; no se configuro clustering. No se instalo phpMyAdmin.
		2.2. Se arranco el servicio con "systemctl start mariadb" y se configuro el arranque automatico con "systemctl enable mariadb". Estado: active y enabled.
		2.3. Configuracion identificada sin mover ni borrar datos: "/etc/mysql/mariadb.conf.d/50-server.cnf", bind-address 127.0.0.1, puerto 3306, datos en "/var/lib/mysql/" y socket "/run/mysqld/mysqld.sock". log_error esta vacio, por lo que los registros van al journal de systemd.
		2.4. Escucha local comprobada con "ss -ltnp | grep 3306" (127.0.0.1:3306). Acceso administrativo con "sudo mariadb": SELECT VERSION() devuelve 10.11.14-MariaDB.
		2.5. Se instalo "php8.3-mysql" para PHP-FPM 8.3, se reinicio FPM con "systemctl restart php8.3-fpm" y se verifico la extension por web con un archivo PHP temporal: "fpm-fcgi | pdo_mysql OK". El archivo temporal se borro.
		2.6. Funcion de los paquetes: mariadb-server es el motor y el servicio, mariadb-client es el cliente de terminal y php8.3-mysql es la extension pdo_mysql que usa el portal.

		3. Scripts SQL de la base de datos:
		Se crearon tres archivos separados dentro de "portal/sql/":

		3.1. "01-esquema.sql":
		Crea la base "puntdejoc" con utf8mb4 y las cinco tablas en este orden: jocs, activitats, inscripcions, rondes y partides. Primero las tablas referenciadas y despues las que dependen de ellas.
		Claves primarias en los cinco id, claves foraneas de activitats a jocs, de inscripcions y rondes a activitats, y las dos claves foraneas de partides a inscripcions.
		Restricciones: UNIQUE en jocs.nom, UNIQUE (activitat_id, alias) en inscripcions, UNIQUE (activitat_id, numero) en rondes, CHECK (places > 0), CHECK (numero > 0) y CHECK (participant_a <> participant_b). Todo NOT NULL menos "resultat", que admite NULL para partidas pendientes.

		3.2. "02-datos.sql":
		Carga los datos iniciales con los IDs exactos que espera el prototipo: 3 jocs, 3 activitats, 4 inscripcions (Aina, Biel, Cris y Dani en el torneo 2), 3 rondes y 6 partides. La partida 3 queda pendiente con resultat NULL.
		Al final añade una consulta con UNION ALL que comprueba los recuentos: 3, 3, 4, 3 y 6.

		3.3. "03-consultas.sql":
		Actividades abiertas con el nombre del juego; participantes del torneo de demostracion (id 2); partidas pendientes con la ronda y los dos alias (dos referencias a inscripcions); clasificacion inicial; UPDATE de la partida 3 a 'B' para que gane Cris; comprobacion de la partida y clasificacion final.
		La clasificacion inicial esperada es Aina 3, Cris 1, Dani 1 y Biel 0. Despues del UPDATE: Cris 4, Aina 3, Dani 1 y Biel 0.
		Al final se dejan cuatro pruebas de restricciones comentadas: FK inexistente, places 0, alias duplicado y partida contra uno mismo. Todas deben fallar y no se desactivan restricciones.

		3.4. Los scripts se probaron primero en una instancia temporal y despues en la base real de MariaDB. Se creo el usuario de lectura "portal_admin" con permisos solo SELECT sobre puntdejoc. La cuenta que preparo el esquema fue root (con sudo), distinta de la cuenta de lectura del portal.

		3.5. Comandos usados con los scripts:
		"mariadb < portal/sql/01-esquema.sql"
		"mariadb puntdejoc < portal/sql/02-datos.sql"
		"mariadb puntdejoc < portal/sql/03-consultas.sql"


## Configuraciones:

	Servidor de datos:
		Servicio "mariadb", active y enabled.
		Configuracion: "/etc/mysql/my.cnf" y "/etc/mysql/mariadb.conf.d/50-server.cnf".
		bind-address = 127.0.0.1, puerto 3306.
		Datos: "/var/lib/mysql/". Socket: "/run/mysqld/mysqld.sock".
		Registros: journal de systemd (log_error vacio).
		Version: 10.11.14-MariaDB-0ubuntu0.24.04.1.

	PHP:
		PHP-FPM 8.3.6, configuracion en "/etc/php/8.3/fpm/pool.d/www.conf".
		Apache usa proxy_fcgi, no mod_php. PHP_SAPI = fpm-fcgi.
		Extension pdo_mysql instalada con el paquete php8.3-mysql.

	Base de datos:
		Nombre: puntdejoc, juego de caracteres utf8mb4.
		Usuario de lectura del portal: portal_admin@127.0.0.1, solo SELECT sobre puntdejoc. El esquema lo preparo root con sudo.
		Scripts: portal/sql/01-esquema.sql, 02-datos.sql y 03-consultas.sql.

## Pruebas:

	### Objetivo
	Comprobar que el esquema se crea, que los datos iniciales se cargan con los IDs correctos y que las consultas y el UPDATE devuelven la clasificacion esperada.

	### Pasos
		1. Ejecutar 01-esquema.sql sobre una instancia de MariaDB vacia.
		2. Ejecutar 02-datos.sql y mirar la consulta de recuentos.
		3. Ejecutar 03-consultas.sql hasta la clasificacion inicial.
		4. Ejecutar el UPDATE de la partida 3 y repetir la clasificacion.
		5. Probar las cuatro inserciones invalidas, una por una, y guardar el error.

	### Resultado esperado
		Recuentos: 3 jocs, 3 activitats, 4 inscripcions, 3 rondes y 6 partides.
		Clasificacion inicial: Aina 3, Cris 1, Dani 1 y Biel 0.
		Despues del UPDATE: Cris 4, Aina 3, Dani 1 y Biel 0.
		Las cuatro inserciones invalidas deben fallar.

	### Resultado obtenido
		Los recuentos salieron 3, 3, 4, 3 y 6 tambien en la base real.
		Actividades abiertas: id 1 (Tarde de juegos, Juego de cartas) e id 3 (Torneo de damas, Damas).
		Participantes del torneo 2: Aina, Biel, Cris y Dani.
		Partidas pendientes: 3 (Aina-Cris, ronda 2), 4 (Biel-Dani, ronda 2), 5 (Aina-Dani, ronda 3) y 6 (Biel-Cris, ronda 3).
		Clasificacion inicial: Aina 3, Cris 1, Dani 1 y Biel 0.
		Tras el UPDATE de la partida 3 a 'B': Cris 4, Aina 3, Dani 1 y Biel 0.

	### Pruebas de restricciones (errores conservados)
		1. Referencia inexistente (joc_id 99): ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails (puntdejoc.activitats, CONSTRAINT activitats_ibfk_1 FOREIGN KEY (joc_id) REFERENCES jocs (id)).
		2. Plazas no positivas (places 0): ERROR 4025 (23000): CONSTRAINT CONSTRAINT_1 failed for puntdejoc.activitats.
		3. Alias duplicado en la actividad 2 (Aina): ERROR 1062 (23000): Duplicate entry '2-Aina' for key 'activitat_id'.
		4. Partida contra uno mismo (participant_a = participant_b = 1): ERROR 4025 (23000): CONSTRAINT CONSTRAINT_1 failed for puntdejoc.partides.
		Las cuatro inserciones se rechazaron. No se desactivaron restricciones y los recuentos finales siguen siendo 3, 3, 4, 3 y 6. Las sentencias vuelven a estar comentadas en 03-consultas.sql.

	### Repeticion en una base vacia
		1. Borrar la base de practicas (DROP DATABASE puntdejoc) o crear una base nueva vacia.
		2. Ejecutar 01-esquema.sql con la cuenta administrativa.
		3. Ejecutar 02-datos.sql: los INSERT llevan IDs explicitos, por lo que no se duplican registros.
		4. Ejecutar 03-consultas.sql para las consultas y las pruebas.
		El orden importa porque 02 y 03 dependen de las tablas creadas por 01.

	### Conclusion
		Los tres scripts funcionan en MariaDB y estan separados por fases. Las restricciones rechazan los cuatro datos invalidos y el proceso se puede repetir desde cero sin duplicar datos.

## Incidencias:

	- Apache cargaba "php_module" en lugar de "proxy_fcgi". Se corrigio con "a2dismod php8.3", "a2enmod proxy_fcgi", "a2enconf php8.3-fpm" y "systemctl restart apache2". Verificado con PHP_SAPI = fpm-fcgi.
	- La contraseña de root que paso el compañero no funciona con "mariadb -u root -p" (error 1698). El acceso administrativo se hace con "sudo mariadb". No se guarda contraseña en el repositorio.
	- La web mostraba "No se puede consultar la base de datos..." porque PHP-FPM no tenia las variables DB_*. Se corrigio en el punto 4 anadiendolas al pool y reiniciando FPM. Ya no aparece.
	- "git status" fallaba con "fatal: bad object HEAD" por objetos .git vacios. Se reparo apuntando "main" al commit valido y reconstruyendo el indice, sin borrar los archivos nuevos.

## Explicación individual:

	Los scripts estan separados porque cada fase hace una cosa distinta: 01 crea la estructura, 02 carga los datos y 03 ejecuta consultas y pruebas. Ejecutados en ese orden sobre una base vacia, se puede repetir el despliegue sin duplicar registros.

	El esquema empieza por jocs porque las demas tablas dependen de el; activitats depende de jocs; inscripcions y rondes dependen de activitats; y partides depende de rondes y de dos inscripciones distintas. Asi no hay errores de clave foranea al crear las tablas.

	Los IDs estan escritos a mano a proposito: el prototipo PHP busca el torneo con id 2 y la partida con id 3. Si cambiaran los IDs, la web no encontraria los datos.

	Las restricciones protegen los datos: UNIQUE evita alias repetidos en una misma actividad y numeros de ronda repetidos; CHECK impide plazas o numeros no positivos y que un participante juegue contra si mismo; las FK impiden referencias inexistentes. "resultat" permite NULL porque una partida puede estar pendiente.

	La consulta de clasificacion de SQL sirve para comprobar el calculo, pero la web calcula el ranking en PHP con classificacio(). Las cuatro inserciones invalidas estan comentadas para no alterar los datos: se ejecutaron una por una, se guardo el error y se volvieron a dejar comentadas.

## Punto 4 · Configuración y despliegue

	Cuenta de la aplicacion:
		Usuario: portal_admin@127.0.0.1.
		Permisos comprobados desde el cliente SQL con "mariadb -h 127.0.0.1 -u portal_admin -p": solo GRANT SELECT sobre puntdejoc y 6 partides.
		Contrasena: <CONTRASENA>, propia de este ordenador. No se guarda en el repositorio.

	Publicacion en Apache:
		DocumentRoot: /home/vboxuser/Documents/projectoAlicia/portal/public.
		Directorio con "Require all granted" en /etc/apache2/conf-available/puntdejoc-public.conf.
		El resto del proyecto queda fuera de la carpeta publica: /src/funciones.php y /sql/01-esquema.sql devuelven 404.
		Se mantiene proxy_fcgi para PHP-FPM 8.3.

	Variables del pool FPM (/etc/php/8.3/fpm/pool.d/www.conf):
		env[DB_HOST] = 127.0.0.1
		env[DB_PORT] = 3306
		env[DB_USER] = portal_admin
		env[DB_PASSWORD] = <CONTRASENA>
		env[ALLOW_LAB_WRITE] = 0
		No basta con export en una terminal: FPM es otro proceso.

	Comprobaciones:
		apache2ctl configtest y php-fpm8.3 -t: Syntax OK.
		Reinicio de php8.3-fpm y recarga de apache2.
		Web: PHP_SAPI = fpm-fcgi, pdo_mysql OK, DB_USER = portal_admin, ALLOW_LAB_WRITE = 0.
		http://127.0.0.1/index.php -> 200 y muestra el ranking (Aina, Cris).
		http://127.0.0.1/resultats.php -> 403.

## Punto 5 · Demostrar que funciona

	Las pruebas se hicieron en el orden del enunciado. Para cada una se anota resultado esperado, obtenido y explicacion. Al terminar, la partida 3 queda con resultat 'B' y el ranking con Cris 4, Aina 3, Dani 1 y Biel 0.

	1. Portal inicial
		Esperado: tres actividades visibles y clasificacion del torneo 2 con Aina 3 puntos (posicion 1), Cris 1 (posicion 2), Dani 1 (posicion 2) y Biel 0 (posicion 4).
		Obtenido: se puso la partida 3 a NULL y la web mostro Tarde de juegos, Liga de demostracion y Torneo de damas. La tabla salio Aina 3, Cris 1, Dani 1, Biel 0 con posiciones 1, 2, 2 y 4. La consulta SQL dio los mismos puntos.
		Explicacion: classificacio() recorre las partides del torneo 2 y solo suma puntos cuando resultat no es NULL. Al dejar la partida 3 pendiente, Cris pierde la victoria que tenia y Aina pasa a liderar. Los empates comparten posicion, por eso Cris y Dani son 2.

	2. Resultado desde SQL
		Esperado: la partida 3 pasa de pendiente a victoria B y, tras recargar, Cris lidera con 4 puntos sin modificar el PHP.
		Obtenido: al ejecutar el UPDATE de 03-consultas.sql la partida 3 quedo en B; la web mostro Cris 4, Aina 3, Dani 1 y Biel 0. "git status" estaba limpio antes y despues.
		Explicacion: los datos estan en MariaDB y la web los lee en cada peticion. El cambio se hace por SQL; el codigo PHP no se toca.

	3. Persistencia
		Esperado: tras reiniciar MariaDB y FPM, el resultado y el ranking se mantienen.
		Obtenido: "systemctl restart mariadb php8.3-fpm" dejo ambos servicios active; la partida 3 sigue en B y la web muestra Cris 4, Aina 3, Dani 1 y Biel 0.
		Explicacion: InnoDB guarda las tablas en /var/lib/mysql, en disco. FPM solo ejecuta PHP; no guarda los datos de la base.

	4. Permisos minimos
		Esperado: la cuenta web consulta pero no puede hacer UPDATE; la cuenta autorizada de practicas si.
		Obtenido: con portal_admin@127.0.0.1 desde 127.0.0.1 el UPDATE devolvio ERROR 1142 (42000): UPDATE command denied y la partida sigue en B. Con la cuenta autorizada el UPDATE a A funciono y despues se restauro a B.
		Explicacion: portal_admin solo tiene GRANT SELECT. Ademas ALLOW_LAB_WRITE=0 bloquea el formulario. Los cambios se hacen con la cuenta autorizada, no con la del portal.

	5. Restricciones
		Esperado: los cuatro datos invalidos se rechazan con causa identificada.
		Obtenido: joc_id 99 -> ERROR 1452 (FK); places 0 -> ERROR 4025 (CHECK); alias Aina repetido en la actividad 2 -> ERROR 1062 (UNIQUE); partida con participant_a = participant_b -> ERROR 4025 (CHECK). Los recuentos finales siguen siendo 3, 3, 4, 3 y 6.
		Explicacion: no se desactivaron restricciones. Cada error viene de la restriccion definida en 01-esquema.sql.

	6. Archivos protegidos
		Esperado: la URL publica no permite descargar src/funciones.php ni credenciales y resultats.php devuelve 403.
		Obtenido: /index.php -> 200; /resultats.php -> 403; /src/funciones.php, /sql/01-esquema.sql, /sql/02-datos.sql y /sql/03-consultas.sql -> 404. No aparece DB_PASSWORD en portal/public.
		Explicacion: el DocumentRoot de Apache es solo portal/public. Las credenciales viven en el pool de FPM, fuera del repositorio y marcadas como <CONTRASENA> en esta evidencia.

	7. Incidencia controlada
		Esperado: al detener MariaDB la web debe dar 503, los logs deben explicar la causa y al arrancar debe recuperarse.
		Obtenido: con "systemctl stop mariadb" la respuesta fue HTTP 503 con el mensaje "No se puede consultar la base de datos...". El log de Apache registro SQLSTATE[HY000] [2002] Connection refused y el journal de MariaDB mostro el apagado limpio de InnoDB. Tras "systemctl start mariadb" la web volvio a 200, la partida 3 sigue en B y el ranking es Cris 4, Aina 3, Dani 1 y Biel 0.
		Explicacion: index.php captura la PDOException, devuelve 503 y escribe el error en el log. Al restaurar el servicio, la siguiente peticion vuelve a conectar y muestra los datos persistentes.