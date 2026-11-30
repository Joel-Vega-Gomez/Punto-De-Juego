# Entorno

* Apache2
* PHP
* MariaDB
* Java
* Tomcat
* Docker

# Requisitos

* **Presentación**: explicar quiénes somos, qué ofrecemos y dónde organizamos actividades, con la identidad de Punto de Juego.

* **Actividades**: mostrar juego, descripción, fecha, municipio, lugar, plazas y estado de encuentros y torneos.

* **Participantes**: consultar y, en las fases correspondientes, gestionar las inscripciones.

* **Torneos**: mostrar rondas y enfrentamientos presenciales, registrar resultados y calcular clasificaciones.

* **Datos**: conservar la información cuando se cierre la aplicación o se reinicien los servicios.

* **Funcionamiento**: desplegar los componentes que requiere cada funcionalidad y verificar su comunicación.

* **Mantenimiento**: disponer de documentación que permita reproducir el despliegue y diagnosticar incidencias.

# Procedimiento

## Encargo 1

**1.1.3:**

Necesita Apache Server, para poder servir el HTML y CSS.

**1.3.2:**

Se han creado 5 actividades distintas, el concepto base es llevar los juegos a la vida real, trata de aplicar mecanicas de los juegos a entornos y situaciones que se pueden encontrar en mataro.

Estas actividades se coponen de un concepto inicial, algunas reglas y una frase caractersitica/promocional.

**1.3.3 y 1.3.4:**

Se Ha creado una paleta de colores basada en un color claro (blanco o cercanos), un color oscuro (gris oscuro o cercano) y un acento de color salmon.

Se han compartido y establecido todos los cambios y actualizaciones.

**1.4:**

1. Usando el comadno "lsb_release -a" se identifica la distro. Apache no esta instalado.

2. Ya esta, con el comadno "apt install -y apache2".

3:
- Nombre del servicio "apache2".
- El directorio con las configuraciones es "/etc/apache2".
- La raiz documental es "/var/www".
- Los registros o Logs estan en "/var/log/apache2".

4. Se incia el servicio con "systemctl start apache2" y funciona correctamente devuelve un codigo "200", esto se puede ver en "F12 > Network" al recargar la pagina.

6. Se ha creado una carpeta llamada "html" dentro de "/var/www" de forma que apache acceda a esta y sirva el "index.html". Se han concedido permisos de ejecucion a todas las carpetas que intervienen en el enalce de forma que apache tenga permiso para servirlas en el navegador.

Punto Extra (Comandos usados):

systemctl status apache2

systemctl start apache2

mv (para renombrar o mover cosas)

cp -r (para hacer copias recursivas sin afectar al origen)

**1.5:**

1. Funciona.

2. No se hacerlo (no lo entiendo).

3. "http://localhost/tralalerotralala"

"Not Found
The requested URL was not found on this server.

Apache/2.4.66 (Ubuntu) Server at localhost Port 80"

Esto como claramente indica el error dice que no ha encontrado esto en el server.
Despues te dice la version, el SO y el puerto.

4. No lo entiendo (no se hacerlo).

5. Si responde.

6. Si borras todas las carpetas del proyecto te lleva a un error "Not Found
The requested URL was not found on this server.".

Se puede revertir regenerando las carpetas pertenecientes a la URL introducida.

## Encargo 2

**2.1.3:**

Recorre el array de actividades y le da contenido a los article del HTML.

**2.1.4:**

La sitribucion de tareas se hace en base a que cada uno se encarga de organizar el trbajo de un encargo si uno no.
Aunque trabajemos todos.

El criterio para integrar los cambios es completar un apartado. (Integrar como en hacer commit y push).

**2.2.1:**

Apache 2.4.

**2.2.3:**

Hemos instalado PHP-FPM

Version: 8.5.

Configuracion: /etc/php/8.5/fpm/pool.d/www.conf.

Punto de escucha: /run/php/php8.5-fpm.sock.

**2.2.4:**

No nos ha hecho falta configurar nada de esto.

**2.2.5:**

Hemos dejado las que vienen por defecto, el socket es el del punto 2.2.3.

**2.2.6:**

Los unicos cambios serian las instlaciones (cambios en el sistema) como tal dentro de las mismas aparte de parar y arrancar los servicios no ha habido cambios.

**2.3.2:**

La forma de volver a la entrega estatica es el nav con links a todas las paginas.

**2.3.4:**

Se ha añadido una de las actividades de la pagina de actividades.

**2.3.5:**

Lo hemos hecho mediante pusheando todos los cambios y pulleando todos los cambios homogeneizando las versiones.

## Encargo 3

Actualiza el sistema e instala las dependencias necesarias para el encargo de BBDD

```bash
sudo apt update -y && sudo apt install -y mariadb-server mariadb-client galera-4 && sudo mariadb-secure-installation
```

CONTRASEÑA DE ROOT

```text
punto
```

