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


	Encargo 2:

	2.1.2: 
		Descargamos el ZIP "02-php.zip" y lo revisamos antes de tocar nada. Dentro hay tres ficheros: README.md (instrucciones del prototipo), public/index.php (codigo PHP, que contiene el array de actividades y el bucle junto con la estructura HTML) y public/style.css (presentacion visual). El HTML no esta en un archivo separado: esta escrito dentro del index.php y es lo que el bucle rellena. La identidad visual del encargo 1 (colores claros, gris oscuro y acento salmón) se aplica con ese CSS.

	2.1.3: 
		El prototipo guarda las actividades en un array ($actividades) y un bucle foreach recorre ese array. Por cada elemento pinta un article con el titulo, la descripcion, la fecha, el municipio, el lugar, las plazas y el estado, usando h() para escapar el texto. Al anadir un elemento al array se genera otro bloque automaticamente, sin repetir el HTML de la plantilla.

	2.1.4:
		Nos repartimos el trabajo por encargos: cada uno prepara la parte de un encargo y despues lo revisamos entre todos. En el encargo 2 yo me encargue de la instalacion de PHP-FPM, de la conexion con Apache y de las pruebas de ejecucion.

		El criterio para integrar los cambios es terminar un apartado, hacer commit y push, y que los demas hagan pull. Asi las tres copias ejecutan la misma version.

	2.2.1:
		Apache 2.4.58 (Ubuntu 24.04), identificado con "apache2 -v". No habia instalaciones previas de PHP.

	2.2.3:
		Instalamos PHP-FPM con "apt install -y php-fpm php-mysql".
			Servicio: php8.3-fpm.
			Version: PHP 8.3.6 (fpm-fcgi).
			Configuracion: /etc/php/8.3/fpm/pool.d/www.conf.
			Punto de escucha: /run/php/php8.3-fpm.sock (user y group www-data).
		"php -v" por si solo no demuestra ejecucion web: la prueba se hizo por HTTP con PHP_SAPI = fpm-fcgi.

	2.2.4:
		Habilitamos los modulos de comunicacion de Apache con "a2enmod proxy proxy_fcgi" y "a2enconf php8.3-fpm". Verificado con "apache2ctl -M": aparecen proxy_module y proxy_fcgi_module. No es mod_php: estos modulos no ejecutan el codigo PHP, solo remiten la peticion al proceso FPM a traves del socket.

	2.2.5:
		La configuracion que viene en /etc/apache2/conf-available/php8.3-fpm.conf ya trae el FilesMatch para los .php con SetHandler "proxy:unix:/run/php/php8.3-fpm.sock|fcgi://localhost". El socket coincide con el "listen" del pool www.conf. FPM no se expone a la red: escucha solo en ese socket local de Unix.

	2.2.6:
		Los cambios fueron los paquetes instalados, los modulos y la conf de Apache habilitados, el DocumentRoot apuntando a portal/public y los permisos de lectura y ejecucion en la ruta. Antes de recargar comprobamos "apache2ctl configtest" y "php-fpm8.3 -t": Syntax OK. Despues "systemctl restart php8.3-fpm" y "systemctl reload apache2".

	2.3.1:
		Publicamos solo el contenido de public/ y dejamos la documentacion fuera de esa carpeta: el README, las evidencias y las paginas estaticas antiguas viven en el repositorio, no bajo DocumentRoot. El DocumentRoot de Apache apunta a /home/vboxuser/Documents/projectoAlicia/portal/public, asi que lo demas no se puede descargar por HTTP.

	2.3.2:
		La entrega estatica sigue identificable con el tag "entrega-2" y con las paginas index.html, activitats.html y torneig.html dentro de portal/, fuera de public/. Para que un index.html antiguo no oculte al index.php, el DocumentRoot apunta solo a portal/public. El nav mantiene los enlaces a las paginas de la entrega anterior.

	2.3.3:
		Aplicamos al index.php la identidad de Punto de Juego del encargo 1: el mismo CSS de colores claros, gris oscuro y acento salmón, y la navegacion con Inicio, Actividades y Torneo. La personalizacion se limito a los datos de la lista y al CSS; no reescribimos el bucle ni la funcion de escapado h().

	2.3.4:
		Anadi una tercera actividad a la lista del prototipo: "Monopoly Mataró - La ciudad es tu tablero", del tipo "Actividad de ciudad". El texto encaja con la idea del encargo 1 de llevar los juegos a situaciones reales de Mataró. Solo toque los datos de la lista, no el bucle ni h().

	2.3.5:
		Subimos los cambios con git push y los demas hicieron git pull, de forma que las tres copias ejecutan la misma version del portal. El tag "entrega-2" permite volver a la version anterior.


		Entrega y explicacion individual:

			1:
				El repositorio comun tiene la nueva version del portal en portal/public/, el README general actualizado con requisitos, estructura y despliegue, y las contribuciones identificables en el historial de Git con "git log" y el tag "entrega-2".

			2:
				Las evidencias Markdown de cada integrante estan en evidencias/pol.md y evidencias/joel.md, y las dos estan enlazadas desde el README general.

			3:
				El portal PHP quedo desplegado y funcionando en los tres ordenadores despues de que cada uno hiciera git pull de la version integrada.

			4:
				El usuario abre http://127.0.0.1/ y el navegador manda una peticion HTTP a Apache.
				Apache ve que es .php y, por proxy_fcgi, la pasa al socket /run/php/php8.3-fpm.sock.
				PHP-FPM interpreta index.php, recorre el array de actividades y genera el HTML.
				Apache recibe ese HTML, anade el CSS y devuelve la pagina completa al navegador.

			5:
				Para reproducir el despliegue hace falta:
				- Apache 2.4 con los modulos proxy y proxy_fcgi habilitados y la conf de PHP-FPM activada.
				- PHP 8.3-FPM en marcha, escuchando en /run/php/php8.3-fpm.sock.
				- Apuntar DocumentRoot a portal/public y dar permisos de lectura y ejecucion en toda la ruta.
				- Tener los servicios apache2 y php8.3-fpm activos y los archivos del repositorio en su sitio.

				Con ello ya podriamos reproducir el despliegue actual.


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


	Encargo 4:

		1. Preparar el entorno:
		Se instalo "openjdk-17-jdk-headless" y "tomcat10" con apt. El Java del servicio se comprobo con "sudo -u tomcat java -version": OpenJDK 17.0.21.1. Tomcat es 10.1.61, identificado con "dpkg -s tomcat10". Directorios: configuracion en /etc/tomcat10, despliegue en /var/lib/tomcat10/webapps y registros en /var/log/tomcat10.
		El conector se limito al equipo local anadiendo address="127.0.0.1" al Connector del puerto 8080 en /etc/tomcat10/server.xml. "ss -ltnp | grep 8080" confirma que solo escucha en 127.0.0.1:8080 con un proceso java.

		2. Conectar con MariaDB:
		Se creo la cuenta java_app@127.0.0.1 con SELECT sobre puntdejoc.* y UPDATE unicamente de resultat en partides. No se usa root y no se modifica la cuenta portal_admin del portal PHP.
		Las credenciales estan fuera del WAR, en /etc/tomcat10/Catalina/localhost/tornejos.xml, como entradas JNDI jdbcUrl, jdbcUser y jdbcPassword de tipo java.lang.String con override="false". El fichero es root:tomcat con modo 640 y no esta versionado.

		3. Desplegar el artefacto:
		Se descargo 04-java.zip y se incorporaron tornejos.war, README.md y THIRD-PARTY.md a la carpeta java/ del repositorio. El WAR se copio a /var/lib/tomcat10/webapps/tornejos.war y se reinicio Tomcat. http://127.0.0.1:8080/tornejos/ muestra torneos, rondas y partidas.
		El WAR no se copio en la raiz de Apache y no se configuro Apache como proxy de Tomcat: los dos servicios siguen separados.

		4. Colaborar con el portal PHP:
		Java escribe en la misma base que lee PHP. Al guardar un resultado desde Java, la siguiente peticion al portal PHP muestra el ranking actualizado sin volver a introducir el dato.
		Se añadio un enlace "Torneos (Java)" en el nav del portal PHP que apunta a http://127.0.0.1:8080/tornejos/ para acceder con un clic. Es solo una etiqueta <a>: no cambia la logica PHP ni el CSS, que sigue aplicando las mismas reglas "nav a" a los cuatro enlaces.



