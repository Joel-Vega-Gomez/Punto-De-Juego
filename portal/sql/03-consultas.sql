-- Encargo 3 · Punto de Juego
-- 03 · Consultas y pruebas elaboradas por el equipo
-- Ejecutar después de 01-esquema.sql y 02-datos.sql.

USE puntdejoc;

-- A. Actividades abiertas con el nombre de su juego.
SELECT a.id, a.titol, j.nom AS joc, a.estat
FROM activitats a
JOIN jocs j ON j.id = a.joc_id
WHERE a.estat = 'oberta'
ORDER BY a.id;

-- B. Participantes inscritos en el torneo de demostración (ID 2).
SELECT id, alias
FROM inscripcions
WHERE activitat_id = 2
ORDER BY id;

-- C. Partidas pendientes del torneo 2, con ronda y ambos alias.
-- Hacen falta dos referencias a inscripcions: una para el participante A
-- y otra para el participante B.
SELECT p.id AS partida_id, r.numero,
       ia.alias AS alias_a, ib.alias AS alias_b
FROM partides p
JOIN rondes r ON r.id = p.ronda_id
JOIN inscripcions ia ON ia.id = p.participant_a
JOIN inscripcions ib ON ib.id = p.participant_b
WHERE r.activitat_id = 2
  AND p.resultat IS NULL
ORDER BY r.numero, p.id;

-- D. Clasificación INICIAL, antes de modificar nada.
-- Esperado: Aina 3 puntos (posición 1); Cris y Dani 1 (posición 2); Biel 0 (posición 4).
-- Victoria = 3 puntos, empate = 1, derrota = 0; pendientes = 0.
SELECT i.alias,
       SUM(CASE WHEN p.resultat IS NULL THEN 0 ELSE 1 END) AS jugades,
       SUM(CASE WHEN p.resultat = 'A' AND p.participant_a = i.id THEN 1
                WHEN p.resultat = 'B' AND p.participant_b = i.id THEN 1
                ELSE 0 END) AS victories,
       SUM(CASE WHEN p.resultat = 'E' THEN 1 ELSE 0 END) AS empats,
       SUM(CASE WHEN p.resultat = 'A' AND p.participant_b = i.id THEN 1
                WHEN p.resultat = 'B' AND p.participant_a = i.id THEN 1
                ELSE 0 END) AS derrotes,
       SUM(CASE WHEN p.resultat = 'A' AND p.participant_a = i.id THEN 3
                WHEN p.resultat = 'B' AND p.participant_b = i.id THEN 3
                WHEN p.resultat = 'E' THEN 1
                ELSE 0 END) AS punts
FROM inscripcions i
JOIN partides p ON p.participant_a = i.id OR p.participant_b = i.id
JOIN rondes r ON r.id = p.ronda_id
WHERE r.activitat_id = 2
GROUP BY i.id, i.alias
ORDER BY punts DESC, i.alias;

-- E. Cambio de resultado que se refleja en la web sin editar PHP.
-- IMPORTANTE: ejecutar solo DESPUÉS de comprobar la clasificación inicial.
-- La partida 3 enfrenta a Aina (A) con Cris (B); 'B' = victoria de Cris.
UPDATE partides
SET resultat = 'B'
WHERE id = 3;

-- F. Verificación después del UPDATE: la partida 3 ya no está pendiente.
SELECT p.id, p.resultat
FROM partides p
WHERE p.id = 3;

-- G. Clasificación después del UPDATE.
-- Esperado: Cris 4 puntos lidera; Aina 3; Dani 1; Biel 0.
SELECT i.alias,
       SUM(CASE WHEN p.resultat IS NULL THEN 0 ELSE 1 END) AS jugades,
       SUM(CASE WHEN p.resultat = 'A' AND p.participant_a = i.id THEN 1
                WHEN p.resultat = 'B' AND p.participant_b = i.id THEN 1
                ELSE 0 END) AS victories,
       SUM(CASE WHEN p.resultat = 'E' THEN 1 ELSE 0 END) AS empats,
       SUM(CASE WHEN p.resultat = 'A' AND p.participant_b = i.id THEN 1
                WHEN p.resultat = 'B' AND p.participant_a = i.id THEN 1
                ELSE 0 END) AS derrotes,
       SUM(CASE WHEN p.resultat = 'A' AND p.participant_a = i.id THEN 3
                WHEN p.resultat = 'B' AND p.participant_b = i.id THEN 3
                WHEN p.resultat = 'E' THEN 1
                ELSE 0 END) AS punts
FROM inscripcions i
JOIN partides p ON p.participant_a = i.id OR p.participant_b = i.id
JOIN rondes r ON r.id = p.ronda_id
WHERE r.activitat_id = 2
GROUP BY i.id, i.alias
ORDER BY punts DESC, i.alias;

-- ---------------------------------------------------------------------------
-- Pruebas controladas de restricciones.
-- Ejecutarlas una por una, guardar el error y NO desactivar restricciones.
-- Todas deben fallar. Se dejan comentadas para no alterar los datos.
-- ---------------------------------------------------------------------------

-- 1. Referencia inexistente: el joc 99 no existe.
-- INSERT INTO activitats
--     (id, joc_id, titol, tipus, estat, data, lloc, places)
-- VALUES (90, 99, 'Prueba FK', 'trobada', 'oberta', '2026-12-01', 'Sala', 10);

-- 2. Plazas no positivas: CHECK (places > 0).
-- INSERT INTO activitats
--     (id, joc_id, titol, tipus, estat, data, lloc, places)
-- VALUES (91, 1, 'Prueba plazas', 'torneig', 'oberta', '2026-12-01', 'Sala', 0);

-- 3. Alias duplicado dentro de la misma actividad: UNIQUE(activitat_id, alias).
-- INSERT INTO inscripcions (id, activitat_id, alias) VALUES (90, 2, 'Aina');

-- 4. Partida contra uno mismo: CHECK (participant_a <> participant_b).
-- INSERT INTO partides
--     (id, ronda_id, participant_a, participant_b, resultat)
-- VALUES (90, 1, 1, 1, NULL);
