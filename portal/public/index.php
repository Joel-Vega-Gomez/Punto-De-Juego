<?php
require __DIR__ . '/../src/funciones.php';
try {
    $pdo=db();
    $activitats=$pdo->query("SELECT id,titol,tipus,estat FROM activitats WHERE estat <> 'borrador' ORDER BY id")->fetchAll();
    $participants=$pdo->query('SELECT id,alias FROM inscripcions WHERE activitat_id=2')->fetchAll();
    $partides=$pdo->query('SELECT p.* FROM partides p JOIN rondes r ON r.id=p.ronda_id WHERE r.activitat_id=2 ORDER BY r.numero,p.id')->fetchAll();
    $ranking=classificacio($participants,$partides);
} catch (PDOException $e) {
    error_log($e->getMessage()); http_response_code(503);
    exit('No se puede consultar la base de datos. Comprueba el servicio, las credenciales y el registro del servidor.');
}
?>
<!doctype html>
<html lang="es">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Punto de Juego</title>
    <link rel="stylesheet" href="style.css">
</head>

<body>
    <!-- Navegación con la identidad del encargo 1. -->
    <nav>
        <a href="index.php">Inicio</a>
        <a href="index.php#activitats">Actividades</a>
        <a href="index.php#clasificacio">Clasificación</a>
        <a href="http://127.0.0.1:8080/tornejos/">Torneos (Java)</a>
    </nav>

    <main>
        <h1>Actividades de <span>Punto de Juego</span></h1>

        <section id="activitats">
        <h2>Actividades</h2>
        <?php foreach ($activitats as $a): ?><article>
            <h3><?= h($a['titol']) ?></h3>
            <p><?= h(['trobada'=>'Encuentro','torneig'=>'Torneo'][$a['tipus']]) ?> ·
                <?= h(['oberta'=>'Inscripción abierta','en_curs'=>'En curso','finalitzada'=>'Finalizada'][$a['estat']] ?? $a['estat']) ?>
            </p>
        </article><?php endforeach; ?>
        </section>

        <section id="clasificacio">
        <h2>Clasificación del torneo de demostración</h2>
        <table>
            <tr>
                <th>Posición</th>
                <th>Alias</th>
                <th>Jugadas</th>
                <th>V</th>
                <th>E</th>
                <th>D</th>
                <th>Puntos</th>
            </tr>
            <?php foreach ($ranking as $r): ?><tr>
                <?php foreach (['posicio','alias','jugades','victories','empats','derrotes','punts'] as $key): ?><td>
                    <?= h((string)$r[$key]) ?></td><?php endforeach; ?></tr><?php endforeach; ?>
        </table>
        </section>
    </main>

    <footer>DAW2 · AEA2 · RA3</footer>
</body>

</html>