## Configuraciones:

	Encargo 2:
		Servicio web: apache2, Apache/2.4.58 (Ubuntu). DocumentRoot en /home/vboxuser/Documents/projectoAlicia/portal/public (conf /etc/apache2/sites-enabled/000-default.conf).
		Modulos: proxy_module y proxy_fcgi_module, habilitados con a2enmod proxy proxy_fcgi. La conf /etc/apache2/conf-available/php8.3-fpm.conf aplica SetHandler "proxy:unix:/run/php/php8.3-fpm.sock|fcgi://localhost" a los .php.
		Servicio PHP: php8.3-fpm, PHP 8.3.6 con SAPI fpm-fcgi. Pool en /etc/php/8.3/fpm/pool.d/www.conf, listen = /run/php/php8.3-fpm.sock, usuario www-data. No se expone a la red.
		Comprobaciones: apache2ctl -M, apache2ctl configtest y php-fpm8.3 -t (Syntax OK). Reinicio de php8.3-fpm y recarga de apache2.
		URL local: http://127.0.0.1/ y http://127.0.0.1/index.php (ambas 200, titulo "Punto de Juego").

	Encargo 3:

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

	Encargo 4:
		Java del servicio: OpenJDK 17.0.21.1, comprobado con "sudo -u tomcat java -version". Tomcat 10.1.61~us1-0ubuntu1~24.04.2.
		Servicio tomcat10, active. Conector en 127.0.0.1:8080 (address="127.0.0.1" en /etc/tomcat10/server.xml), no accesible desde otra maquina.
		Configuracion: /etc/tomcat10. Contexto: /etc/tomcat10/Catalina/localhost/tornejos.xml con jdbcUrl=jdbc:mariadb://127.0.0.1:3306/puntdejoc, jdbcUser=java_app y jdbcPassword=<CLAVE_JAVA>, tipo java.lang.String y override="false". Permisos root:tomcat 640. La clave real no se escribe en el repositorio ni en esta evidencia.
		Despliegue: /var/lib/tomcat10/webapps/tornejos.war y la carpeta tornejos expandida. Registros en /var/log/tomcat10/: catalina.out, localhost.2026-11-29.log y localhost_access_log.2026-11-29.txt.
		Cuenta MariaDB: java_app@127.0.0.1 con GRANT SELECT ON puntdejoc.* y GRANT UPDATE (resultat) ON puntdejoc.partides. Distinta de portal_admin.
		Artefacto versionado: java/tornejos.war. SHA256 6d3f2de0da6cb940daee139d019a32bba57f68dc35b735a87dbf5a7c3bdf062c.

