-- arregla la gravedad de los reportes que ya estaban guardados
-- antes todos quedaban en 'media', ahora va segun el motivo (igual que en el MID)
-- alta: estafa, prohibido, no permitido, inapropiado
-- media: engañosa
-- baja: lo demas

UPDATE reportes SET gravedad = 'baja';

UPDATE reportes SET gravedad = 'media'
WHERE motivo ILIKE '%engañ%';

UPDATE reportes SET gravedad = 'alta'
WHERE motivo ILIKE '%estafa%'
   OR motivo ILIKE '%prohibido%'
   OR motivo ILIKE '%no permitido%'
   OR motivo ILIKE '%inapropiado%';

SELECT id, motivo, gravedad FROM reportes ORDER BY fecha DESC, id DESC;

-- las alertas de reportes tambien toman la prioridad segun el motivo
UPDATE alertas SET prioridad = 'baja'
WHERE titulo = 'Nueva publicación reportada';

UPDATE alertas SET prioridad = 'media'
WHERE titulo = 'Nueva publicación reportada' AND mensaje ILIKE '%engañ%';

UPDATE alertas SET prioridad = 'alta'
WHERE titulo = 'Nueva publicación reportada'
  AND (mensaje ILIKE '%estafa%'
    OR mensaje ILIKE '%prohibido%'
    OR mensaje ILIKE '%no permitido%'
    OR mensaje ILIKE '%inapropiado%');

SELECT id, titulo, prioridad, fecha FROM alertas ORDER BY fecha DESC;
