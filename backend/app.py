"""API REST del Gestor de Agenda.

FastAPI + PostgreSQL serverless en Neon. Se despliega en Vercel tomando
esta carpeta (backend/) como raíz del proyecto.

Endpoints:
    GET    /api/health
    GET    /api/categorias
    GET    /api/eventos?desde=AAAA-MM-DD&hasta=AAAA-MM-DD
    GET    /api/eventos/{id}
    POST   /api/eventos
    PUT    /api/eventos/{id}
    DELETE /api/eventos/{id}
"""

import os
from datetime import date, time
from pathlib import Path
from typing import List, Optional

import psycopg
from fastapi import FastAPI, HTTPException, Query, Response
from fastapi.middleware.cors import CORSMiddleware
from psycopg.rows import dict_row
from pydantic import BaseModel, Field, field_validator, model_validator


def _cargar_env_local() -> None:
    """Lee backend/.env en desarrollo local (en Vercel no existe)."""
    archivo = Path(__file__).with_name(".env")
    if not archivo.exists():
        return
    for linea in archivo.read_text().splitlines():
        if "=" in linea and not linea.lstrip().startswith("#"):
            clave, valor = linea.split("=", 1)
            os.environ.setdefault(clave.strip(), valor.strip())


_cargar_env_local()

# La integración de Neon en Vercel crea DATABASE_URL (y también POSTGRES_URL).
DATABASE_URL = os.getenv("DATABASE_URL") or os.getenv("POSTGRES_URL")

SCHEMA_SQL = """
CREATE TABLE IF NOT EXISTS categorias (
    id      SERIAL PRIMARY KEY,
    nombre  VARCHAR(50) NOT NULL UNIQUE,
    color   VARCHAR(7)  NOT NULL DEFAULT '#4338CA'
);
CREATE TABLE IF NOT EXISTS eventos (
    id            SERIAL PRIMARY KEY,
    titulo        VARCHAR(120) NOT NULL,
    descripcion   TEXT         NOT NULL DEFAULT '',
    fecha         DATE         NOT NULL,
    hora_inicio   TIME         NOT NULL,
    hora_fin      TIME,
    ubicacion     VARCHAR(150) NOT NULL DEFAULT '',
    categoria_id  INTEGER      NOT NULL REFERENCES categorias(id) ON DELETE RESTRICT,
    creado_en     TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    actualizado_en TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_horas CHECK (hora_fin IS NULL OR hora_fin > hora_inicio)
);
CREATE INDEX IF NOT EXISTS idx_eventos_fecha ON eventos (fecha);
INSERT INTO categorias (nombre, color) VALUES
    ('Trabajo', '#4338CA'), ('Estudio', '#0EA5E9'), ('Personal', '#16A34A'),
    ('Salud', '#DC2626'), ('Otro', '#F59E0B')
ON CONFLICT (nombre) DO NOTHING;
"""

app = FastAPI(
    title="Gestor de Agenda API",
    description="API REST para el Gestor de Agenda (Flutter + Neon).",
    version="1.0.0",
)

# La app web (GitHub Pages) y la app Android consumen la API desde otro origen.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

_esquema_listo = False


def conectar() -> psycopg.Connection:
    """Abre una conexión nueva (en serverless no se mantiene un pool)."""
    global _esquema_listo
    if not DATABASE_URL:
        raise HTTPException(500, "Falta la variable de entorno DATABASE_URL")
    conexion = psycopg.connect(DATABASE_URL, row_factory=dict_row, connect_timeout=10)
    if not _esquema_listo:
        # Crea las tablas la primera vez (las sentencias son idempotentes).
        with conexion.cursor() as cursor:
            cursor.execute(SCHEMA_SQL)
        conexion.commit()
        _esquema_listo = True
    return conexion


# ----------------------------- Esquemas -----------------------------


class Categoria(BaseModel):
    id: int
    nombre: str
    color: str


class EventoEntrada(BaseModel):
    titulo: str = Field(min_length=1, max_length=120)
    descripcion: str = Field(default="", max_length=2000)
    fecha: date
    hora_inicio: time
    hora_fin: Optional[time] = None
    ubicacion: str = Field(default="", max_length=150)
    categoria_id: int

    @field_validator("titulo")
    @classmethod
    def titulo_no_vacio(cls, valor: str) -> str:
        valor = valor.strip()
        if not valor:
            raise ValueError("El título es obligatorio")
        return valor

    @model_validator(mode="after")
    def validar_horas(self) -> "EventoEntrada":
        if self.hora_fin is not None and self.hora_fin <= self.hora_inicio:
            raise ValueError("La hora de fin debe ser posterior a la de inicio")
        return self