## Pruebas:

	Encargo 2:

	### Objetivo (encargo 2)
	Comprobar que el portal PHP se genera en el servidor a traves de Apache y PHP-FPM, que la lista de actividades produce un bloque por elemento, que la hora cambia entre peticiones y que el navegador no recibe codigo PHP.

	### Pasos (encargo 2)
		1. Abrir http://127.0.0.1/index.php y mirar el codigo de la respuesta.
		2. Contar los bloques <article> y comprobar las tres actividades de la lista.
		3. Pedir dos veces la pagina con "curl -s" separadas por unos segundos y comparar la linea "Respuesta generada en el servidor".
		4. Buscar "<?php" en la respuesta HTTP recibida.
		5. Pedir http://127.0.0.1/ y comprobar que sirve el index.php previsto.
		6. Comprobar los modulos de Apache y la SAPI que ejecuta PHP.

	### Resultado esperado (encargo 2)
		Respuesta 200 con el CSS aplicado, tres <article> generados desde el array, dos horas distintas, cero etiquetas <?php en la respuesta y documento inicial igual que index.php.

	### Resultado obtenido (encargo 2)
		http://127.0.0.1/index.php devuelve 200 con el CSS de Punto de Juego. La pagina tiene 3 bloques <article>: Tarde de juegos, Liga de demostración y Monopoly Mataró - La ciudad es tu tablero. La linea "Respuesta generada en el servidor" dio 16:32:33 y, unos segundos despues, 16:32:35. "curl ... | grep -c '<?php'" devolvio 0. http://127.0.0.1/ devuelve 200 con <title>Punto de Juego</title>. Apache tiene proxy_module y proxy_fcgi_module; no aparece mod_php.

	### Conclusion (encargo 2)
		PHP-FPM genera el HTML en el servidor y Apache solo lo entrega junto con el CSS. Al anadir un elemento al array aparece otro bloque sin copiar la plantilla. La respuesta que recibe el navegador es HTML, no codigo PHP, y la hora distinta demuestra que la pagina se ejecuta en cada peticion.

	### Comandos utilizados (encargo 2)
		"lsb_release -a": identifica Ubuntu 24.04 para elegir los nombres de paquetes y servicios de esta distro.
		"apache2 -v": muestra la version instalada, Apache/2.4.58.
		"apt install -y php-fpm php-mysql": instala PHP-FPM y la extension de MySQL.
		"php-fpm8.3 -v": muestra PHP 8.3.6 y la SAPI fpm-fcgi.
		"apache2ctl -M": lista los modulos cargados y confirma que proxy_fcgi_module esta activo.
		"a2enmod proxy proxy_fcgi" y "a2enconf php8.3-fpm": habilitan la comunicacion entre Apache y FPM.
		"apache2ctl configtest" y "php-fpm8.3 -t": comprueban la sintaxis antes de recargar los servicios.
		"systemctl restart php8.3-fpm" y "systemctl reload apache2": aplican la configuracion nueva.
		"curl -s http://127.0.0.1/index.php": pide la pagina por HTTP para revisar la respuesta real, no el archivo local.
		"grep -c '<?php'": comprueba que el navegador no recibe codigo PHP.
		"git log" y "git tag -l": identifican las contribuciones y la version anterior.

	### Decisiones (encargo 2)
		Elegimos Apache + PHP-FPM con proxy_fcgi, y no mod_php ni el servidor integrado de PHP: es la integracion que pide el enunciado y deja PHP como proceso separado.
		FPM escucha solo en un socket local de Unix y no se expone a la red.
		Publicamos solo portal/public para que el codigo y la documentacion no se descarguen por HTTP.
		Conservamos el tag "entrega-2" para poder volver a la entrega estatica.
		La actividad nueva usa un texto coherente con la propuesta del encargo 1 y no cambia el bucle ni h().

	Encargo 3:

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

	Encargo 4:

	### Objetivo (encargo 4)
		Comprobar que Tomcat y Java funcionan en local, que la aplicacion lee y escribe en la base existente, que el cambio se refleja en PHP, que persiste tras reiniciar y que los permisos y los archivos protegidos funcionan.

	### Pasos (encargo 4)
		1. Arrancar Tomcat y comprobar servicio, puerto, versiones y contexto.
		2. Abrir el torneo 2 y contar rondas y partidas, registrando el estado inicial de la partida 3.
		3. Dejar la partida 3 pendiente, mirar el ranking en PHP, guardar una victoria del segundo jugador desde Java y volver a mirar el ranking.
		4. Reiniciar Tomcat y comprobar que el dato y el ranking siguen; comprobar que Apache y el portal PHP siguen funcionando.
		5. Pedir una ruta inexistente y buscar el 404 en el access log. Parar MariaDB, observar el fallo, localizarlo en los logs y arrancarlo de nuevo.
		6. Probar los permisos de java_app y pedir WEB-INF/web.xml por HTTP.
		7. Comprobar un torneo sin rondas y una URL con otro contexto.

	### Resultado esperado (encargo 4)
		Tomcat active en 127.0.0.1:8080, Java 17 y Tomcat 10.1; torneo 2 con 3 rondas y 6 partidas; partida 3 a 'B' y Cris 4 en PHP; dato conservado tras reiniciar Tomcat; 404 y 503 explicados en los logs; java_app puede actualizar resultat pero no borrar tablas; WEB-INF no descargable.

	### Resultado obtenido (encargo 4)
		1. "systemctl is-active tomcat10" devuelve active y "ss -ltnp | grep 8080" muestra [::ffff:127.0.0.1]:8080 con un proceso java. Java 17.0.21.1 y Tomcat 10.1.61. El pie de la aplicacion indica "Java 17.0.21.1 · Contexto /tornejos".
		2. Actividad 2 "Liga de demostración" en_curs; rondas 1, 2 y 3 con 2 partidas cada una y 6 article en la pagina Java. Estado inicial de la partida 3: 'B'.
		3. Se puso la partida 3 a NULL. El ranking PHP inicial fue Aina 3, Cris 1, Dani 1 y Biel 0. El POST desde Java devolvio 303 -> ?torneo=2&guardado=1; la partida quedo en 'B' y el ranking PHP paso a Cris 4, Aina 3, Dani 1 y Biel 0.
		4. Tras "systemctl restart tomcat10": tomcat10, apache2, php8.3-fpm y mariadb activos; HTTP Java 200 y HTTP PHP 200; la partida 3 sigue en 'B' y Cris sigue con 4 puntos.
		5. "GET /tornejos/no-existe" devuelve 404 y el access log registra: 127.0.0.1 - - [29/Nov/2026:14:37:20 +0100] "GET /tornejos/no-existe HTTP/1.1" 404 783. Al parar MariaDB la respuesta fue 503; localhost.2026-11-29.log registro "No se puede completar la operación de torneos" y "Caused by: java.net.ConnectException: Connection refused". Al arrancar MariaDB volvio el 200 y el dato seguia en 'B'.
		6. Con java_app el UPDATE de resultat funciono; "DROP TABLE partides" devolvio ERROR 1142 (42000) y la tabla sigue con 6 filas. "GET /tornejos/WEB-INF/web.xml" devuelve 404. No aparece jdbcPassword en java/, evidencias/ ni README.md.
		7. El torneo 3 muestra "Este torneo todavía no tiene partidas preparadas." y "GET /otro" devuelve 404.

	### Conclusion (encargo 4)
		Tomcat, Java y MariaDB colaboran con el portal PHP sin cambiar el esquema. Java tiene solo los permisos necesarios, los secretos quedan fuera del WAR y del repositorio, y un fallo controlado de MariaDB se diagnostica y se recupera.

