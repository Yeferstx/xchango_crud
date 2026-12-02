package controllers

import (
	"crypto/subtle"
	"database/sql"
	"encoding/json"
	"fmt"

	beego "github.com/beego/beego/v2/server/web"
)

// conexion a la base, se llena en main.go
var BD *sql.DB

// clave interna entre el MID y el CRUD (se llena en main.go)
// el cliente Angular nunca la conoce: solo el MID habla con el CRUD
var ClaveServicio string

// Prepare se ejecuta antes de cualquier funcion del controlador
// si la peticion no trae la clave correcta se responde 401 y no se consulta la base
func (c *CrudController) Prepare() {
	claveRecibida := c.Ctx.Input.Header("X-Clave-Servicio")

	// se compara con ConstantTimeCompare para no dar pistas por el tiempo que tarda
	iguales := subtle.ConstantTimeCompare([]byte(claveRecibida), []byte(ClaveServicio))

	if ClaveServicio == "" || iguales != 1 {
		c.responder(401, []byte(`{"error":"no autorizado: falta la clave del servicio"}`))
		c.StopRun()
	}
}

// un solo controlador sirve para todas las colecciones
// (usuarios, publicaciones, trueques, etc.)
type CrudController struct {
	beego.Controller
}

// GET /usuarios
func (c *CrudController) Listar() {
	c.llamarBD("GET", false)
}

// GET /usuarios/u1
func (c *CrudController) Obtener() {
	c.llamarBD("GET", false)
}

// POST /usuarios
func (c *CrudController) Crear() {
	c.llamarBD("POST", true)
}

// PUT /usuarios/u1
func (c *CrudController) Actualizar() {
	c.llamarBD("PUT", true)
}

// DELETE /usuarios/u1
func (c *CrudController) Borrar() {
	c.llamarBD("DELETE", false)
}

// POST /acceso-admin  con {"email": "...", "clave": "..."}
// PostgreSQL compara la contraseña con el hash (funcion verificar_admin)
// el hash nunca sale de la base: si coincide devuelve los datos del admin sin el hash
// si no coincide responde 404 (el MID lo toma como "correo o contraseña incorrectos")
func (c *CrudController) AccesoAdmin() {
	var datos struct {
		Email string `json:"email"`
		Clave string `json:"clave"`
	}
	err := json.Unmarshal(c.Ctx.Input.RequestBody, &datos)
	if err != nil || datos.Email == "" || datos.Clave == "" {
		c.responder(400, []byte(`{"error":"faltan el correo o la clave"}`))
		return
	}

	// sql.NullString porque la funcion devuelve NULL cuando no coincide
	var admin sql.NullString
	err = BD.QueryRow("SELECT verificar_admin($1, $2)::text", datos.Email, datos.Clave).Scan(&admin)
	if err != nil {
		fmt.Println("Error en la base de datos:", err)
		c.responder(500, []byte(`{"error":"fallo la consulta a la base de datos"}`))
		return
	}

	if !admin.Valid {
		c.responder(404, []byte(`{"error":"correo o clave incorrectos"}`))
		return
	}

	c.responder(200, []byte(admin.String))
}

// la funcion crud() de PostgreSQL hace el trabajo (ver sql/03_crud.sql)
// y devuelve un JSON con "codigo" y "datos"
func (c *CrudController) llamarBD(metodo string, llevaCuerpo bool) {
	coleccion := c.Ctx.Input.Param(":coleccion")
	id := c.Ctx.Input.Param(":id")

	// parametros que van a la funcion; nil llega como NULL
	var idParam interface{}
	if id != "" {
		idParam = id
	}

	var cuerpoParam interface{}
	if llevaCuerpo {
		cuerpo := c.Ctx.Input.RequestBody
		if len(cuerpo) == 0 || !json.Valid(cuerpo) {
			c.responder(400, []byte(`{"error":"el cuerpo no es un JSON valido"}`))
			return
		}
		cuerpoParam = string(cuerpo)
	}

	var respuesta string
	err := BD.QueryRow("SELECT crud($1::text, $2::text, $3::text, $4::jsonb)",
		metodo, coleccion, idParam, cuerpoParam).Scan(&respuesta)
	if err != nil {
		// se muestra el error real en la terminal para poder encontrarlo
		fmt.Println("Error en la base de datos:", err)
		mensaje, _ := json.Marshal("fallo la consulta a la base de datos: " + err.Error())
		c.responder(500, []byte(`{"error":`+string(mensaje)+`}`))
		return
	}

	var resultado struct {
		Codigo int             `json:"codigo"`
		Datos  json.RawMessage `json:"datos"`
	}
	err = json.Unmarshal([]byte(respuesta), &resultado)
	if err != nil {
		c.responder(500, []byte(`{"error":"respuesta inesperada de la base de datos"}`))
		return
	}

	if resultado.Codigo == 204 {
		c.responder(204, []byte(""))
		return
	}

	c.responder(resultado.Codigo, resultado.Datos)
}

func (c *CrudController) responder(codigo int, cuerpo []byte) {
	c.Ctx.Output.SetStatus(codigo)
	c.Ctx.Output.Header("Content-Type", "application/json; charset=utf-8")
	c.Ctx.Output.Body(cuerpo)
}
