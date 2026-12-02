-- XchanGo - Deshace los cambios de 05_seguridad.sql
-- (deja la base como estaba antes; no borra ningun registro)

BEGIN;

-- se quita el indice de una sola propuesta aceptada
DROP INDEX IF EXISTS ux_trueque_aceptado;

-- se quita la funcion del login y se vuelve a la vista anterior
DROP FUNCTION IF EXISTS verificar_admin(TEXT, TEXT);

DROP VIEW IF EXISTS crud_administradores;
CREATE VIEW crud_administradores AS
    SELECT id, nombre, email, password_hash AS password, rol, estado, avatar, ultimo_acceso
      FROM administradores;

COMMIT;