## Incidencias:

	Encargo 2:
		- Sintoma: Apache cargaba "php_module" en lugar de "proxy_fcgi". Comprobacion: "apache2ctl -M" no mostraba proxy_fcgi_module. Correccion: "a2dismod php8.3", "a2enmod proxy proxy_fcgi", "a2enconf php8.3-fpm" y "systemctl restart apache2". Nueva prueba: PHP_SAPI = fpm-fcgi y la pagina se genero por HTTP con exito. Importante porque mod_php no es la integracion pedida y no usa el pool de FPM.
		- Riesgo detectado: un index.html antiguo podia ocultar el index.php. Comprobacion: "curl http://127.0.0.1/" podia devolver la pagina estatica. Correccion: apuntar el DocumentRoot solo a portal/public, dejar los html anteriores fuera de esa carpeta y comprobar que / sirve <title>Punto de Juego</title> generado por PHP.

	Encargo 3:
		- La contraseña de root que paso el compañero no funciona con "mariadb -u root -p" (error 1698). El acceso administrativo se hace con "sudo mariadb". No se guarda contraseña en el repositorio.
	- La web mostraba "No se puede consultar la base de datos..." porque PHP-FPM no tenia las variables DB_*. Se corrigio en el punto 4 anadiendolas al pool y reiniciando FPM. Ya no aparece.
	- "git status" fallaba con "fatal: bad object HEAD" por objetos .git vacios. Se reparo apuntando "main" al commit valido y reconstruyendo el indice, sin borrar los archivos nuevos.

	Encargo 4:
		- Sintoma: al detener MariaDB la aplicacion Java respondio 503. Comprobacion: el access log mostro "GET /tornejos/?torneo=2 HTTP/1.1" 503 y localhost.2026-11-29.log indico "No se puede completar la operación de torneos" con "Caused by: java.net.ConnectException: Connection refused". Correccion: "systemctl start mariadb" y nueva prueba: HTTP 200, partida 3 en 'B' y ranking Cris 4. La causa fue que JDBC no pudo abrir conexion con 127.0.0.1:3306 mientras el servicio estaba parado; no era un fallo del WAR ni de Tomcat.
		- Sintoma: "GET /tornejos/no-existe" devuelve 404. Comprobacion: linea en localhost_access_log.2026-11-29.txt con timestamp 29/Nov/2026:14:37:20 +0100 y tamano 783. No es una incidencia: confirma que Tomcat sirve solo el contexto /tornejos y que la peticion queda registrada.

