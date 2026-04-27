-- ============================================================
-- BusinessNet — init.sql
-- ============================================================

-- ── TIPOS ENUM ────────────────────────────────────────────────

CREATE TYPE tipo_cuenta AS ENUM ('persona', 'empresa');

CREATE TYPE tipo_negocio AS ENUM (
    'restaurante', 'tienda', 'servicio', 'tecnologia',
    'educacion', 'salud', 'moda', 'entretenimiento', 'otro'
);

CREATE TYPE estado_amistad AS ENUM ('pendiente', 'aceptado', 'rechazado');


-- ── USUARIOS (tabla unificada) ────────────────────────────────

CREATE TABLE IF NOT EXISTS usuarios (
    id                  SERIAL          PRIMARY KEY,
    tipo_cuenta         tipo_cuenta     NOT NULL,
    email               VARCHAR(100)    UNIQUE NOT NULL,
    password_hash       TEXT            NOT NULL,
    foto_perfil         VARCHAR(255),
    activo              BOOLEAN         DEFAULT TRUE,
    fecha_creacion      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    ultimo_login        TIMESTAMP,
    deleted_at          TIMESTAMP       NULL,

    -- Campos persona
    nombre_completo     VARCHAR(150),
    fecha_nacimiento    DATE,
    biografia           TEXT,
    ubicacion           VARCHAR(150),

    -- Campos empresa
    nombre_negocio      VARCHAR(150),
    tipo_negocio        tipo_negocio,
    descripcion_negocio TEXT,
    direccion           VARCHAR(255),
    telefono            VARCHAR(30)
);

-- ================================================
-- ÍNDICES
-- ================================================

-- ── PUBLICACIONES ─────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS publicaciones (
    id              SERIAL      PRIMARY KEY,
    usuario_id      INT         REFERENCES usuarios(id) ON DELETE CASCADE,
    contenido       TEXT        NOT NULL,
    imagen_url      TEXT,
    video_url       TEXT,
    fecha_creacion  TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP   NULL
);


-- ── COMENTARIOS ───────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS comentarios (
    id              SERIAL      PRIMARY KEY,
    usuario_id      INT         REFERENCES usuarios(id) ON DELETE CASCADE,
    publicacion_id  INT         REFERENCES publicaciones(id) ON DELETE CASCADE,
    contenido       TEXT        NOT NULL,
    fecha_creacion  TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP   NULL
);


-- ── LIKES ─────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS likes (
    id              SERIAL      PRIMARY KEY,
    usuario_id      INT         REFERENCES usuarios(id) ON DELETE CASCADE,
    publicacion_id  INT         REFERENCES publicaciones(id) ON DELETE CASCADE,
    activo          BOOLEAN     DEFAULT TRUE,
    fecha           TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (usuario_id, publicacion_id)
);


-- ── AMISTADES ─────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS amistades (
    id          SERIAL          PRIMARY KEY,
    usuario_id  INT             REFERENCES usuarios(id) ON DELETE CASCADE,
    amigo_id    INT             REFERENCES usuarios(id) ON DELETE CASCADE,
    estado      estado_amistad  DEFAULT 'pendiente',
    fecha       TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    deleted_at  TIMESTAMP       NULL,
    UNIQUE (usuario_id, amigo_id)
);


-- ── ÍNDICES ───────────────────────────────────────────────────

CREATE INDEX idx_usuarios_email          ON usuarios(email);
CREATE INDEX idx_publicaciones_usuario   ON publicaciones(usuario_id);
CREATE INDEX idx_comentarios_publicacion ON comentarios(publicacion_id);
CREATE INDEX idx_likes_publicacion       ON likes(publicacion_id);


-- ── DATOS DE PRUEBA ───────────────────────────────────────────

INSERT INTO usuarios (tipo_cuenta, email, password_hash, nombre_completo, ubicacion) VALUES
    ('persona', 'anderson@gmail.com', '$2a$12$ripq3t3mQjdhV.gPfnDjeO9woDvQvflHGgIt8oevlUZemkMdXBF3C', 'Anderson García', 'Bogotá, Colombia'),
    ('persona', 'luis@gmail.com',     '$2a$12$/M/yx9/PrATguDHUURWO2edIqwevphViNBnA//B8rGJW/yrxSRBqC', 'Luis Gómez',     'Medellín, Colombia');

INSERT INTO usuarios (tipo_cuenta, email, password_hash, nombre_negocio, tipo_negocio, descripcion_negocio, direccion, telefono) VALUES
    ('empresa', 'cafecito@gmail.com', '$2a$12$ripq3t3mQjdhV.gPfnDjeO9woDvQvflHGgIt8oevlUZemkMdXBF3C',
     'Cafecito Express', 'restaurante', 'El mejor café de la ciudad', 'Calle 10 # 5-23, Bogotá', '+57 300 123 4567');

INSERT INTO publicaciones (usuario_id, contenido) VALUES
    (1, 'Mi primera publicación'),
    (2, 'Hola mundo!'),
    (3, '¡Abrimos nueva sucursal este viernes!');

INSERT INTO comentarios (usuario_id, publicacion_id, contenido) VALUES
    (2, 1, 'Buen post!'),
    (1, 3, '¡Qué buena noticia!');

INSERT INTO likes (usuario_id, publicacion_id) VALUES (2, 1), (1, 3);

INSERT INTO amistades (usuario_id, amigo_id, estado) VALUES (1, 2, 'aceptado');
CREATE INDEX IF NOT EXISTS idx_usuarios_email        ON usuarios(email);
CREATE INDEX IF NOT EXISTS idx_usuarios_username     ON usuarios(username);
CREATE INDEX IF NOT EXISTS idx_publicaciones_usuario ON publicaciones(usuario_id);
CREATE INDEX IF NOT EXISTS idx_comentarios_publicacion ON comentarios(publicacion_id);
CREATE INDEX IF NOT EXISTS idx_likes_publicacion     ON likes(publicacion_id);

-- ================================================
-- DATOS DE PRUEBA
-- ================================================

-- Usuarios
INSERT INTO usuarios (username, email, password_hash) VALUES
('Anderson123', 'Anderson@gmail.com', '$2a$12$/M/yx9/PrATguDHUURWO2edIqwevphViNBnA//B8rGJW/yrxSRBqC'),
('Luis456',     'Luis@gmail.com',     '$2b$12$wGYq9xQt6W66soRYGE.1LeGrUw2bMcYLG/xeZc9Q5H5zwzQXqjq0G')
ON CONFLICT DO NOTHING;

-- Perfiles
INSERT INTO perfiles (usuario_id, nombre, apellido, bio) VALUES
(1, 'Juan',  'Perez', 'Hola soy Juan'),
(2, 'Maria', 'Gomez', 'Hola soy Maria')
ON CONFLICT DO NOTHING;

-- Publicaciones (con video_url incluido)
INSERT INTO publicaciones (usuario_id, contenido, imagen_url, video_url) VALUES
(1, 'Mi primera publicación', NULL, NULL),
(2, 'Hola mundo!',            NULL, NULL)
ON CONFLICT DO NOTHING;

-- Comentarios
INSERT INTO comentarios (usuario_id, publicacion_id, contenido) VALUES
(2, 1, 'Buen post!')
ON CONFLICT DO NOTHING;

-- Likes
INSERT INTO likes (usuario_id, publicacion_id) VALUES
(2, 1)
ON CONFLICT DO NOTHING;

-- Amistades
INSERT INTO amistades (usuario_id, amigo_id, estado) VALUES
(1, 2, 'aceptado')
ON CONFLICT DO NOTHING;