RESPUESTAS AL COMANDO

```text
"n"
"n"
"n"
(SE PUEDEN CAMBIAR LOS "y" por 3 Enters.)
"y"
"y"
"y"
```

Instala las dependencias necesarias para trabajar con MySQL

```bash
sudo apt install -y php8.5-mysql
sudo systemctl restart php8.5-fpm
```

Se ejecutan todos los archivos del encargo proporcionados y crea el usuario de la BD
(ESTANDO EN "/portal")

```bash
sudo mariadb < sql/01-esquema.sql
sudo mariadb puntdejoc < sql/02-datos.sql
sudo mariadb puntdejoc < sql/03-consultas.sql

sudo mariadb -e "CREATE USER 'portal_admin'@'127.0.0.1' IDENTIFIED BY 'punto'; GRANT SELECT ON puntdejoc.* TO 'portal_admin'@'127.0.0.1'; FLUSH PRIVILEGES;"

nano /etc/php/8.5/fpm/pool.d/www.conf
```

Define donde debe buscar MariaDB la BD.

AL FINAL DEL FITXER

```bash
env[DB_HOST] = 127.0.0.1
env[DB_PORT] = 3306
env[DB_USER] = portal_admin
env[DB_PASSWORD] = TU_CONTRASEÑA
```

## Encargo 4

Instalacion del kit de desarollo de Java y tomcat.

```bash
sudo apt update
sudo apt install -y openjdk-17-jdk-headless tomcat10
java -version
```

Acceso y configuración de MariaDB

```bash
sudo mariadb
CREATE USER IF NOT EXISTS 'portal_java'@'127.0.0.1' IDENTIFIED BY 'punto';
CREATE USER IF NOT EXISTS 'portal_java'@'localhost' IDENTIFIED BY 'punto';
GRANT SELECT ON puntdejoc.* TO 'portal_java'@'127.0.0.1', 'portal_java'@'localhost';
GRANT UPDATE(resultat) ON puntdejoc.partides TO 'portal_java'@'127.0.0.1', 'portal_java'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

Movimiento del archivo .war a la carpeta correspondiente.

```bash
sudo cp /home/joel/Escritorio/Desplegament/AEA2/Punto-De-Juego/java/tornejos.war /var/lib/tomcat10/webapps/tornejos.war
sudo chown tomcat:tomcat /var/lib/tomcat10/webapps/tornejos.war
```

Crea y configura el archivo de configuracion de conexion a la base de datos.

```bash
sudo mkdir -p /etc/tomcat10/Catalina/localhost
sudo tee /etc/tomcat10/Catalina/localhost/tornejos.xml > /dev/null <<'XML'
    <Context>

        <Environment name="jdbcUrl" type="java.lang.String"
        value="jdbc:mariadb://127.0.0.1:3306/puntdejoc" override="false"/>

        <Environment name="jdbcUser" type="java.lang.String"
        value="portal_java" override="false"/>

        <Environment name="jdbcPassword" type="java.lang.String"
        value="punto" override="false"/>

    </Context>
XML
sudo chown root:tomcat /etc/tomcat10/Catalina/localhost/tornejos.xml
sudo chmod 640 /etc/tomcat10/Catalina/localhost/tornejos.xml
```

Abrimos el archivo de configuracion.

```bash
sudo nano /etc/tomcat10/server.xml
```

Dentro del archivo se cambia el contenido actual de este apartado por el siguiente.

```bash
<Connector port="8080" protocol="HTTP/1.1"
address="127.0.0.1"
connectionTimeout="20000"
redirectPort="8443"
maxParameterCount="1000"
/>
```

Ahora se reinicia tomcat, de forma que se apliquen los cambios:

```bash
sudo systemctl stop --now tomcat10
sudo systemctl enable --now tomcat10
sudo systemctl status tomcat10 --no-pager
```

Al tener diferentes versiones entre compañeros hemos tenido que realizar adaptaciones en los ordenadores con Ubuntu 26.

```bash
sudo apt update
sudo apt install -y openjdk-21-jdk-headless

echo 'JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64' | sudo tee -a /etc/default/tomcat10

