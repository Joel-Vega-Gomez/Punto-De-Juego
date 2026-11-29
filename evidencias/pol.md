## Entorno

    Ubuntu 24.04. Apache 2.4.58, PHP-FPM 8.3.6, MariaDB 10.11, Java 17 y Tomcat 10.1.61.

## Requisitos

    Presentación: explicar quiénes somos y qué ofrecemos con la identidad de Punto de Juego.

	Actividades: mostrar juego, descripción, fecha, municipio, lugar, plazas y estado.

	Participantes: consultar inscripciones.

	Torneos: mostrar rondas y partidas, registrar resultados y calcular clasificaciones.

	Datos: conservar la información al reiniciar los servicios.

	Funcionamiento: desplegar los componentes y comprobar que se comunican.

	Mantenimiento: documentar el despliegue y las incidencias.

## Procedimiento

	Encargo 1:
		1.1.3:
		La página estática la preparó mi compañero. Yo comprobé que Apache servía el HTML y el CSS.

		1.3.2:
		Las actividades y la identidad de Punto de Juego vienen de esa primera entrega.

		1.3.3 y 1.3.4:
		Los colores claros, el gris oscuro y el acento salmón son los que acordamos en el equipo.

		1.4:
		Apache 2.4.58 en Ubuntu 24.04. Servicio apache2, configuración /etc/apache2, raíz /var/www/html y registros en /var/log/apache2.

		1.5:
		Abrí la página, un archivo CSS y una ruta inexistente. El 404 aparece en el registro de Apache.

	Encargo 2:
		2.1.3:
		El array $actividades y el bucle foreach pintan un article por actividad con h(). Al añadir un elemento sale otro bloque sin copiar el HTML.

		2.1.4:
		Repartimos el trabajo por encargos. Integramos cada apartado cuando está terminado.

		2.2.1:
		Apache 2.4.58 en Ubuntu 24.04.

		2.2.3:
		Instalamos PHP-FPM 8.3.6. Servicio php8.3-fpm y socket /run/php/php8.3-fpm.sock.

		2.2.4:
		Activamos proxy y proxy_fcgi. Apache solo pasa la petición al servicio FPM; no es mod_php.

		2.2.5:
		Los .php se envían al socket con SetHandler. FPM no se expone a la red.

		2.2.6:
		Comprobamos la sintaxis con apache2ctl configtest y php-fpm8.3 -t antes de reiniciar.

		2.3.2:
		Apache apunta solo a portal/public. Así el index.html antiguo no tapa al index.php.

		2.3.4:
		Añadí una tercera actividad: Monopoly Mataró - La ciudad es tu tablero.

		2.3.5:
		Subimos los cambios y cada uno bajó la misma versión.

		Entrega y explicación individual:

			4:
				El navegador pide la página a Apache. Apache se la pasa a PHP-FPM por el socket; PHP genera el HTML y Apache devuelve el conjunto con el CSS.

			5:
				Para reproducirlo: Apache 2.4 con proxy_fcgi, PHP 8.3-FPM en el socket, DocumentRoot en portal/public, permisos y servicios activos.

	Encargo 3:
		1:
		Integramos el prototipo y los scripts en el repositorio. Cada uno preparó su servidor, su base y su cuenta.

		2:
		Instalamos MariaDB y la extensión pdo_mysql. MariaDB escucha en 127.0.0.1:3306 y guarda los datos en /var/lib/mysql.

		3:
		Preparamos 01-esquema.sql, 02-datos.sql y 03-consultas.sql. Las cinco tablas tienen claves y restricciones. Los datos iniciales dejan el torneo 2 con Aina 3, Cris y Dani 1 y Biel 0.

		4:
		La web usa portal_admin solo con SELECT. Yo preparo la base con sudo mariadb. Las variables DB_* van en el pool de FPM y ALLOW_LAB_WRITE=0 deja el formulario sin escritura.

		5:
		Comprobé el portal, el cambio de la partida 3 desde SQL, la persistencia, los permisos, las restricciones y los archivos protegidos.

	Encargo 4:
		Preparar:
		Instalamos OpenJDK 17 y Tomcat 10.1.61. Tomcat escucha solo en 127.0.0.1:8080; la configuración está en /etc/tomcat10 y los registros en /var/log/tomcat10.

		Conectar:
		Creé java_app con SELECT en puntdejoc y UPDATE solo de resultat en partides. La configuración JNDI está en /etc/tomcat10/Catalina/localhost/tornejos.xml, fuera del WAR. Los secretos no están en el repo: allí solo aparece <CLAVE_JAVA>.

		Desplegar:
		Copié el WAR de java/ a /var/lib/tomcat10/webapps y lo abrí en http://127.0.0.1:8080/tornejos/. Apache, PHP-FPM y MariaDB siguen igual. El WAR no va en la raíz de Apache y no hay proxy.

		Colaborar:
		El WAR, su README y las referencias están en java/. Añadí un enlace en el menú del portal para entrar con un clic.

