-- XchanGo - Cambios de seguridad (se corre despues de 01, 02, 03 y 04)
-- las consultas generales ya no devuelven el hash de la contraseña
-- una publicacion no puede tener dos propuestas aceptadas al tiempo
--
-- Para deshacer estos cambios: sql/05_seguridad_revertir.sql

BEGIN;

-- ===================== =====================

-- 1. la vista general de administradores ya NO trae password_hash
--    (es la que usa el CRUD para GET /admins y GET /admins/a1)
DROP VIEW IF EXISTS crud_administradores;
CREATE VIEW crud_administradores AS
    SELECT id, nombre, email, rol, estado, avatar, ultimo_acceso
      FROM administradores;

-- 2. funcion especial SOLO para el login de administradores
--    recibe el correo y la contraseña escrita, y la compara con el hash
--    dentro de PostgreSQL (crypt de pgcrypto entiende el formato bcrypt $2a$)
--    devuelve los datos del admin SIN el hash, o NULL si no coincide
--    no esta en crud_colecciones, asi que las rutas genericas del CRUD no la pueden usar
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE OR REPLACE FUNCTION verificar_admin(p_email TEXT, p_clave TEXT) RETURNS JSONB AS $$
    SELECT jsonb_build_object(
               'id', id,
               'nombre', nombre,
               'email', email,
               'rol', rol,
               'estado', estado,
               'avatar', avatar,
               'ultimoAcceso', ultimo_acceso)
      FROM administradores
     WHERE LOWER(email) = LOWER(p_email)
       AND password_hash = crypt(p_clave, password_hash);
$$ LANGUAGE sql STABLE;

-- ===================== =====================

-- antes de crear el indice se revisa que no haya publicaciones con dos aceptadas
-- (si las hay, la migracion se detiene y no cambia nada)
DO $$
DECLARE
    repetidas INT;
BEGIN
    SELECT COUNT(*) INTO repetidas FROM (
        SELECT publicacion_id FROM trueques WHERE estado = 'aceptado'
         GROUP BY publicacion_id HAVING COUNT(*) > 1
    ) x;
    IF repetidas > 0 THEN
        RAISE EXCEPTION 'Hay % publicaciones con mas de una propuesta aceptada. Revisarlas antes de crear el indice.', repetidas;
    END IF;
END $$;

-- solo puede haber UNA propuesta aceptada por publicacion
-- si dos personas aceptan al mismo tiempo, PostgreSQL rechaza la segunda (crud() responde 409)
CREATE UNIQUE INDEX IF NOT EXISTS ux_trueque_aceptado
    ON trueques (publicacion_id)
 WHERE estado = 'aceptado';

COMMIT;