## Explicación individual:

	Encargo 2:
		La diferencia entre codigo fuente, respuesta HTML y datos persistentes es clave. El codigo fuente es index.php, que contiene el array de actividades y el bucle foreach con h(). Ese archivo vive en el servidor y el navegador nunca lo recibe: por eso "grep -c '<?php'" sobre la respuesta HTTP da 0. La respuesta HTML es lo que PHP genera en cada peticion: los tres article ya rellenos y la hora del servidor; por eso dos respuestas tienen horas distintas. En este encargo todavia no hay datos persistentes: al recargar, la lista vuelve a salir del array del codigo. La persistencia en MariaDB llega en el encargo 3.

		El recorrido de la peticion es navegador -> Apache -> proxy_fcgi -> socket de FPM -> PHP interpreta index.php -> Apache junta el HTML con el CSS -> navegador. Apache no ejecuta PHP: mod_php no esta habilitado, solo pasa la peticion al proceso FPM.

	Encargo 3:

	Los scripts estan separados porque cada fase hace una cosa distinta: 01 crea la estructura, 02 carga los datos y 03 ejecuta consultas y pruebas. Ejecutados en ese orden sobre una base vacia, se puede repetir el despliegue sin duplicar registros.

	El esquema empieza por jocs porque las demas tablas dependen de el; activitats depende de jocs; inscripcions y rondes dependen de activitats; y partides depende de rondes y de dos inscripciones distintas. Asi no hay errores de clave foranea al crear las tablas.

	Los IDs estan escritos a mano a proposito: el prototipo PHP busca el torneo con id 2 y la partida con id 3. Si cambiaran los IDs, la web no encontraria los datos.

	Las restricciones protegen los datos: UNIQUE evita alias repetidos en una misma actividad y numeros de ronda repetidos; CHECK impide plazas o numeros no positivos y que un participante juegue contra si mismo; las FK impiden referencias inexistentes. "resultat" permite NULL porque una partida puede estar pendiente.

	La consulta de clasificacion de SQL sirve para comprobar el calculo, pero la web calcula el ranking en PHP con classificacio(). Las cuatro inserciones invalidas estan comentadas para no alterar los datos: se ejecutaron una por una, se guardo el error y se volvieron a dejar comentadas.

	Encargo 4:
		El recorrido Tomcat -> JDBC -> MariaDB empieza en el navegador, que pide http://127.0.0.1:8080/tornejos/. Tomcat recibe la peticion en el conector local del puerto 8080 y carga el contexto /tornejos desde /var/lib/tomcat10/webapps/tornejos.war. El JSP lee las tres entradas JNDI del fichero /etc/tomcat10/Catalina/localhost/tornejos.xml (jdbcUrl, jdbcUser y jdbcPassword). Con esos datos, MariaDB Connector/J abre una conexion JDBC contra jdbc:mariadb://127.0.0.1:3306/puntdejoc con la cuenta java_app. El controlador envia las sentencias SQL a MariaDB, que devuelve torneos, rondas y partidas; Tomcat pinta el HTML y lo entrega al navegador.

		Al guardar un resultado, el JSP comprueba primero el token CSRF de la sesion y, en el servidor, que el torneo este en curso y que los jugadores esten inscritos. Despues ejecuta un UPDATE sobre p.resultat con la cuenta java_app, que solo tiene permiso para esa columna. Tomcat responde 303 y la pagina se recarga.

		El cambio se ve en PHP porque Java y PHP comparten la misma base puntdejoc y la misma tabla partides, pero con cuentas distintas: java_app escribe resultat y portal_admin solo lee. El portal PHP calcula el ranking en cada peticion con classificacio(), asi que al pasar la partida 3 a 'B' Cris sube de 1 a 4 puntos sin tocar ni una linea de PHP. Tras reiniciar Tomcat el dato sigue porque MariaDB lo guarda en InnoDB en /var/lib/mysql; Tomcat solo ejecuta la aplicacion.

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