## Configuraciones

	Encargo 1:
		Apache 2.4.58 sirve /var/www/html; registros en /var/log/apache2.

	Encargo 2:
		DocumentRoot en portal/public. Apache usa proxy_fcgi y el socket /run/php/php8.3-fpm.sock. PHP-FPM 8.3.6 con usuario www-data.

	Encargo 3:
		MariaDB 10.11 en 127.0.0.1:3306, datos en /var/lib/mysql. portal_admin solo lee; las variables DB_* están en el pool de FPM.

	Encargo 4:
		Tomcat 10.1.61 con Java 17 en 127.0.0.1:8080. Contexto /tornejos con JNDI externo: jdbcUrl, jdbcUser y jdbcPassword=<CLAVE_JAVA>. java_app lee y actualiza solo resultat.

## Pruebas

### Objetivo
	Comprobar que Apache sirve la web, que PHP genera el HTML, que MariaDB conserva los datos y que Java escribe en la misma base.

### Pasos
	1. Abrir la página estática y portal/public/index.php; mirar el CSS y dos respuestas separadas.
	2. Ejecutar los scripts SQL, mirar recuentos y clasificación, cambiar la partida 3 y probar inserciones incorrectas.
	3. Reiniciar los servicios, pedir una ruta inexistente y parar MariaDB.
	4. Abrir el torneo 2 desde Java, guardar una victoria y mirar el ranking en PHP. Probar los permisos de java_app y pedir WEB-INF por HTTP.

### Resultado esperado
	Página y CSS visibles, horas distintas, recuentos 3, 3, 4, 3 y 6, Cris con 4 puntos tras el cambio, datos guardados al reiniciar, 404 y 503 en los registros, java_app sin permiso para borrar tablas y WEB-INF no descargable.

### Resultado obtenido
	La página estática abre y el portal PHP muestra tres actividades. Las horas salieron 16:32:33 y 16:32:35 y la respuesta no contenía <?php. Los recuentos fueron 3, 3, 4, 3 y 6; con la partida 3 en B, Cris pasó de 1 a 4 puntos sin tocar el PHP. Tras reiniciar MariaDB y Tomcat el dato sigue. La ruta inexistente dio 404 y quedó en el registro de acceso. Al parar MariaDB salió 503 con Connection refused y, al arrancarla, volvió el 200. Con java_app el UPDATE funciona, DROP TABLE da error 1142 y WEB-INF da 404.

### Conclusion
	PHP genera el HTML, MariaDB guarda los datos y Java escribe en la misma tabla. El ranking cambia en PHP sin volver a introducir el dato. La página estática de mi compañero sigue funcionando.

## Incidencias

	- Apache cargaba php_module en lugar de proxy_fcgi. Lo cambié con a2dismod php8.3, a2enmod proxy proxy_fcgi y a2enconf php8.3-fpm.
	- La web daba 503 porque faltaban las variables DB_* en PHP-FPM. Las añadí al pool y reinicié el servicio.
	- Al parar MariaDB, Java dejó de responder. Miré el registro, vi Connection refused y arranqué el servicio otra vez.

## Explicación individual

	El navegador recibe HTML, no código PHP. El código queda en el servidor y los datos en disco, por eso sobreviven al reinicio.

	Yo preparo la base con sudo mariadb; la web solo lee con portal_admin y Java escribe con java_app. PHP no envía cambios desde el navegador porque ALLOW_LAB_WRITE=0.

	Tomcat lee la configuración JNDI, conecta por JDBC con MariaDB y muestra las partidas. Al guardar un resultado, Java escribe en la misma tabla que lee PHP, y PHP vuelve a calcular el ranking. Por eso cambia sin tocar el código.