sudo systemctl restart tomcat10
sudo systemctl status tomcat10 --no-pager | grep -E 'Java Home|JVM Version|Tomcat/'
```

## Encargo 5

**5.1:**

Descargamos el archivo ".sh" proporcionado, le damos permiso y lo ejecutamos.

Vamos al siguiente enlace.

```bash
https://localhost:9443/
```

Obtenemos el token

```bash
sudo docker logs portainer 2>&1 | grep setup_token
```

Rellenamos todos los campos:

```text
Username: "admin"
Password: "Punt0_D3_Jueg0"
Confirm password: "Punt0_D3_Jueg0"
Setup token: "eb29c50fde3f3f16b1e3609c1c7b5b57aa5385de494fd6bd152d66eaa87b3bdd"
```

Le damos a "Create user".

En el siguiente menu le damos Skip.

Entramos en la siguiente ruta.

```text
Get started > Local
```

**5.2:**

Copiamos el contenido de "portal" en "estatica"

```bash
sudo docker run -d --name aea2-apache -p 127.0.0.1:8081:80 --mount type=bind,source="$(pwd)/estatica",target=/usr/local/apache2/htdocs,readonly httpd:2.4
sudo docker ps
sudo docker logs aea2-apache
```

# Pruebas

## Objetivo

Prueba de instalacion, si responde "ok", esta todo bien.

## Pasos

```bash
printf '%s\n' '<?php echo PHP_SAPI, " | ", (extension_loaded("pdo_mysql") ? "pdo_mysql OK" : "FALTA");' | sudo tee /var/www/html/_check.php
curl -fsS http://127.0.0.1/_check.php
sudo rm /var/www/html/_check.php
```

Para la comprovacion de su funcionamiento hay que entrar al siguiente enlaze.

```bash
http://127.0.0.1:8080/tornejos/
```

```bash
sudo ss -ltnp | grep 8080
```

Que espera como respuesta algo asi

```bash
--- ([::ffff:127.0.0.1]:8080) --- ---
```

```bash
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/tornejos/
```

## Resultado esperado

Si responde "ok", esta todo bien.

Que espera como respuesta algo asi

```bash
--- ([::ffff:127.0.0.1]:8080) --- ---
```

## Resultado obtenido

1. Funciona.

5. Si responde.

Se incia el servicio con "systemctl start apache2" y funciona correctamente devuelve un codigo "200", esto se puede ver en "F12 > Network" al recargar la pagina.

## Conclusion

# Incidencias

**1.5:**

2. No se hacerlo (no lo entiendo).

3. "http://localhost/tralalerotralala"

"Not Found
The requested URL was not found on this server.

Apache/2.4.66 (Ubuntu) Server at localhost Port 80"

Esto como claramente indica el error dice que no ha encontrado esto en el server.
Despues te dice la version, el SO y el puerto.

4. No lo entiendo (no se hacerlo).

6. Si borras todas las carpetas del proyecto te lleva a un error "Not Found
The requested URL was not found on this server.".

Se puede revertir regenerando las carpetas pertenecientes a la URL introducida.

Al tener diferentes versiones entre compañeros hemos tenido que realizar adaptaciones en los ordenadores con Ubuntu 26.

**Encargo 5:**

Aqui tenemos algunas de las peticiones del Log

```bash
172.17.0.1 - - [29/Nov/2026:23:21:58 +0000] "GET / HTTP/1.1" 200 3663
172.17.0.1 - - [29/Nov/2026:23:22:49 +0000] "-" 408 -
172.17.0.1 - - [29/Nov/2026:23:22:49 +0000] "-" 408 -
172.17.0.1 - - [29/Nov/2026:23:23:14 +0000] "-" 408 -
172.17.0.1 - - [29/Nov/2026:23:23:18 +0000] "GET /activitatsjaja.html HTTP/1.1" 404 236
172.17.0.1 - - [29/Nov/2026:23:23:30 +0000] "GET /.well-known/appspecific/com.chrome.devtools.json HTTP/1.1" 404 236
172.17.0.1 - - [29/Nov/2026:23:23:33 +0000] "GET /activitats.html HTTP/1.1" 200 5096
172.17.0.1 - - [29/Nov/2026:23:23:33 +0000] "GET /style.css HTTP/1.1" 200 849
```

La diferencia es que sin docker funciona todo y con docker al levantar solo Apache lo demas no va.
Otra difernecia es el cambio de la URL.

# Explicación individual

**4:**

* El usuario accede a un link, mandando asi una peticion al servidor Apache2.

* El servidor Apache manda una peticion al servidor PHP que interpreta los archivos y devuelve HTML.

* El servidor apache recibe la respuesta y coge el CSS, los junta y le devuelve el conjunto al usuario.

**5:**

* Dar permisos necesarios.

* Tener PHP-8.3-FPM o superior.

* Tener APACHE 2.4 o superior.

* Tener todos los servicios en marcha y los archivos correspondientes.

* Con ello ya podriamos reproducir el despliegue actual.

**2.1.4:**

La sitribucion de tareas se hace en base a que cada uno se encarga de organizar el trbajo de un encargo si uno no.
Aunque trabajemos todos.

El criterio para integrar los cambios es completar un apartado. (Integrar como en hacer commit y push).

**2.3.2:**

La forma de volver a la entrega estatica es el nav con links a todas las paginas.

**2.3.5:**

Lo hemos hecho mediante pusheando todos los cambios y pulleando todos los cambios homogeneizando las versiones.

Aqui se puede observar la imagen del index.html sin usar docker.
![Captura del entorno local](imagenes/local.png)

Aqui se puede observar la imagen del index.html usando docker.
![Captura del entorno Docker](imagenes/docker.png)