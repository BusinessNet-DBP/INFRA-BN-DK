-- TABLA USUARIOS (LOGIN)

CREATE TABLE if not exists usuarios (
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

CREATE TABLE if not exists perfiles (
    id SERIAL PRIMARY KEY,
    usuario_id INT UNIQUE REFERENCES usuarios(id),
    nombre VARCHAR(100),
    apellido VARCHAR(100),
    bio TEXT,
    foto_url TEXT,
    deleted_at TIMESTAMP NULL
);

-- TABLA PUBLICACIONES

CREATE TABLE if not exists publicaciones (
    id SERIAL PRIMARY KEY,
    usuario_id INT REFERENCES usuarios(id),
    contenido TEXT NOT NULL,
    imagen_url TEXT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

-- TABLA COMENTARIOS

CREATE TABLE if not exists comentarios (
    id SERIAL PRIMARY KEY,
    usuario_id INT REFERENCES usuarios(id),
    publicacion_id INT REFERENCES publicaciones(id),
    contenido TEXT NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

-- TABLA LIKES

CREATE TABLE if not exists likes (
    id SERIAL PRIMARY KEY,
    usuario_id INT REFERENCES usuarios(id),
    publicacion_id INT REFERENCES publicaciones(id),
    activo BOOLEAN DEFAULT TRUE,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- TABLA AMISTADES

CREATE TABLE if not exists amistades (
    id SERIAL PRIMARY KEY,
    usuario_id INT REFERENCES usuarios(id),
    amigo_id INT REFERENCES usuarios(id),
    estado VARCHAR(20) DEFAULT 'pendiente',
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);


-- ÍNDICES (LOGIN + PERFORMANCE)

CREATE INDEX idx_usuarios_email ON usuarios(email);
CREATE INDEX idx_usuarios_username ON usuarios(username);
CREATE INDEX idx_publicaciones_usuario ON publicaciones(usuario_id);
CREATE INDEX idx_comentarios_publicacion ON comentarios(publicacion_id);
CREATE INDEX idx_likes_publicacion ON likes(publicacion_id);


-- INSERTS DE PRUEBA

-- Usuarios
INSERT INTO usuarios (username, email, password_hash)
VALUES 
('Anderson123', 'Anderson@gmail.com', '$2a$12$/M/yx9/PrATguDHUURWO2edIqwevphViNBnA//B8rGJW/yrxSRBqC'),
('Luis456', 'Luis@gmail.com', '$2a$12$/M/yx9/PrATguDHUURWO2edIqwevphViNBnA//B8rGJW/yrxSRBqC');

-- Perfiles
INSERT INTO perfiles (usuario_id, nombre, apellido, bio)
VALUES
(1, 'Juan', 'Perez', 'Hola soy Juan'),
(2, 'Maria', 'Gomez', 'Hola soy Maria');

-- Publicaciones
INSERT INTO publicaciones (usuario_id, contenido)
VALUES
(1, 'Mi primera publicación'),
(2, 'Hola mundo!');

-- Comentarios
INSERT INTO comentarios (usuario_id, publicacion_id, contenido)
VALUES
(2, 1, 'Buen post!');

-- Likes
INSERT INTO likes (usuario_id, publicacion_id)
VALUES
(2, 1);

-- Amistades
INSERT INTO amistades (usuario_id, amigo_id, estado)
VALUES
(1, 2, 'aceptado');