# Lo que le queda por hacer a tu compañero

El encargo 2 ya le funcionaba en su ordenador, así que no tiene que volver a montar Apache, PHP-FPM ni la publicación del portal. MariaDB también lo instaló él. Lo que cambia en el encargo 3 es la conexión desde PHP, la base de datos, las cuentas y los scripts SQL.

## 1. La extensión que necesita PHP

El portal habla con MariaDB mediante PDO, y PDO necesita el módulo `pdo_mysql`. Como PHP-FPM 8.3 ya funcionaba con `proxy_fcgi` desde el encargo 2, solo hay que añadir el módulo y reiniciar FPM:

```bash
sudo apt install -y php8.3-mysql
sudo systemctl restart php8.3-fpm
```

Para comprobar que el módulo se carga en la web y no solo en la terminal, se crea un PHP temporal, se consulta por HTTP y se borra:

```bash
printf '%s\n' '<?php echo PHP_SAPI, " | ", (extension_loaded("pdo_mysql") ? "pdo_mysql OK" : "FALTA");' | sudo tee /var/www/html/_check.php
curl -fsS http://127.0.0.1/_check.php
sudo rm /var/www/html/_check.php
```

La respuesta tiene que ser `fpm-fcgi | pdo_mysql OK`.

## 2. Lo que ya estaba

MariaDB está instalado y arrancado, así que no se repite nada de eso. Solo hay que tener presente que el puerto es 3306, los datos están en `/var/lib/mysql`, los registros van al journal de systemd y que la administración se hace con `sudo mariadb`. No se usa phpMyAdmin.

## 3. La base de datos y los scripts

Los archivos `sql/01-esquema.sql`, `02-datos.sql` y `03-consultas.sql` hay que ejecutarlos en este orden. El primero crea la base y las tablas, el segundo mete los datos y el tercero hace las consultas y las pruebas:

```bash
cd portal
sudo mariadb < sql/01-esquema.sql
sudo mariadb puntdejoc < sql/02-datos.sql
sudo mariadb puntdejoc < sql/03-consultas.sql
```

Los IDs van escritos a mano en los scripts porque el prototipo PHP busca el torneo 2 y la partida 3. No conviene cambiarlos.

## 4. La cuenta con la que entra el portal

`root` es la cuenta que prepara el esquema, pero el portal no debe entrar con ella. Necesita una cuenta propia de solo lectura. Cada persona pone su contraseña y no la escribe en el repositorio:

```bash
sudo mariadb -e "CREATE USER 'portal_admin'@'127.0.0.1' IDENTIFIED BY 'TU_CONTRASEÑA'; GRANT SELECT ON puntdejoc.* TO 'portal_admin'@'127.0.0.1'; FLUSH PRIVILEGES;"
```

El permiso es solo `SELECT` porque la web consulta datos; la escritura de resultados está desactivada en este encargo. Sin este usuario, `db()` en `src/funciones.php` no puede abrir la base y la web muestra el error de conexión.

## 5. Comprobar los datos

Con `SELECT` tiene que dar:

- 3 jocs, 3 activitats, 4 inscripcions, 3 rondes y 6 partides.
- Clasificación inicial: Aina 3, Cris 1, Dani 1, Biel 0.
- Después de cambiar la partida 3 a `B`: Cris 4, Aina 3, Dani 1, Biel 0.

Las consultas ya están en `sql/03-consultas.sql`.

## 6. Las cuatro pruebas de restricciones

Al final de `sql/03-consultas.sql` hay cuatro inserciones comentadas. Se ejecutan una por una, se apunta el error y se vuelven a comentar:

1. Un `joc_id` que no existe → `ERROR 1452`.
2. `places = 0` → `ERROR 4025`.
3. Un alias repetido en la misma actividad → `ERROR 1062`.
4. Una partida en la que el participante A y el B son el mismo → `ERROR 4025`.

No se desactivan las restricciones para que entren. Los recuentos tienen que seguir siendo los mismos después.

## 7. Configurar PHP-FPM (punto 4)

Para que la web use la cuenta `portal_admin`, hay que poner las variables en el pool de FPM, no en la terminal:

```text
env[DB_HOST] = 127.0.0.1
env[DB_PORT] = 3306
env[DB_USER] = portal_admin
env[DB_PASSWORD] = TU_CONTRASEÑA
```

Después se reinicia FPM y se comprueba en el navegador que sale el ranking y que `resultats.php` devuelve 403.

## 8. Repetir desde cero

Si se quiere probar otra vez sin duplicar datos, se borra la base y se vuelven a ejecutar los tres scripts en el mismo orden:

```bash
sudo mariadb -e "DROP DATABASE puntdejoc;"
sudo mariadb < sql/01-esquema.sql
sudo mariadb puntdejoc < sql/02-datos.sql
sudo mariadb puntdejoc < sql/03-consultas.sql
```

Como los IDs son fijos, al empezar de una base vacía no aparecen registros repetidos.
