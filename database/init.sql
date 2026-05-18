-- ============================================================
-- BusinessNet — init.sql
-- ============================================================

CREATE TYPE tipo_cuenta    AS ENUM ('persona', 'empresa');
CREATE TYPE tipo_negocio   AS ENUM ('restaurante','tienda','servicio','tecnologia','educacion','salud','moda','entretenimiento','otro');
CREATE TYPE estado_amistad AS ENUM ('pendiente','aceptado','rechazado');

-- ── USUARIOS ──────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS usuarios (
    id                  SERIAL        PRIMARY KEY,
    tipo_cuenta         tipo_cuenta   NOT NULL,
    email               VARCHAR(100)  UNIQUE NOT NULL,
    password_hash       TEXT          NOT NULL,
    foto_perfil         VARCHAR(255),
    activo              BOOLEAN       DEFAULT TRUE,
    fecha_creacion      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    ultimo_login        TIMESTAMP,
    deleted_at          TIMESTAMP     NULL,
    nombre_completo     VARCHAR(150),
    fecha_nacimiento    DATE,
    biografia           TEXT,
    ubicacion           VARCHAR(150),
    nombre_negocio      VARCHAR(150),
    tipo_negocio        tipo_negocio,
    descripcion_negocio TEXT,
    direccion           VARCHAR(255),
    telefono            VARCHAR(30)
);

-- ── PUBLICACIONES ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS publicaciones (
    id              SERIAL      PRIMARY KEY,
    usuario_id      INT         REFERENCES usuarios(id) ON DELETE CASCADE,
    contenido       TEXT        NOT NULL,
    imagen_url      TEXT,
    video_url       TEXT,
    categoria       VARCHAR(50) DEFAULT 'general',
    vistas          INT         DEFAULT 0,
    fecha_creacion  TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP   NULL
);

-- ── COMENTARIOS ───────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS comentarios (
    id              SERIAL    PRIMARY KEY,
    usuario_id      INT       REFERENCES usuarios(id) ON DELETE CASCADE,
    publicacion_id  INT       REFERENCES publicaciones(id) ON DELETE CASCADE,
    contenido       TEXT      NOT NULL,
    fecha_creacion  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP NULL
);

-- ── RESPUESTAS A COMENTARIOS ──────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS respuestas (
    id              SERIAL    PRIMARY KEY,
    usuario_id      INT       REFERENCES usuarios(id) ON DELETE CASCADE,
    comentario_id   INT       REFERENCES comentarios(id) ON DELETE CASCADE,
    contenido       TEXT      NOT NULL,
    fecha_creacion  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP NULL
);

-- ── LIKES PUBLICACIONES ───────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS likes (
    id              SERIAL    PRIMARY KEY,
    usuario_id      INT       REFERENCES usuarios(id) ON DELETE CASCADE,
    publicacion_id  INT       REFERENCES publicaciones(id) ON DELETE CASCADE,
    activo          BOOLEAN   DEFAULT TRUE,
    fecha           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (usuario_id, publicacion_id)
);

-- ── LIKES COMENTARIOS ─────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS likes_comentarios (
    id              SERIAL    PRIMARY KEY,
    usuario_id      INT       REFERENCES usuarios(id) ON DELETE CASCADE,
    comentario_id   INT       REFERENCES comentarios(id) ON DELETE CASCADE,
    activo          BOOLEAN   DEFAULT TRUE,
    fecha           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (usuario_id, comentario_id)
);

-- ── AMISTADES ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS amistades (
    id          SERIAL          PRIMARY KEY,
    usuario_id  INT             REFERENCES usuarios(id) ON DELETE CASCADE,
    amigo_id    INT             REFERENCES usuarios(id) ON DELETE CASCADE,
    estado      estado_amistad  DEFAULT 'pendiente',
    fecha       TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    deleted_at  TIMESTAMP       NULL,
    UNIQUE (usuario_id, amigo_id)
);

-- ── SEGUIDORES ────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS seguidores (
    id          SERIAL    PRIMARY KEY,
    seguidor_id INT       REFERENCES usuarios(id) ON DELETE CASCADE,
    seguido_id  INT       REFERENCES usuarios(id) ON DELETE CASCADE,
    fecha       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (seguidor_id, seguido_id)
);

-- ── ÍNDICES ───────────────────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_usuarios_email              ON usuarios(email);
CREATE INDEX IF NOT EXISTS idx_publicaciones_usuario       ON publicaciones(usuario_id);
CREATE INDEX IF NOT EXISTS idx_publicaciones_categoria     ON publicaciones(categoria);
CREATE INDEX IF NOT EXISTS idx_comentarios_publicacion     ON comentarios(publicacion_id);
CREATE INDEX IF NOT EXISTS idx_respuestas_comentario       ON respuestas(comentario_id);
CREATE INDEX IF NOT EXISTS idx_likes_publicacion           ON likes(publicacion_id);
CREATE INDEX IF NOT EXISTS idx_likes_com_comentario        ON likes_comentarios(comentario_id);
CREATE INDEX IF NOT EXISTS idx_seguidores_seguido          ON seguidores(seguido_id);
CREATE INDEX IF NOT EXISTS idx_seguidores_seguidor         ON seguidores(seguidor_id);

-- ── DATOS DE PRUEBA ───────────────────────────────────────────────────────────
INSERT INTO usuarios (tipo_cuenta, email, password_hash, nombre_completo, ubicacion) VALUES
    ('persona', 'anderson@gmail.com', '$2a$12$ripq3t3mQjdhV.gPfnDjeO9woDvQvflHGgIt8oevlUZemkMdXBF3C', 'Anderson García', 'Bogotá, Colombia'),
    ('persona', 'luis@gmail.com',     '$2a$12$/M/yx9/PrATguDHUURWO2edIqwevphViNBnA//B8rGJW/yrxSRBqC', 'Luis Gómez',      'Medellín, Colombia')
ON CONFLICT DO NOTHING;

INSERT INTO usuarios (tipo_cuenta, email, password_hash, nombre_negocio, tipo_negocio, descripcion_negocio, direccion, telefono) VALUES
    ('empresa', 'cafecito@gmail.com', '$2a$12$ripq3t3mQjdhV.gPfnDjeO9woDvQvflHGgIt8oevlUZemkMdXBF3C',
     'Cafecito Express', 'restaurante', 'El mejor café de la ciudad', 'Calle 10 # 5-23, Bogotá', '+57 300 123 4567')
ON CONFLICT DO NOTHING;

INSERT INTO publicaciones (usuario_id, contenido, categoria) VALUES
    (1, 'Mi primera publicación',              'general'),
    (2, 'Hola mundo!',                         'general'),
    (3, '¡Abrimos nueva sucursal este viernes!', 'retail')
ON CONFLICT DO NOTHING;

INSERT INTO comentarios (usuario_id, publicacion_id, contenido) VALUES
    (2, 1, 'Buen post!'),
    (1, 3, '¡Qué buena noticia!')
ON CONFLICT DO NOTHING;

INSERT INTO likes (usuario_id, publicacion_id) VALUES
    (2, 1), (1, 3)
ON CONFLICT DO NOTHING;

INSERT INTO amistades (usuario_id, amigo_id, estado) VALUES
    (1, 2, 'aceptado')
ON CONFLICT DO NOTHING;

INSERT INTO seguidores (seguidor_id, seguido_id) VALUES
    (1, 2)
ON CONFLICT DO NOTHING;