class Evento(EventoEntrada):
    id: int
    categoria_nombre: str
    categoria_color: str


SELECT_EVENTO = """
    SELECT e.id, e.titulo, e.descripcion, e.fecha, e.hora_inicio, e.hora_fin,
           e.ubicacion, e.categoria_id,
           c.nombre AS categoria_nombre, c.color AS categoria_color
    FROM eventos e
    JOIN categorias c ON c.id = e.categoria_id
"""


def _validar_categoria(cursor: psycopg.Cursor, categoria_id: int) -> None:
    cursor.execute("SELECT 1 FROM categorias WHERE id = %s", (categoria_id,))
    if cursor.fetchone() is None:
        raise HTTPException(422, "La categoría no existe")


def _obtener_evento(cursor: psycopg.Cursor, evento_id: int) -> dict:
    cursor.execute(SELECT_EVENTO + " WHERE e.id = %s", (evento_id,))
    fila = cursor.fetchone()
    if fila is None:
        raise HTTPException(404, "Evento no encontrado")
    return fila


# ----------------------------- Endpoints -----------------------------


@app.get("/")
def raiz():
    return {"mensaje": "Gestor de Agenda API", "documentacion": "/docs"}


@app.get("/api/health")
def health():
    with conectar() as conexion:
        conexion.execute("SELECT 1")
    return {"estado": "ok"}


@app.get("/api/categorias", response_model=List[Categoria])
def listar_categorias():
    with conectar() as conexion:
        return conexion.execute(
            "SELECT id, nombre, color FROM categorias ORDER BY id"
        ).fetchall()


@app.get("/api/eventos", response_model=List[Evento])
def listar_eventos(
    desde: Optional[date] = Query(None, description="Fecha inicial (incluida)"),
    hasta: Optional[date] = Query(None, description="Fecha final (incluida)"),
):
    condiciones, parametros = [], []
    if desde:
        condiciones.append("e.fecha >= %s")
        parametros.append(desde)
    if hasta:
        condiciones.append("e.fecha <= %s")
        parametros.append(hasta)
    where = (" WHERE " + " AND ".join(condiciones)) if condiciones else ""
    with conectar() as conexion:
        return conexion.execute(
            SELECT_EVENTO + where + " ORDER BY e.fecha, e.hora_inicio",
            parametros,
        ).fetchall()


@app.get("/api/eventos/{evento_id}", response_model=Evento)
def obtener_evento(evento_id: int):
    with conectar() as conexion, conexion.cursor() as cursor:
        return _obtener_evento(cursor, evento_id)


@app.post("/api/eventos", response_model=Evento, status_code=201)
def crear_evento(evento: EventoEntrada):
    with conectar() as conexion, conexion.cursor() as cursor:
        _validar_categoria(cursor, evento.categoria_id)
        cursor.execute(
            """
            INSERT INTO eventos (titulo, descripcion, fecha, hora_inicio,
                                 hora_fin, ubicacion, categoria_id)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
            RETURNING id
            """,
            (
                evento.titulo,
                evento.descripcion,
                evento.fecha,
                evento.hora_inicio,
                evento.hora_fin,
                evento.ubicacion,
                evento.categoria_id,
            ),
        )
        nuevo_id = cursor.fetchone()["id"]
        return _obtener_evento(cursor, nuevo_id)


@app.put("/api/eventos/{evento_id}", response_model=Evento)
def actualizar_evento(evento_id: int, evento: EventoEntrada):
    with conectar() as conexion, conexion.cursor() as cursor:
        _validar_categoria(cursor, evento.categoria_id)
        cursor.execute(
            """
            UPDATE eventos
            SET titulo = %s, descripcion = %s, fecha = %s, hora_inicio = %s,
                hora_fin = %s, ubicacion = %s, categoria_id = %s,
                actualizado_en = NOW()
            WHERE id = %s
            """,
            (
                evento.titulo,
                evento.descripcion,
                evento.fecha,
                evento.hora_inicio,
                evento.hora_fin,
                evento.ubicacion,
                evento.categoria_id,
                evento_id,
            ),
        )
        if cursor.rowcount == 0:
            raise HTTPException(404, "Evento no encontrado")
        return _obtener_evento(cursor, evento_id)


@app.delete("/api/eventos/{evento_id}", status_code=204)
def eliminar_evento(evento_id: int):
    with conectar() as conexion, conexion.cursor() as cursor:
        cursor.execute("DELETE FROM eventos WHERE id = %s", (evento_id,))
        if cursor.rowcount == 0:
            raise HTTPException(404, "Evento no encontrado")
    return Response(status_code=204)
