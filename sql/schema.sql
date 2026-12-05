-- =============================================================
-- Gestor de Agenda - Esquema de base de datos (Neon / PostgreSQL)
-- Se puede ejecutar varias veces sin dañar los datos existentes.
-- =============================================================

CREATE TABLE IF NOT EXISTS categorias (
    id      SERIAL PRIMARY KEY,
    nombre  VARCHAR(50) NOT NULL UNIQUE,
    color   VARCHAR(7)  NOT NULL DEFAULT '#4338CA'  -- color en formato #RRGGBB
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

-- Categorías iniciales
INSERT INTO categorias (nombre, color) VALUES
    ('Trabajo',  '#4338CA'),
    ('Estudio',  '#0EA5E9'),
    ('Personal', '#16A34A'),
    ('Salud',    '#DC2626'),
    ('Otro',     '#F59E0B')
ON CONFLICT (nombre) DO NOTHING;
