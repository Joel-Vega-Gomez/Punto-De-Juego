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

		3.4. Los scripts se probaron en una instancia temporal de MariaDB antes de dejarlos en el repositorio. Todavia no se han ejecutado sobre la base real ni se ha creado el usuario "portal_admin"; eso queda para el siguiente punto.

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
		Usuario de la aplicacion: portal_admin (pendiente de crear).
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
		Los recuentos y las dos clasificaciones coinciden con lo esperado en la instancia temporal de MariaDB.
		No se han ejecutado todavia sobre la base real, porque faltan la base "puntdejoc" y el usuario "portal_admin".

	### Conclusion
		Los tres scripts estan bien escritos y separados por fases. Queda ejecutarlos en la base real y documentar los errores de las cuatro restricciones.

## Incidencias:

	- Apache cargaba "php_module" en lugar de "proxy_fcgi". Se corrigio con "a2dismod php8.3", "a2enmod proxy_fcgi", "a2enconf php8.3-fpm" y "systemctl restart apache2". Verificado con PHP_SAPI = fpm-fcgi.
	- La contraseña de root que paso el compañero no funciona con "mariadb -u root -p" (error 1698). El acceso administrativo se hace con "sudo mariadb". No se guarda contraseña en el repositorio.
	- La web muestra "No se puede consultar la base de datos..." porque todavia no existen la base "puntdejoc" ni el usuario "portal_admin". Queda pendiente del siguiente punto.
	- "git status" fallaba con "fatal: bad object HEAD" por objetos .git vacios. Se reparo apuntando "main" al commit valido y reconstruyendo el indice, sin borrar los archivos nuevos.

## Explicación individual:

	Los scripts estan separados porque cada fase hace una cosa distinta: 01 crea la estructura, 02 carga los datos y 03 ejecuta consultas y pruebas. Ejecutados en ese orden sobre una base vacia, se puede repetir el despliegue sin duplicar registros.

	El esquema empieza por jocs porque las demas tablas dependen de el; activitats depende de jocs; inscripcions y rondes dependen de activitats; y partides depende de rondes y de dos inscripciones distintas. Asi no hay errores de clave foranea al crear las tablas.

	Los IDs estan escritos a mano a proposito: el prototipo PHP busca el torneo con id 2 y la partida con id 3. Si cambiaran los IDs, la web no encontraria los datos.

	Las restricciones protegen los datos: UNIQUE evita alias repetidos en una misma actividad y numeros de ronda repetidos; CHECK impide plazas o numeros no positivos y que un participante juegue contra si mismo; las FK impiden referencias inexistentes. "resultat" permite NULL porque una partida puede estar pendiente.

	La consulta de clasificacion de SQL sirve para comprobar el calculo, pero la web calcula el ranking en PHP con classificacio(). Las cuatro inserciones invalidas estan comentadas para no alterar los datos: se ejecutan una por una, se guarda el error y se dejan como estaban.