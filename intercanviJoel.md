Feedback / Documento:

M'han passat el link del repo:

Instalar el repositori:
git clone https://github.com/arr0au/PuntoDeJuego_JAX.git

M'he mogut a:
cd PuntoDeJuego_JAX/

He anat a docker:
cd Docker

He fet una copia del .env:
cp .env.example .env

He canviat permisos:
chmod 600 .env

He generat les contraseñes segures:
cat <<EOF > .env
DB_ROOT_PASSWORD=$(openssl rand -hex 16)
PHP_DB_PASSWORD=$(openssl rand -hex 16)
JAVA_DB_PASSWORD=$(openssl rand -hex 16)
EOF

He executat aquesta comanda:
sudo docker compose up --build -d

He executat el compose:
sudo docker compose ps

Tot ha funcionat a la primera!
