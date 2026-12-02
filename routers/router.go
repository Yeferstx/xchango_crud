package routers

import (
	beego "github.com/beego/beego/v2/server/web"

	"xchango_crud/controllers"
)

func init() {
	// ruta solo para verificar el login de un administrador
	// (va antes de las genericas para que no se confunda con una coleccion)
	beego.Router("/acceso-admin", &controllers.CrudController{}, "post:AccesoAdmin")

	// el MID llama a estas rutas, por ejemplo GET /usuarios o PUT /trueques/tr1
	beego.Router("/:coleccion", &controllers.CrudController{}, "get:Listar;post:Crear")
	beego.Router("/:coleccion/:id", &controllers.CrudController{}, "get:Obtener;put:Actualizar;delete:Borrar")
}