## Diagrama de servicios

```mermaid
flowchart LR
    N[Navegador] -->|HTTP :80| A[Apache 2.4]
    A -->|proxy_fcgi| F[PHP-FPM 8.3]
    F -->|PDO / pdo_mysql :3306| M[(MariaDB 10.11)]
    C[Cliente SQL mariadb] -->|127.0.0.1:3306| M
    D[(/var/lib/mysql)] --- M
```

Lectura del diagrama: el navegador solo habla HTTP con Apache. Apache pasa las peticiones PHP a FPM mediante `proxy_fcgi`. FPM conecta con MariaDB por TCP en `127.0.0.1:3306` usando `pdo_mysql`. El cliente SQL es otra vía: conecta directamente con MariaDB para preparar el esquema y cambiar datos. MariaDB guarda los datos en disco, en `/var/lib/mysql`.

Diagrama de servicios del encargo 4:

```mermaid
flowchart LR
    N2[Navegador] -->|HTTP 127.0.0.1:8080| T[Tomcat 10.1]
    T -->|contexto /tornejos| W[tornejos.war / JSP]
    W -->|lee| X[Configuracion JNDI externa al WAR]
    W -->|JDBC Connector/J :3306| M2[(MariaDB 10.11)]
    N3[Navegador] -->|HTTP :80| A2[Apache + PHP-FPM 8.3]
    A2 -->|SELECT :3306| M2
    M2 --- D2[(/var/lib/mysql)]
```

