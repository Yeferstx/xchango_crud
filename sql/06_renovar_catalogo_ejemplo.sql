-- Renueva el cat?logo de una base cargada con los datos de ejemplo de XchanGo.
BEGIN;

UPDATE publicacion_imagenes AS imagen
SET url = cambios.nueva
FROM (VALUES
  ('pub4', 'https://images.unsplash.com/photo-1587202372634-32705e3bf49c?w=900&q=80', 'https://images.unsplash.com/photo-1606813907291-d86efa9b94db?auto=format&w=800&q=82'),
  ('pub8', 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=900&q=80', 'https://images.unsplash.com/photo-1551028719-00167b16eac5?auto=format&w=800&q=82'),
  ('pub14', 'https://images.unsplash.com/photo-1558981806-ec527fa84c39?w=900&q=80', 'https://upload.wikimedia.org/wikipedia/commons/4/4f/Bajaj_Pulsar_200_ns_grey_and_red.jpg')
) AS cambios(publicacion_id, anterior, nueva)
WHERE imagen.publicacion_id = cambios.publicacion_id
  AND imagen.orden = 1
  AND imagen.url = cambios.anterior;

UPDATE publicaciones
SET titulo = 'Bajaj Pulsar NS 200 modelo 2021',
    ofreces = 'Bajaj Pulsar NS 200 modelo 2021',
    descripcion = 'Moto en buen estado, papeles al día y mantenimiento reciente. Foto de referencia: Sankar 1995, Wikimedia Commons, CC BY-SA 3.0 (creativecommons.org/licenses/by-sa/3.0/).'
WHERE id = 'pub14' AND usuario_id = 'u10'
  AND titulo = 'Moto Pulsar NS 200 modelo 2021'
  AND descripcion = 'Moto en buen estado, papeles al día y mantenimiento reciente.';

WITH catalogo(id, usuario_id, categoria_id, municipio, titulo, descripcion, busca, foto) AS (
  VALUES
    ('pub-demo-01', 'u1', 'cat1', 'Yopal', 'Cámara réflex Canon', 'Cámara con lente y correa. Puedo mostrar cómo funciona antes del intercambio.', 'Un portátil o un monitor', 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?auto=format&w=800&q=82'),
    ('pub-demo-02', 'u6', 'cat3', 'Yopal', 'Guitarra acústica', 'Guitarra de cuerdas de acero. La entrego con funda y puedes probarla antes del intercambio.', 'Un teclado musical o un micrófono', 'https://images.unsplash.com/photo-1591342095434-162c707eb0ba?auto=format&w=800&q=82'),
    ('pub-demo-03', 'u15', 'cat1', 'Aguazul', 'Audífonos inalámbricos', 'Audífonos de diadema con almohadillas suaves y cable de carga.', 'Un parlante portátil', 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&w=800&q=82'),
    ('pub-demo-04', 'u1', 'cat1', 'Yopal', 'Portátil Apple MacBook', 'Portátil para estudiar o trabajar. Lo entrego con cargador y restaurado.', 'Una consola de videojuegos', 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?auto=format&w=800&q=82'),
    ('pub-demo-05', 'u10', 'cat5', 'Maní', 'Bicicleta urbana', 'Bicicleta para recorridos cortos. Puedo mostrarla y dar una vuelta de prueba.', 'Una bicicleta de montaña', 'https://images.unsplash.com/photo-1485965120184-e220f721d03e?auto=format&w=800&q=82'),
    ('pub-demo-06', 'u8', 'cat3', 'Yopal', 'Chaqueta de cuero negra', 'Chaqueta negra con cierre frontal. Puedo enviar las medidas de mangas y hombros.', 'Un bolso o una chaqueta de mezclilla', 'https://images.unsplash.com/photo-1551028719-00167b16eac5?auto=format&w=800&q=82'),
    ('pub-demo-07', 'u12', 'cat4', 'Yopal', 'Sofá de tela', 'Sofá de tela para sala. La recogida se coordina en El Triunfo.', 'Una mesa de comedor', 'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&w=800&q=82'),
    ('pub-demo-08', 'u2', 'cat3', 'Aguazul', 'Gafas de sol', 'Gafas de sol con montura oscura. Se pueden ver en el centro.', 'Una gorra o un morral', 'https://images.unsplash.com/photo-1572635196237-14b3f281503f?auto=format&w=800&q=82'),
    ('pub-demo-09', 'u8', 'cat3', 'Yopal', 'Jean clásico', 'Jean azul de corte recto. Comparto las medidas de cintura y largo por mensaje.', 'Una camisa de manga larga', 'https://images.unsplash.com/photo-1542272604-787c3835535d?auto=format&w=800&q=82'),
    ('pub-demo-10', 'u8', 'cat3', 'Yopal', 'Camisetas casuales', 'Camisetas para uso diario. Puedo compartir fotos de las etiquetas y medidas.', 'Un pantalón casual', 'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?auto=format&w=800&q=82'),
    ('pub-demo-11', 'u8', 'cat5', 'Yopal', 'Tenis deportivos rojos', 'Tenis para caminar o entrenar. Puedo compartir medidas de la plantilla.', 'Una maleta deportiva', 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&w=900&q=82'),
    ('pub-demo-12', 'u15', 'cat1', 'Aguazul', 'Teclado para computador', 'Teclado para estudio o trabajo. Podemos probar las teclas antes del trueque.', 'Un ratón inalámbrico', 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?auto=format&w=900&q=82'),
    ('pub-demo-13', 'u2', 'cat4', 'Aguazul', 'Lote de libros de lectura', 'Libros de segunda mano para intercambiar. Puedo compartir los títulos disponibles por mensaje.', 'Otras novelas o cuentos', 'https://images.unsplash.com/photo-1495446815901-a7297e633e8d?auto=format&w=900&q=82'),
    ('pub-demo-14', 'u10', 'cat4', 'Maní', 'Planta de interior con maceta', 'Planta ornamental para una ventana con luz indirecta. Incluye su maceta.', 'Otra planta o herramientas de jardinería', 'https://images.unsplash.com/photo-1485955900006-10f4d324d411?auto=format&w=900&q=82'),
    ('pub-demo-15', 'u15', 'cat1', 'Aguazul', 'Parlante portátil Bluetooth', 'Parlante para escuchar música en casa. Lo entrego con cable de carga.', 'Audífonos o un soporte de escritorio', 'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?auto=format&w=900&q=82'),
    ('pub-demo-16', 'u12', 'cat4', 'Yopal', 'Escritorio para estudiar', 'Mesa para portátil y cuadernos. Puedo compartir las medidas antes de coordinar la recogida.', 'Una silla de escritorio', 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&w=900&q=82'),
    ('pub-demo-17', 'u4', 'cat3', 'Villanueva', 'Reloj de pulsera clásico', 'Reloj análogo para uso diario. Podemos revisar su estado antes del cambio.', 'Un morral o una billetera', 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&w=900&q=82'),
    ('pub-demo-18', 'u13', 'cat4', 'Villanueva', 'Silla para escritorio', 'Silla para una zona de estudio. La recogida se coordina en Villa Rosa.', 'Una lámpara de mesa', 'https://images.unsplash.com/photo-1503602642458-232111445657?auto=format&w=900&q=82')
), nuevas AS (
  INSERT INTO publicaciones
    (id, usuario_id, categoria_id, tipo, titulo, descripcion, ofreces, buscas,
     municipio_id, barrio, cantidad_disponible, disponibilidad)
  SELECT c.id, u.id, c.categoria_id, 'bien_fisico', c.titulo,
         c.descripcion || ' Foto de referencia.', c.titulo, c.busca,
         m.id, u.barrio, '1 unidad', 'Horario a convenir'
  FROM catalogo c
  JOIN usuarios u ON u.id = c.usuario_id AND u.email LIKE '%@mail.com'
  JOIN municipios m ON m.nombre = c.municipio AND m.id = u.municipio_id
  JOIN categorias categoria ON categoria.id = c.categoria_id
  WHERE u.barrio IS NOT NULL
  ON CONFLICT (id) DO NOTHING
  RETURNING id
)
INSERT INTO publicacion_imagenes (publicacion_id, url, orden)
SELECT nuevas.id, catalogo.foto, 1
FROM nuevas JOIN catalogo USING (id);

-- Las fotos adicionales son referencias de los modelos y productos de demostración.
WITH fotos(publicacion_id, usuario_id, orden, url) AS (
  VALUES
    ('pub14', 'u10', 2, 'https://upload.wikimedia.org/wikipedia/commons/4/4e/Moscow%2C_Bajaj_Pulsar_NS200_red%2C_Oct_2026_01.jpg'),
    ('pub4', 'u4', 2, 'https://upload.wikimedia.org/wikipedia/commons/0/00/PlayStation_5_and_DualSense.jpg'),
    ('pub4', 'u4', 3, 'https://upload.wikimedia.org/wikipedia/commons/f/f4/PlayStation_5_and_DualSense_%282%29.jpg'),
    ('pub-demo-02', 'u6', 2, 'https://images.unsplash.com/photo-1789061326666-6bc87997a014?auto=format&w=900&q=82'),
    ('pub-demo-04', 'u1', 2, 'https://images.unsplash.com/photo-1484788984921-03950022c9ef?auto=format&w=900&q=82'),
    ('pub-demo-07', 'u12', 2, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&w=900&q=82'),
    ('pub-demo-13', 'u2', 2, 'https://images.unsplash.com/photo-1512820790803-83ca734da794?auto=format&w=900&q=82'),
    ('pub-demo-14', 'u10', 2, 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?auto=format&w=900&q=82'),
    ('pub-demo-01', 'u1', 2, 'https://images.unsplash.com/photo-1512790182412-b19e6d62bc39?auto=format&w=900&q=82'),
    ('pub-demo-03', 'u15', 2, 'https://images.unsplash.com/photo-1546435770-a3e426bf472b?auto=format&w=900&q=82'),
    ('pub-demo-12', 'u15', 2, 'https://images.unsplash.com/photo-1595225476474-87563907a212?auto=format&w=900&q=82'),
    ('pub-demo-13', 'u2', 3, 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?auto=format&w=900&q=82')
)
INSERT INTO publicacion_imagenes (publicacion_id, url, orden)
SELECT f.publicacion_id, f.url, f.orden
FROM fotos f
JOIN publicaciones p ON p.id = f.publicacion_id AND p.usuario_id = f.usuario_id
WHERE NOT EXISTS (
  SELECT 1
  FROM publicacion_imagenes i
  WHERE i.publicacion_id = f.publicacion_id
    AND (i.orden = f.orden OR i.url = f.url)
);

UPDATE publicaciones p
SET descripcion = descripcion || ' Fotos de referencia de Osh33m en Wikimedia Commons, CC BY-SA 4.0 (https://creativecommons.org/licenses/by-sa/4.0/).'
WHERE id = 'pub4' AND usuario_id = 'u4'
  AND descripcion = 'Consola con dos controles inalámbricos y tres juegos físicos incluidos.'
  AND EXISTS (
    SELECT 1 FROM publicacion_imagenes i
    WHERE i.publicacion_id = p.id AND i.url LIKE '%PlayStation_5_and_DualSense%'
  );

COMMIT;
