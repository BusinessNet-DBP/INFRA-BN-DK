-- ================================================
-- BUSINESSNET — init.sql
-- ================================================

-- TABLA USUARIOS
CREATE TABLE IF NOT EXISTS usuarios (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ultimo_login TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

-- TABLA PERFILES
CREATE TABLE IF NOT EXISTS perfiles (
    id SERIAL PRIMARY KEY,
    usuario_id INT UNIQUE REFERENCES usuarios(id),
    nombre VARCHAR(100),
    apellido VARCHAR(100),
    bio TEXT,
    foto_url TEXT,
    deleted_at TIMESTAMP NULL
);

-- TABLA PUBLICACIONES
CREATE TABLE IF NOT EXISTS publicaciones (
    id SERIAL PRIMARY KEY,
    usuario_id INT REFERENCES usuarios(id),
    contenido TEXT NOT NULL,
    imagen_url TEXT,
    video_url TEXT,                          -- ← NUEVO
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

-- TABLA COMENTARIOS
CREATE TABLE IF NOT EXISTS comentarios (
    id SERIAL PRIMARY KEY,
    usuario_id INT REFERENCES usuarios(id),
    publicacion_id INT REFERENCES publicaciones(id),
    contenido TEXT NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

-- TABLA LIKES
CREATE TABLE IF NOT EXISTS likes (
    id SERIAL PRIMARY KEY,
    usuario_id INT REFERENCES usuarios(id),
    publicacion_id INT REFERENCES publicaciones(id),
    activo BOOLEAN DEFAULT TRUE,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- TABLA AMISTADES
CREATE TABLE IF NOT EXISTS amistades (
    id SERIAL PRIMARY KEY,
    usuario_id INT REFERENCES usuarios(id),
    amigo_id INT REFERENCES usuarios(id),
    estado VARCHAR(20) DEFAULT 'pendiente',
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

-- ================================================
-- ÍNDICES
-- ================================================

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