Lectura del encargo 4: Tomcat y Apache son dos entradas separadas al mismo MariaDB; Tomcat no esta detras de Apache y solo escucha en `127.0.0.1:8080`. El WAR toma la configuracion del fichero JNDI externo, usa JDBC con la cuenta `java_app` para leer y escribir en `puntdejoc`, y el portal PHP sigue leyendo con `portal_admin`. Como comparten la tabla `partides`, un UPDATE desde Java cambia el ranking que muestra PHP.

## Comprensión de la arquitectura

	Quien envia SQL:
		Hay dos emisores. PHP envia consultas de lectura desde el pool de FPM con la cuenta portal_admin (SELECT). La cuenta administrativa, desde el cliente SQL, envia el DDL de 01-esquema.sql, los INSERT de 02-datos.sql y el UPDATE de 03-consultas.sql. El navegador no envia SQL: con ALLOW_LAB_WRITE=0 la unica escritura web, resultats.php, devuelve 403.

	Cliente y servidor MariaDB:
		El servidor es el proceso mariadbd: escucha en 127.0.0.1:3306, gestiona las bases, las restricciones y los permisos, y guarda los datos en /var/lib/mysql. El cliente es el programa mariadb: solo envia sentencias y muestra respuestas. Estar en el mismo ordenador no los vuelve lo mismo: PHP usa el cliente PDO y el administrador usa el cliente de terminal, ambos contra el mismo servidor.

	Permisos que usa PHP:
		PHP usa DB_USER=portal_admin y DB_PASSWORD=<CONTRASENA> desde el pool FPM. Esa cuenta solo tiene GRANT SELECT sobre puntdejoc, comprobado con SHOW GRANTS desde 127.0.0.1. Por eso la web puede consultar el ranking pero no ejecutar el UPDATE: la prueba devolvio ERROR 1142.

	Por que el ranking se conserva tras reiniciar:
		Las partidas y sus resultados son filas de InnoDB en /var/lib/mysql, no variables de PHP ni del proceso FPM. Al reiniciar MariaDB los datos se vuelven a cargar desde disco; al reiniciar FPM solo se reinicia el intérprete. Por eso tras "systemctl restart mariadb php8.3-fpm" la partida 3 sigue en B y Cris sigue con 4 puntos sin tocar el codigo.

## Demostración individual

	La aplicacion funciona en este ordenador en http://127.0.0.1/index.php: muestra tres actividades y la clasificacion del torneo 2. La modificacion SQL que se refleja en la web es el UPDATE de la partida 3 a 'B' en 03-consultas.sql: antes Aina lideraba con 3 y Cris tenia 1; despues Cris lidera con 4 y Aina tiene 3. El archivo PHP no se cambio, solo se leyo la base de datos en la siguiente peticion. El desarrollo completo de la demostracion esta en el Punto 5.

## Fuentes

	Encargo 2:
		- Enunciado (copia local): /home/vboxuser/Downloads/todo(1)/Encargo 2 · Portal dinámico con PHP · DAW2.html.
		- Prototipo del equipo: /home/vboxuser/Downloads/todo(1)/02-php.zip y su README.md (public/index.php y public/style.css).
		- Teoria del modulo AEA2: 05-apache-php.html y la guia de instalacion de Ubuntu 24.04.
		- Documentacion oficial: https://httpd.apache.org/docs/2.4/ y https://www.php.net/manual/es/install.fpm.php.

	Encargo 3:
		- Enunciado del encargo 3 (copia local): /home/vboxuser/Downloads/todo(1)/Encargo 3 · Datos y clasificación · DAW2.html.
	- Prototipo y modelo de datos: /home/vboxuser/Downloads/todo(1)/03-bdd.zip. De ahi se leyo MODEL-DADES.md; no se añadio al repositorio.
	- SQL de creacion y datos iniciales: /home/vboxuser/Downloads/todo(1)/puntodejuego-sql-inicial.md.
	- Teoria del modulo AEA2: 05-apache-php.html y 06-mariadb.html.
	- Documentacion oficial: https://httpd.apache.org/docs/2.4/, https://www.php.net/manual/es/pdo.mysql.php y https://mariadb.com/kb/en/documentation/.
	- Evidencias del equipo: evidencias/joel.md y evidencias/pasos-companero.md.

	Encargo 4:
		- Enunciado (pagina del modulo): https://avazquezfpinf.github.io/daw2_0614/AEA2/encargo-4-java.html.
		- Paquete de la aplicacion: /home/vboxuser/Downloads/todo(1)/04-java.zip, con tornejos.war, README.md y THIRD-PARTY.md.
		- README del artefacto versionado: java/README.md y java/THIRD-PARTY.md, dentro del repositorio.
		- Teoria del modulo AEA2: tema 5 de Java y Tomcat.
		- Documentacion oficial: https://tomcat.apache.org/tomcat-10.1-doc/ y https://mariadb.com/kb/en/about-mariadb-connector-j/.