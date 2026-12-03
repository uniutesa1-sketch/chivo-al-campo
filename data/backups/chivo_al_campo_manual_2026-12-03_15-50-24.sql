-- ============================================================================
-- RESPALDO OFICIAL DE BASE DE DATOS (.SQL) - RESTAURANTE CHIVO AL CAMPO SRL
-- Universidad Tecnológica de Santiago (UTESA) - Proyecto Integrador
-- ============================================================================
-- Empresa:          Restaurante Chivo al Campo SRL
-- RNC DGII:         132-90740-1
-- Fecha Generación: 2026-12-03T19:50:24.011Z
-- Tipo de Respaldo: MANUAL
-- Generado Por:     Gerencia
-- Estándar SQL:     ANSI SQL / MySQL 8.0+ / MariaDB / PostgreSQL compatible
-- ============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
START TRANSACTION;

-- ----------------------------------------------------------------------------
-- 1. Configuración Institucional del Restaurante
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS restaurante (
  id INT PRIMARY KEY,
  nombre VARCHAR(180) NOT NULL,
  rnc VARCHAR(30) NOT NULL,
  direccion VARCHAR(255),
  telefono VARCHAR(40),
  email VARCHAR(120),
  itbis_porcentaje DECIMAL(5,4) DEFAULT 0.1800,
  propina_legal_porcentaje DECIMAL(5,4) DEFAULT 0.1000
);
DELETE FROM restaurante;
INSERT INTO restaurante (id, nombre, rnc, direccion, telefono, email, itbis_porcentaje, propina_legal_porcentaje) VALUES (1, 'Restaurante Chivo al Campo SRL', '132-90740-1', 'Carretera Duarte Km 2, Villa Elisa, Monte Cristi, R.D.', '(809) 555-0199', 'contacto@chivoalcampo.com.do', 0.18, 0.1);

-- ----------------------------------------------------------------------------
-- 2. Secuencias Fiscales Electrónicas DGII (Ley 32-23)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ncf_config (
  id INT PRIMARY KEY,
  e31_prefijo VARCHAR(10),
  e31_secuencia INT DEFAULT 0,
  e32_prefijo VARCHAR(10),
  e32_secuencia INT DEFAULT 0,
  e34_prefijo VARCHAR(10),
  e34_secuencia INT DEFAULT 0
);
DELETE FROM ncf_config;
INSERT INTO ncf_config (id, e31_prefijo, e31_secuencia, e32_prefijo, e32_secuencia, e34_prefijo, e34_secuencia) VALUES (1, 'E31', 6, 'E32', 19, 'E34', 2);

-- ----------------------------------------------------------------------------
-- 3. Usuarios del Sistema y Seguridad 2FA (3 registros)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS usuarios (
  id INT PRIMARY KEY,
  usuario VARCHAR(60) NOT NULL UNIQUE,
  password_hash VARCHAR(128) NOT NULL,
  nombre VARCHAR(120) NOT NULL,
  rol VARCHAR(60) NOT NULL,
  email VARCHAR(120),
  totp_enabled TINYINT(1) DEFAULT 0,
  totp_activado_en VARCHAR(40)
);
DELETE FROM usuarios;
INSERT INTO usuarios (id, usuario, password_hash, nombre, rol, email, totp_enabled, totp_activado_en) VALUES (1, 'admin', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'Jeremi Santos', 'Gerente General', 'gerencia@chivoalcampo.com.do', 0, NULL);
INSERT INTO usuarios (id, usuario, password_hash, nombre, rol, email, totp_enabled, totp_activado_en) VALUES (2, 'caja', '69550b71946de3d414e5b72e50529944a958e998a96e95c1064f7b2c589000a6', 'Yomaira Cruz', 'Cajera Principal', 'caja@chivoalcampo.com.do', 0, NULL);
INSERT INTO usuarios (id, usuario, password_hash, nombre, rol, email, totp_enabled, totp_activado_en) VALUES (3, 'chef', '443c683b544b82d338be985ef35e8d98d28a313e6d2bc6ec54a7cb08252277d3', 'Carlos Peña', 'Chef Ejecutivo', 'cocina@chivoalcampo.com.do', 0, NULL);

-- ----------------------------------------------------------------------------
-- 4. Mesas del Salón (9 registros)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mesas (
  id INT PRIMARY KEY,
  nombre VARCHAR(60) NOT NULL,
  capacidad INT DEFAULT 4,
  estado VARCHAR(30) DEFAULT 'disponible'
);
DELETE FROM mesas;
INSERT INTO mesas (id, nombre, capacidad, estado) VALUES (1, 'Mesa 01', 4, 'disponible');
INSERT INTO mesas (id, nombre, capacidad, estado) VALUES (2, 'Mesa 02', 2, 'disponible');
INSERT INTO mesas (id, nombre, capacidad, estado) VALUES (3, 'Mesa 03', 4, 'disponible');
INSERT INTO mesas (id, nombre, capacidad, estado) VALUES (4, 'Mesa 04', 6, 'disponible');
INSERT INTO mesas (id, nombre, capacidad, estado) VALUES (5, 'Mesa 05', 4, 'disponible');
INSERT INTO mesas (id, nombre, capacidad, estado) VALUES (6, 'Mesa 06', 8, 'disponible');
INSERT INTO mesas (id, nombre, capacidad, estado) VALUES (7, 'Mesa 07', 4, 'disponible');
INSERT INTO mesas (id, nombre, capacidad, estado) VALUES (8, 'Mesa 08', 4, 'disponible');
INSERT INTO mesas (id, nombre, capacidad, estado) VALUES (99, 'DELIVERY (Mesa Virtual)', 0, 'disponible');

-- ----------------------------------------------------------------------------
-- 5. Catálogo Gastronómico de Platos (10 registros)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS platos (
  id INT PRIMARY KEY,
  nombre VARCHAR(140) NOT NULL,
  categoria VARCHAR(60),
  precio DECIMAL(10,2) NOT NULL,
  descripcion TEXT,
  imagen VARCHAR(255),
  disponible TINYINT(1) DEFAULT 1
);
DELETE FROM platos;
INSERT INTO platos (id, nombre, categoria, precio, descripcion, imagen, disponible) VALUES (1, 'Servicio de Chivo Liniero', 'Carnes', 650, 'Chivo tierno estofado al estilo tradicional de Monte Cristi con orégano silvestre, ají gustoso y salsa criolla reducida.', '/assets/images/chivo_liniero.jpg', 1);
INSERT INTO platos (id, nombre, categoria, precio, descripcion, imagen, disponible) VALUES (2, 'Chivo Asado Familiar', 'Carnes', 720, 'Cortes selectos de chivo marinados 24 horas y dorados lentamente a fuego de leña hasta obtener costra crujiente.', '/assets/images/chivo_asado.jpg', 1);
INSERT INTO platos (id, nombre, categoria, precio, descripcion, imagen, disponible) VALUES (3, 'Tostones Crujientes Criollos', 'Guarniciones', 150, 'Ración de plátanos verdes fritos en dos tiempos, sazonados con sal marina y servidos con mojo especial de ajo y perejil.', '/assets/images/tostones.jpg', 1);
INSERT INTO platos (id, nombre, categoria, precio, descripcion, imagen, disponible) VALUES (4, 'Arroz Blanco y Habichuelas', 'Guarniciones', 180, 'La clásica bandera dominicana con arroz grano largo brillante y habichuelas rojas guisadas con auyama y sofrito criollo.', '/assets/images/arroz_habichuelas.jpg', 1);
INSERT INTO platos (id, nombre, categoria, precio, descripcion, imagen, disponible) VALUES (5, 'Moro de Guandules con Coco', 'Guarniciones', 200, 'Arroz cocido con guandules frescos, leche de coco y verduras aromáticas de los campos de Monte Cristi.', '/assets/images/moro_guandules.jpg', 1);
INSERT INTO platos (id, nombre, categoria, precio, descripcion, imagen, disponible) VALUES (6, 'Jugo Natural de Chinola', 'Bebidas', 120, 'Extracto 100% natural de maracuyá / chinola campesina, servido bien frío con hielo picado.', '/assets/images/jugo_chinola.jpg', 1);
INSERT INTO platos (id, nombre, categoria, precio, descripcion, imagen, disponible) VALUES (7, 'Cerveza Presidente Vestida de Novia', 'Bebidas', 220, 'Cerveza nacional dominicana servida a punto de escarcha (650ml).', '/assets/images/cerveza_presidente.jpg', 1);
INSERT INTO platos (id, nombre, categoria, precio, descripcion, imagen, disponible) VALUES (8, 'Refresco Embotellado', 'Bebidas', 75, 'Refrescos variados (Coca Cola, Sprite, Country Club Frambuesa).', '/assets/images/refresco_embotellado.jpg', 1);
INSERT INTO platos (id, nombre, categoria, precio, descripcion, imagen, disponible) VALUES (9, 'Majarete Tradicional con Canela', 'Postres', 160, 'Cremoso postre de maíz tierno molido en leche con canela molida, vainilla y nuez moscada.', '/assets/images/majarete.jpg', 1);
INSERT INTO platos (id, nombre, categoria, precio, descripcion, imagen, disponible) VALUES (10, 'Dulce de Leche Cortada', 'Postres', 150, 'Dulce artesanal en almíbar especiado con canela y limón al estilo campesino liniero.', '/assets/images/dulce_leche.jpg', 1);

-- ----------------------------------------------------------------------------
-- 6. Comandas y Pedidos KDS (27 registros)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS pedidos (
  id VARCHAR(40) PRIMARY KEY,
  mesa_id INT,
  mesa_nombre VARCHAR(60),
  estatus VARCHAR(30),
  pagado TINYINT(1) DEFAULT 0,
  total DECIMAL(12,2) DEFAULT 0.00,
  fecha VARCHAR(40),
  items_json TEXT
);
DELETE FROM pedidos;
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2001', 1, 'Mesa 01', 'despachado', 1, 997.97, '2026-11-16T11:45:00.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":1,"categoria":"Guarniciones","subtotal":150},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":1,"categoria":"Bebidas","subtotal":120}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2002', 2, 'Mesa 02', 'despachado', 1, 1475.25, '2026-11-16T12:15:30.000Z', '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":1,"categoria":"Carnes","subtotal":720},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":1,"categoria":"Guarniciones","subtotal":200},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":2,"categoria":"Bebidas","subtotal":440}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2003', 4, 'Mesa 04', 'despachado', 1, 2343.05, '2026-11-16T12:40:10.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":2,"categoria":"Guarniciones","subtotal":300},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":2,"categoria":"Bebidas","subtotal":240},{"id":9,"nombre":"Majarete Tradicional con Canela","precio":160,"cantidad":2,"categoria":"Postres","subtotal":320}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2004', 3, 'Mesa 03', 'despachado', 1, 981.7, '2026-11-16T13:10:00.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":4,"nombre":"Arroz Blanco y Habichuelas","precio":180,"cantidad":1,"categoria":"Guarniciones","subtotal":180},{"id":8,"nombre":"Refresco Embotellado","precio":75,"cantidad":1,"categoria":"Bebidas","subtotal":75}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2005', 99, 'DELIVERY (Mesa 99)', 'despachado', 1, 2250, '2026-11-16T13:35:45.000Z', '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":2,"categoria":"Carnes","subtotal":1440},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":3,"categoria":"Guarniciones","subtotal":450},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":3,"categoria":"Bebidas","subtotal":360}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2006', 5, 'Mesa 05', 'despachado', 1, 3590.51, '2026-11-16T14:05:20.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":3,"categoria":"Carnes","subtotal":1950},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":2,"categoria":"Guarniciones","subtotal":400},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":3,"categoria":"Bebidas","subtotal":660},{"id":10,"nombre":"Dulce de Leche Cortada","precio":150,"cantidad":2,"categoria":"Postres","subtotal":300}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2007', 6, 'Mesa 06', 'despachado', 1, 1366.78, '2026-11-16T14:45:00.000Z', '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":1,"categoria":"Carnes","subtotal":720},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":2,"categoria":"Guarniciones","subtotal":300},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":2,"categoria":"Bebidas","subtotal":240}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2008', 1, 'Mesa 01', 'despachado', 1, 835.25, '2026-11-16T15:20:15.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":1,"categoria":"Bebidas","subtotal":120}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2009', 2, 'Mesa 02', 'despachado', 1, 2104.41, '2026-11-16T18:30:00.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":1,"categoria":"Guarniciones","subtotal":200},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":2,"categoria":"Bebidas","subtotal":440}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2010', 4, 'Mesa 04', 'despachado', 1, 2050.17, '2026-11-16T19:15:22.000Z', '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":2,"categoria":"Carnes","subtotal":1440},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":2,"categoria":"Guarniciones","subtotal":300},{"id":8,"nombre":"Refresco Embotellado","precio":75,"cantidad":2,"categoria":"Bebidas","subtotal":150}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2011', 5, 'Mesa 05', 'despachado', 1, 4469.15, '2026-11-15T12:30:00.000Z', '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":3,"categoria":"Carnes","subtotal":2160},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":3,"categoria":"Guarniciones","subtotal":600},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":4,"categoria":"Bebidas","subtotal":880},{"id":9,"nombre":"Majarete Tradicional con Canela","precio":160,"cantidad":3,"categoria":"Postres","subtotal":480}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2012', 4, 'Mesa 04', 'despachado', 1, 1995.93, '2026-11-15T13:15:10.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":2,"categoria":"Guarniciones","subtotal":300},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":2,"categoria":"Bebidas","subtotal":240}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2013', 1, 'Mesa 01', 'despachado', 1, 949.15, '2026-11-15T14:00:00.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":1,"categoria":"Guarniciones","subtotal":150},{"id":8,"nombre":"Refresco Embotellado","precio":75,"cantidad":1,"categoria":"Bebidas","subtotal":75}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2014', 99, 'DELIVERY (Mesa 99)', 'despachado', 1, 1900, '2026-11-15T14:45:30.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":4,"nombre":"Arroz Blanco y Habichuelas","precio":180,"cantidad":2,"categoria":"Guarniciones","subtotal":360},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":2,"categoria":"Bebidas","subtotal":240}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2015', 3, 'Mesa 03', 'despachado', 1, 1475.25, '2026-11-15T19:40:00.000Z', '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":1,"categoria":"Carnes","subtotal":720},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":1,"categoria":"Guarniciones","subtotal":200},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":2,"categoria":"Bebidas","subtotal":440}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2016', 6, 'Mesa 06', 'despachado', 1, 4989.83, '2026-11-14T13:00:00.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":4,"categoria":"Carnes","subtotal":2600},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":3,"categoria":"Guarniciones","subtotal":450},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":5,"categoria":"Bebidas","subtotal":1100},{"id":10,"nombre":"Dulce de Leche Cortada","precio":150,"cantidad":3,"categoria":"Postres","subtotal":450}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2017', 2, 'Mesa 02', 'despachado', 1, 1030.51, '2026-11-14T13:50:20.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":4,"nombre":"Arroz Blanco y Habichuelas","precio":180,"cantidad":1,"categoria":"Guarniciones","subtotal":180},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":1,"categoria":"Bebidas","subtotal":120}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2018', 5, 'Mesa 05', 'despachado', 1, 2158.64, '2026-11-14T14:30:00.000Z', '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":2,"categoria":"Carnes","subtotal":1440},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":2,"categoria":"Guarniciones","subtotal":400},{"id":8,"nombre":"Refresco Embotellado","precio":75,"cantidad":2,"categoria":"Bebidas","subtotal":150}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2019', 4, 'Mesa 04', 'despachado', 1, 2212.88, '2026-11-14T20:10:00.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":2,"categoria":"Guarniciones","subtotal":300},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":2,"categoria":"Bebidas","subtotal":440}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2020', 4, 'Mesa 04', 'despachado', 1, 2993.9, '2026-11-13T12:45:00.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":3,"categoria":"Carnes","subtotal":1950},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":3,"categoria":"Guarniciones","subtotal":450},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":3,"categoria":"Bebidas","subtotal":360}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2021', 1, 'Mesa 01', 'despachado', 1, 1079.32, '2026-11-13T13:40:15.000Z', '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":1,"categoria":"Carnes","subtotal":720},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":1,"categoria":"Guarniciones","subtotal":200},{"id":8,"nombre":"Refresco Embotellado","precio":75,"cantidad":1,"categoria":"Bebidas","subtotal":75}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2022', 99, 'DELIVERY (Mesa 99)', 'despachado', 1, 920, '2026-11-13T19:30:00.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":1,"categoria":"Guarniciones","subtotal":150},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":1,"categoria":"Bebidas","subtotal":120}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2023', 3, 'Mesa 03', 'despachado', 1, 1030.51, '2026-11-12T12:30:00.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":4,"nombre":"Arroz Blanco y Habichuelas","precio":180,"cantidad":1,"categoria":"Guarniciones","subtotal":180},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":1,"categoria":"Bebidas","subtotal":120}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2024', 2, 'Mesa 02', 'despachado', 1, 1182.37, '2026-11-12T13:20:00.000Z', '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":1,"categoria":"Carnes","subtotal":720},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":1,"categoria":"Guarniciones","subtotal":150},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":1,"categoria":"Bebidas","subtotal":220}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2025', 5, 'Mesa 05', 'despachado', 1, 2191.19, '2026-11-12T14:15:00.000Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":2,"categoria":"Guarniciones","subtotal":400},{"id":9,"nombre":"Majarete Tradicional con Canela","precio":160,"cantidad":2,"categoria":"Postres","subtotal":320}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2098', 2, 'Mesa 02', 'despachado', 1, 1735.59, '2026-11-16T13:21:58.160Z', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"subtotal":1300},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":2,"subtotal":300}]');
INSERT INTO pedidos (id, mesa_id, mesa_nombre, estatus, pagado, total, fecha, items_json) VALUES ('ORD-2099', 99, 'DELIVERY (Mesa 99)', 'despachado', 1, 920, '2026-11-16T13:21:58.160Z', '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":1,"subtotal":720},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":1,"subtotal":200}]');

-- ----------------------------------------------------------------------------
-- 7. Facturas Fiscales Electrónicas e-CF DGII (25 registros)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS facturas (
  id VARCHAR(40) PRIMARY KEY,
  ncf VARCHAR(30) NOT NULL,
  tipo_comprobante VARCHAR(10),
  fecha VARCHAR(40),
  mesa_id INT,
  rnc_cliente VARCHAR(30),
  razon_social VARCHAR(180),
  subtotal DECIMAL(12,2),
  itbis DECIMAL(12,2),
  propina DECIMAL(12,2),
  total DECIMAL(12,2),
  metodo_pago VARCHAR(50),
  estado_pago VARCHAR(30),
  anulada TINYINT(1) DEFAULT 0,
  ncf_nota_credito VARCHAR(30),
  items_json TEXT
);
DELETE FROM facturas;
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1001', 'E320000000001', 'E32', '2026-11-16T11:45:00.000Z', 1, NULL, NULL, 779.66, 140.34, 77.97, 997.97, 'Efectivo con el mesero', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":1,"categoria":"Guarniciones","subtotal":150},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":1,"categoria":"Bebidas","subtotal":120}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1002', 'E320000000002', 'E32', '2026-11-16T12:15:30.000Z', 2, NULL, NULL, 1152.54, 207.46, 115.25, 1475.25, 'Tarjeta de Crédito / Débito (POS)', 'PAGADA', 0, NULL, '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":1,"categoria":"Carnes","subtotal":720},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":1,"categoria":"Guarniciones","subtotal":200},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":2,"categoria":"Bebidas","subtotal":440}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1003', 'E310000000001', 'E31', '2026-11-16T12:40:10.000Z', 4, '130827372', 'ED & RAC PRODUCCIONES BANANERAS SRL', 1830.51, 329.49, 183.05, 2343.05, 'PayPal QR Checkout', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":2,"categoria":"Guarniciones","subtotal":300},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":2,"categoria":"Bebidas","subtotal":240},{"id":9,"nombre":"Majarete Tradicional con Canela","precio":160,"cantidad":2,"categoria":"Postres","subtotal":320}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1004', 'E320000000003', 'E32', '2026-11-16T13:10:00.000Z', 3, NULL, NULL, 766.95, 138.05, 76.7, 981.7, 'Efectivo con el mesero', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":4,"nombre":"Arroz Blanco y Habichuelas","precio":180,"cantidad":1,"categoria":"Guarniciones","subtotal":180},{"id":8,"nombre":"Refresco Embotellado","precio":75,"cantidad":1,"categoria":"Bebidas","subtotal":75}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1005', 'E320000000004', 'E32', '2026-11-16T13:35:45.000Z', 99, NULL, NULL, 1906.78, 343.22, 0, 2250, 'PayPal QR Checkout', 'PAGADA', 0, NULL, '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":2,"categoria":"Carnes","subtotal":1440},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":3,"categoria":"Guarniciones","subtotal":450},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":3,"categoria":"Bebidas","subtotal":360}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1006', 'E310000000002', 'E31', '2026-11-16T14:05:20.000Z', 5, '101001234', 'AGROPECUARIA DEL NORTE SRL', 2805.08, 504.92, 280.51, 3590.51, 'Tarjeta de Crédito / Débito (POS)', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":3,"categoria":"Carnes","subtotal":1950},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":2,"categoria":"Guarniciones","subtotal":400},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":3,"categoria":"Bebidas","subtotal":660},{"id":10,"nombre":"Dulce de Leche Cortada","precio":150,"cantidad":2,"categoria":"Postres","subtotal":300}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1007', 'E320000000005', 'E32', '2026-11-16T14:45:00.000Z', 6, NULL, NULL, 1067.8, 192.2, 106.78, 1366.78, 'Efectivo con el mesero', 'PAGADA', 0, NULL, '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":1,"categoria":"Carnes","subtotal":720},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":2,"categoria":"Guarniciones","subtotal":300},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":2,"categoria":"Bebidas","subtotal":240}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1008', 'E320000000006', 'E32', '2026-11-16T15:20:15.000Z', 1, NULL, NULL, 652.54, 117.46, 65.25, 835.25, 'Efectivo con el mesero', 'ANULADA', 1, 'E340000000001', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":1,"categoria":"Bebidas","subtotal":120}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1009', 'E320000000007', 'E32', '2026-11-16T18:30:00.000Z', 2, NULL, NULL, 1644.07, 295.93, 164.41, 2104.41, 'Tarjeta de Crédito / Débito (POS)', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":1,"categoria":"Guarniciones","subtotal":200},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":2,"categoria":"Bebidas","subtotal":440}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1010', 'E310000000003', 'E31', '2026-11-16T19:15:22.000Z', 4, '130987652', 'TRANSPORTES CIBAO EXPRESS SRL', 1601.69, 288.31, 160.17, 2050.17, 'PayPal QR Checkout', 'PAGADA', 0, NULL, '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":2,"categoria":"Carnes","subtotal":1440},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":2,"categoria":"Guarniciones","subtotal":300},{"id":8,"nombre":"Refresco Embotellado","precio":75,"cantidad":2,"categoria":"Bebidas","subtotal":150}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1011', 'E320000000008', 'E32', '2026-11-15T12:30:00.000Z', 5, NULL, NULL, 3491.53, 628.47, 349.15, 4469.15, 'Tarjeta de Crédito / Débito (POS)', 'PAGADA', 0, NULL, '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":3,"categoria":"Carnes","subtotal":2160},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":3,"categoria":"Guarniciones","subtotal":600},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":4,"categoria":"Bebidas","subtotal":880},{"id":9,"nombre":"Majarete Tradicional con Canela","precio":160,"cantidad":3,"categoria":"Postres","subtotal":480}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1012', 'E310000000004', 'E31', '2026-11-15T13:15:10.000Z', 4, '101554431', 'DISTRIBUIDORA MONTE CRISTI CXA', 1559.32, 280.68, 155.93, 1995.93, 'PayPal QR Checkout', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":2,"categoria":"Guarniciones","subtotal":300},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":2,"categoria":"Bebidas","subtotal":240}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1013', 'E320000000009', 'E32', '2026-11-15T14:00:00.000Z', 1, NULL, NULL, 741.53, 133.47, 74.15, 949.15, 'Efectivo con el mesero', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":1,"categoria":"Guarniciones","subtotal":150},{"id":8,"nombre":"Refresco Embotellado","precio":75,"cantidad":1,"categoria":"Bebidas","subtotal":75}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1014', 'E320000000010', 'E32', '2026-11-15T14:45:30.000Z', 99, NULL, NULL, 1610.17, 289.83, 0, 1900, 'Efectivo con el mesero', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":4,"nombre":"Arroz Blanco y Habichuelas","precio":180,"cantidad":2,"categoria":"Guarniciones","subtotal":360},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":2,"categoria":"Bebidas","subtotal":240}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1015', 'E320000000011', 'E32', '2026-11-15T19:40:00.000Z', 3, NULL, NULL, 1152.54, 207.46, 115.25, 1475.25, 'Tarjeta de Crédito / Débito (POS)', 'PAGADA', 0, NULL, '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":1,"categoria":"Carnes","subtotal":720},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":1,"categoria":"Guarniciones","subtotal":200},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":2,"categoria":"Bebidas","subtotal":440}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1016', 'E310000000005', 'E31', '2026-11-14T13:00:00.000Z', 6, '131778899', 'CONSTRUCTORA FRONTERIZA SRL', 3898.31, 701.69, 389.83, 4989.83, 'Tarjeta de Crédito / Débito (POS)', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":4,"categoria":"Carnes","subtotal":2600},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":3,"categoria":"Guarniciones","subtotal":450},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":5,"categoria":"Bebidas","subtotal":1100},{"id":10,"nombre":"Dulce de Leche Cortada","precio":150,"cantidad":3,"categoria":"Postres","subtotal":450}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1017', 'E320000000012', 'E32', '2026-11-14T13:50:20.000Z', 2, NULL, NULL, 805.08, 144.92, 80.51, 1030.51, 'Efectivo con el mesero', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":4,"nombre":"Arroz Blanco y Habichuelas","precio":180,"cantidad":1,"categoria":"Guarniciones","subtotal":180},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":1,"categoria":"Bebidas","subtotal":120}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1018', 'E320000000013', 'E32', '2026-11-14T14:30:00.000Z', 5, NULL, NULL, 1686.44, 303.56, 168.64, 2158.64, 'PayPal QR Checkout', 'PAGADA', 0, NULL, '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":2,"categoria":"Carnes","subtotal":1440},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":2,"categoria":"Guarniciones","subtotal":400},{"id":8,"nombre":"Refresco Embotellado","precio":75,"cantidad":2,"categoria":"Bebidas","subtotal":150}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1019', 'E320000000014', 'E32', '2026-11-14T20:10:00.000Z', 4, NULL, NULL, 1728.81, 311.19, 172.88, 2212.88, 'Efectivo con el mesero', 'ANULADA', 1, 'E340000000002', '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":2,"categoria":"Guarniciones","subtotal":300},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":2,"categoria":"Bebidas","subtotal":440}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1020', 'E310000000006', 'E31', '2026-11-13T12:45:00.000Z', 4, '131482931', 'GANADEROS LINIERO DEL YAQUE SRL', 2338.98, 421.02, 233.9, 2993.9, 'Tarjeta de Crédito / Débito (POS)', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":3,"categoria":"Carnes","subtotal":1950},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":3,"categoria":"Guarniciones","subtotal":450},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":3,"categoria":"Bebidas","subtotal":360}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1021', 'E320000000015', 'E32', '2026-11-13T13:40:15.000Z', 1, NULL, NULL, 843.22, 151.78, 84.32, 1079.32, 'Efectivo con el mesero', 'PAGADA', 0, NULL, '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":1,"categoria":"Carnes","subtotal":720},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":1,"categoria":"Guarniciones","subtotal":200},{"id":8,"nombre":"Refresco Embotellado","precio":75,"cantidad":1,"categoria":"Bebidas","subtotal":75}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1022', 'E320000000016', 'E32', '2026-11-13T19:30:00.000Z', 99, NULL, NULL, 779.66, 140.34, 0, 920, 'PayPal QR Checkout', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":1,"categoria":"Guarniciones","subtotal":150},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":1,"categoria":"Bebidas","subtotal":120}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1023', 'E320000000017', 'E32', '2026-11-12T12:30:00.000Z', 3, NULL, NULL, 805.08, 144.92, 80.51, 1030.51, 'Efectivo con el mesero', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":1,"categoria":"Carnes","subtotal":650},{"id":4,"nombre":"Arroz Blanco y Habichuelas","precio":180,"cantidad":1,"categoria":"Guarniciones","subtotal":180},{"id":6,"nombre":"Jugo Natural de Chinola","precio":120,"cantidad":1,"categoria":"Bebidas","subtotal":120}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1024', 'E320000000018', 'E32', '2026-11-12T13:20:00.000Z', 2, NULL, NULL, 923.73, 166.27, 92.37, 1182.37, 'Tarjeta de Crédito / Débito (POS)', 'PAGADA', 0, NULL, '[{"id":2,"nombre":"Chivo Asado Familiar","precio":720,"cantidad":1,"categoria":"Carnes","subtotal":720},{"id":3,"nombre":"Tostones Crujientes Criollos","precio":150,"cantidad":1,"categoria":"Guarniciones","subtotal":150},{"id":7,"nombre":"Cerveza Presidente Vestida de Novia","precio":220,"cantidad":1,"categoria":"Bebidas","subtotal":220}]');
INSERT INTO facturas (id, ncf, tipo_comprobante, fecha, mesa_id, rnc_cliente, razon_social, subtotal, itbis, propina, total, metodo_pago, estado_pago, anulada, ncf_nota_credito, items_json) VALUES ('FAC-1025', 'E320000000019', 'E32', '2026-11-12T14:15:00.000Z', 5, NULL, NULL, 1711.86, 308.14, 171.19, 2191.19, 'PayPal QR Checkout', 'PAGADA', 0, NULL, '[{"id":1,"nombre":"Servicio de Chivo Liniero","precio":650,"cantidad":2,"categoria":"Carnes","subtotal":1300},{"id":5,"nombre":"Moro de Guandules con Coco","precio":200,"cantidad":2,"categoria":"Guarniciones","subtotal":400},{"id":9,"nombre":"Majarete Tradicional con Canela","precio":160,"cantidad":2,"categoria":"Postres","subtotal":320}]');

-- ----------------------------------------------------------------------------
-- 8. Notas de Crédito Electrónicas E34 (2 registros)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS notas_credito (
  id VARCHAR(40) PRIMARY KEY,
  factura_id VARCHAR(40),
  ncf_modificado VARCHAR(30),
  encf VARCHAR(30),
  fecha VARCHAR(40),
  motivo VARCHAR(255),
  monto_total DECIMAL(12,2),
  rnc_cliente VARCHAR(30),
  razon_social VARCHAR(180)
);
DELETE FROM notas_credito;
INSERT INTO notas_credito (id, factura_id, ncf_modificado, encf, fecha, motivo, monto_total, rnc_cliente, razon_social) VALUES ('NC-1508', 'FAC-2214', 'E310000001368', 'E340000001145', '2026-10-20T21:46:51.508Z', '1 - Error en la orden o comanda del cliente', 705.09, '130827372', 'ED & RAC PRODUCCIONES BANANERAS SRL');
INSERT INTO notas_credito (id, factura_id, ncf_modificado, encf, fecha, motivo, monto_total, rnc_cliente, razon_social) VALUES ('NC-6813', 'FAC-1826', 'E310000001366', 'E340000001142', '2026-10-20T21:21:36.813Z', '1 - Error en la orden o comanda del cliente', 705.09, '130827372', 'ED & RAC PRODUCCIONES BANANERAS SRL');

-- ----------------------------------------------------------------------------
-- 9. Inventario de Insumos y Almacén (8 registros)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS inventario (
  id INT PRIMARY KEY,
  nombre VARCHAR(140) NOT NULL,
  categoria VARCHAR(60),
  cantidad DECIMAL(10,2) DEFAULT 0,
  unidad VARCHAR(30),
  stock_minimo DECIMAL(10,2) DEFAULT 0,
  costo_unitario DECIMAL(10,2) DEFAULT 0,
  proveedor VARCHAR(140)
);
DELETE FROM inventario;
INSERT INTO inventario (id, nombre, categoria, cantidad, unidad, stock_minimo, costo_unitario, proveedor) VALUES (1, 'Carne fresca de Chivo Liniero', 'Carnes', 52, 'Libras', 30, 280, 'Criadores de Monte Cristi');
INSERT INTO inventario (id, nombre, categoria, cantidad, unidad, stock_minimo, costo_unitario, proveedor) VALUES (2, 'Plátano verde para Tostones', 'Víveres', 200, 'Unidades', 80, 12, 'Productores de Villa Elisa');
INSERT INTO inventario (id, nombre, categoria, cantidad, unidad, stock_minimo, costo_unitario, proveedor) VALUES (3, 'Chinola fresca de campo', 'Frutas', 41, 'Libras', 20, 40, 'Frutas del Noroeste');
INSERT INTO inventario (id, nombre, categoria, cantidad, unidad, stock_minimo, costo_unitario, proveedor) VALUES (4, 'Arroz selecto grano largo', 'Granos', 148, 'Libras', 50, 38, 'Molinos del Yaque');
INSERT INTO inventario (id, nombre, categoria, cantidad, unidad, stock_minimo, costo_unitario, proveedor) VALUES (5, 'Habichuelas rojas', 'Granos', 78.75, 'Libras', 25, 75, 'Granos del Cibao');
INSERT INTO inventario (id, nombre, categoria, cantidad, unidad, stock_minimo, costo_unitario, proveedor) VALUES (6, 'Cerveza Presidente (650ml)', 'Bebidas', 69, 'Botellas', 24, 140, 'Cervecería Nacional');
INSERT INTO inventario (id, nombre, categoria, cantidad, unidad, stock_minimo, costo_unitario, proveedor) VALUES (7, 'Refrescos variados', 'Bebidas', 95, 'Botellas', 30, 45, 'Bebidas del Caribe');
INSERT INTO inventario (id, nombre, categoria, cantidad, unidad, stock_minimo, costo_unitario, proveedor) VALUES (8, 'Maíz tierno para Majarete', 'Granos', 25, 'Libras', 10, 50, 'Mercado Central');

-- ----------------------------------------------------------------------------
-- 10. Kardex de Movimientos de Inventario (92 registros)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS movimientos_inventario (
  id VARCHAR(50) PRIMARY KEY,
  insumo_id INT,
  insumo_nombre VARCHAR(140),
  tipo VARCHAR(30),
  cantidad DECIMAL(10,2),
  motivo VARCHAR(255),
  fecha VARCHAR(40)
);
DELETE FROM movimientos_inventario;
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792532811508-291', 2, 'Plátano verde para Tostones', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Servicio de Chivo Liniero)', '2026-10-20T21:46:51.508Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792532811508-440', 1, 'Carne fresca de Chivo Liniero', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Servicio de Chivo Liniero)', '2026-10-20T21:46:51.508Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792532755829-523', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura E310000001368 (1x Servicio de Chivo Liniero)', '2026-10-20T21:45:55.829Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792532755829-994', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura E310000001368 (1x Servicio de Chivo Liniero)', '2026-10-20T21:45:55.829Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792531296814-553', 2, 'Plátano verde para Tostones', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Servicio de Chivo Liniero)', '2026-10-20T21:21:36.814Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792531296814-1', 1, 'Carne fresca de Chivo Liniero', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Servicio de Chivo Liniero)', '2026-10-20T21:21:36.814Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792531225648-165', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura E310000001366 (1x Servicio de Chivo Liniero)', '2026-10-20T21:20:25.648Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792531225648-177', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura E310000001366 (1x Servicio de Chivo Liniero)', '2026-10-20T21:20:25.648Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792277894536-180', 7, 'Refrescos variados', 'SALIDA_VENTA', 1, 'Factura E310000001298 (1x Refresco Embotellado)', '2026-10-17T22:58:14.536Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792277894536-585', 6, 'Cerveza Presidente (650ml)', 'SALIDA_VENTA', 1, 'Factura E310000001298 (1x Cerveza Presidente Vestida de Novia)', '2026-10-17T22:58:14.536Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792277894536-648', 3, 'Chinola fresca de campo', 'SALIDA_VENTA', 0.5, 'Factura E310000001298 (1x Jugo Natural de Chinola)', '2026-10-17T22:58:14.536Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792277894536-671', 5, 'Habichuelas rojas', 'SALIDA_VENTA', 0.35, 'Factura E310000001298 (1x Arroz Blanco y Habichuelas)', '2026-10-17T22:58:14.536Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792277894536-655', 4, 'Arroz selecto grano largo', 'SALIDA_VENTA', 0.5, 'Factura E310000001298 (1x Arroz Blanco y Habichuelas)', '2026-10-17T22:58:14.536Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792277894536-901', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura E310000001298 (1x Servicio de Chivo Liniero)', '2026-10-17T22:58:14.536Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792277894536-232', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura E310000001298 (1x Servicio de Chivo Liniero)', '2026-10-17T22:58:14.536Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792269621215-815', 3, 'Chinola fresca de campo', 'ENTRADA', 0.5, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Jugo Natural de Chinola)', '2026-10-17T20:40:21.215Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792269569247-180', 3, 'Chinola fresca de campo', 'SALIDA_VENTA', 0.5, 'Factura E310000001296 (1x Jugo Natural de Chinola)', '2026-10-17T20:39:29.248Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792268637100-779', 3, 'Chinola fresca de campo', 'SALIDA_VENTA', 0.5, 'Factura E310000001295 (1x Jugo Natural de Chinola)', '2026-10-17T20:23:57.100Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792268232570-881', 5, 'Habichuelas rojas', 'ENTRADA', 0.3, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Moro de Guandules con Coco)', '2026-10-17T20:17:12.570Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792268232570-614', 4, 'Arroz selecto grano largo', 'ENTRADA', 0.5, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Moro de Guandules con Coco)', '2026-10-17T20:17:12.570Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792268232570-208', 2, 'Plátano verde para Tostones', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Servicio de Chivo Liniero)', '2026-10-17T20:17:12.570Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792268232570-484', 1, 'Carne fresca de Chivo Liniero', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Servicio de Chivo Liniero)', '2026-10-17T20:17:12.570Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792267669353-302', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 6, 'Factura E310000001294 (2x Tostones Crujientes Criollos)', '2026-10-17T20:07:49.353Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792267485816-922', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura E320000001334 (1x Servicio de Chivo Liniero)', '2026-10-17T20:04:45.816Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792267485816-200', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura E320000001334 (1x Servicio de Chivo Liniero)', '2026-10-17T20:04:45.816Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792267428718-640', 1, 'Carne fresca de Chivo Liniero', 'ENTRADA', 1.5, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Chivo Asado Familiar)', '2026-10-17T20:03:48.718Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792267072833-148', 2, 'Plátano verde para Tostones', 'ENTRADA', 3, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Tostones Crujientes Criollos)', '2026-10-17T19:57:52.833Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792267072833-363', 2, 'Plátano verde para Tostones', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Servicio de Chivo Liniero)', '2026-10-17T19:57:52.833Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792267072833-875', 1, 'Carne fresca de Chivo Liniero', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Servicio de Chivo Liniero)', '2026-10-17T19:57:52.833Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792266797520-183', 2, 'Plátano verde para Tostones', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Servicio de Chivo Liniero)', '2026-10-17T19:53:17.520Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792266797519-614', 1, 'Carne fresca de Chivo Liniero', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (1x Servicio de Chivo Liniero)', '2026-10-17T19:53:17.520Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792266176939-883', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura E310000001292 (1x Servicio de Chivo Liniero)', '2026-10-17T19:42:56.939Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792266176939-465', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura E310000001292 (1x Servicio de Chivo Liniero)', '2026-10-17T19:42:56.939Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265984364-46', 3, 'Chinola fresca de campo', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (2x Jugo Natural de Chinola)', '2026-10-17T19:39:44.364Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265984364-970', 2, 'Plátano verde para Tostones', 'ENTRADA', 6, 'Nota de Crédito E34 - Reintegro por Cancelación (2x Tostones Crujientes Criollos)', '2026-10-17T19:39:44.364Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265984364-263', 2, 'Plátano verde para Tostones', 'ENTRADA', 2, 'Nota de Crédito E34 - Reintegro por Cancelación (2x Servicio de Chivo Liniero)', '2026-10-17T19:39:44.364Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265984364-584', 1, 'Carne fresca de Chivo Liniero', 'ENTRADA', 2, 'Nota de Crédito E34 - Reintegro por Cancelación (2x Servicio de Chivo Liniero)', '2026-10-17T19:39:44.364Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265966942-564', 3, 'Chinola fresca de campo', 'SALIDA_VENTA', 1, 'Factura E320000001333 (2x Jugo Natural de Chinola)', '2026-10-17T19:39:26.942Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265966942-771', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 6, 'Factura E320000001333 (2x Tostones Crujientes Criollos)', '2026-10-17T19:39:26.942Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265966942-468', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 2, 'Factura E320000001333 (2x Servicio de Chivo Liniero)', '2026-10-17T19:39:26.942Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265966942-24', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 2, 'Factura E320000001333 (2x Servicio de Chivo Liniero)', '2026-10-17T19:39:26.942Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265807270-70', 3, 'Chinola fresca de campo', 'SALIDA_VENTA', 1, 'Factura E320000000001 (2x Jugo Natural de Chinola)', '2026-10-17T19:36:47.270Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265807270-823', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 6, 'Factura E320000000001 (2x Tostones Crujientes Criollos)', '2026-10-17T19:36:47.270Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265807270-205', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 2, 'Factura E320000000001 (2x Servicio de Chivo Liniero)', '2026-10-17T19:36:47.270Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265807270-370', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 2, 'Factura E320000000001 (2x Servicio de Chivo Liniero)', '2026-10-17T19:36:47.270Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265632997-785', 3, 'Chinola fresca de campo', 'ENTRADA', 1, 'Nota de Crédito E34 - Reintegro por Cancelación (2x Jugo Natural de Chinola)', '2026-10-17T19:33:52.997Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265632996-347', 2, 'Plátano verde para Tostones', 'ENTRADA', 6, 'Nota de Crédito E34 - Reintegro por Cancelación (2x Tostones Crujientes Criollos)', '2026-10-17T19:33:52.996Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265632996-718', 2, 'Plátano verde para Tostones', 'ENTRADA', 2, 'Nota de Crédito E34 - Reintegro por Cancelación (2x Servicio de Chivo Liniero)', '2026-10-17T19:33:52.996Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265632996-668', 1, 'Carne fresca de Chivo Liniero', 'ENTRADA', 2, 'Nota de Crédito E34 - Reintegro por Cancelación (2x Servicio de Chivo Liniero)', '2026-10-17T19:33:52.996Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265599699-652', 3, 'Chinola fresca de campo', 'SALIDA_VENTA', 1, 'Factura E310000001291 (2x Jugo Natural de Chinola)', '2026-10-17T19:33:19.699Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265599699-393', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 6, 'Factura E310000001291 (2x Tostones Crujientes Criollos)', '2026-10-17T19:33:19.699Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265599699-368', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 2, 'Factura E310000001291 (2x Servicio de Chivo Liniero)', '2026-10-17T19:33:19.699Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265599699-32', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 2, 'Factura E310000001291 (2x Servicio de Chivo Liniero)', '2026-10-17T19:33:19.699Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792265214289-72', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1.5, 'Factura E310000001289 (1x Chivo Asado Familiar)', '2026-10-17T19:26:54.289Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-734623-494', 3, '', 'ENTRADA', 1, '', '2026-10-17T19:18:54.623Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-734623-343', 2, '', 'ENTRADA', 6, '', '2026-10-17T19:18:54.623Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-734623-801', 2, '', 'ENTRADA', 2, '', '2026-10-17T19:18:54.623Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-734623-544', 1, '', 'ENTRADA', 2, '', '2026-10-17T19:18:54.623Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792264732248-898', 3, 'Chinola fresca de campo', 'SALIDA_VENTA', 1, 'Factura E310000001288 (2x Jugo Natural de Chinola)', '2026-10-17T19:18:52.249Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792264732248-625', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 6, 'Factura E310000001288 (2x Tostones Crujientes Criollos)', '2026-10-17T19:18:52.248Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792264732248-12', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 2, 'Factura E310000001288 (2x Servicio de Chivo Liniero)', '2026-10-17T19:18:52.248Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792264732248-899', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 2, 'Factura E310000001288 (2x Servicio de Chivo Liniero)', '2026-10-17T19:18:52.248Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792264729880-988', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 3, 'Factura E320000001328 (1x Tostones Crujientes Criollos)', '2026-10-17T19:18:49.880Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792264729880-6', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura E320000001328 (1x Servicio de Chivo Liniero)', '2026-10-17T19:18:49.880Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792264729880-462', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura E320000001328 (1x Servicio de Chivo Liniero)', '2026-10-17T19:18:49.880Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792254858636-155', 5, 'Habichuelas rojas', 'SALIDA_VENTA', 0.3, 'Factura B0100000001 (1x Moro de Guandules con Coco)', '2026-10-17T16:34:18.636Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792254858636-105', 4, 'Arroz selecto grano largo', 'SALIDA_VENTA', 0.5, 'Factura B0100000001 (1x Moro de Guandules con Coco)', '2026-10-17T16:34:18.636Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792254858636-959', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T16:34:18.636Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792254858636-421', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T16:34:18.636Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792253053051-857', 5, 'Habichuelas rojas', 'SALIDA_VENTA', 0.3, 'Factura B0100000001 (1x Moro de Guandules con Coco)', '2026-10-17T16:04:13.051Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792253053051-753', 4, 'Arroz selecto grano largo', 'SALIDA_VENTA', 0.5, 'Factura B0100000001 (1x Moro de Guandules con Coco)', '2026-10-17T16:04:13.051Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792253053051-514', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T16:04:13.051Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792253053050-659', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T16:04:13.051Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792252580856-697', 6, 'Cerveza Presidente (650ml)', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Cerveza Presidente Vestida de Novia)', '2026-10-17T15:56:20.856Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792252393902-920', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T15:53:13.902Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792252393902-166', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T15:53:13.902Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792252393901-874', 6, 'Cerveza Presidente (650ml)', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Cerveza Presidente Vestida de Novia)', '2026-10-17T15:53:13.902Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792251556604-463', 5, 'Habichuelas rojas', 'SALIDA_VENTA', 0.3, 'Factura B0100000001 (1x Moro de Guandules con Coco)', '2026-10-17T15:39:16.604Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792251556604-559', 4, 'Arroz selecto grano largo', 'SALIDA_VENTA', 0.5, 'Factura B0100000001 (1x Moro de Guandules con Coco)', '2026-10-17T15:39:16.604Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792251556604-837', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T15:39:16.604Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792251556604-741', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T15:39:16.604Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792251222523-151', 5, 'Habichuelas rojas', 'SALIDA_VENTA', 0.3, 'Factura B0100000001 (1x Moro de Guandules con Coco)', '2026-10-17T15:33:42.523Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792251222523-507', 4, 'Arroz selecto grano largo', 'SALIDA_VENTA', 0.5, 'Factura B0100000001 (1x Moro de Guandules con Coco)', '2026-10-17T15:33:42.523Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792251222523-650', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T15:33:42.523Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792251222523-901', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T15:33:42.523Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792250741470-755', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 3, 'Factura B0100000001 (1x Tostones Crujientes Criollos)', '2026-10-17T15:25:41.470Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792250741470-503', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T15:25:41.470Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792250741470-261', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 1, 'Factura B0100000001 (1x Servicio de Chivo Liniero)', '2026-10-17T15:25:41.470Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792158054639-395', 3, 'Chinola fresca de campo', 'SALIDA_VENTA', 1, 'Factura B0100000001 (2x Jugo Natural de Chinola)', '2026-10-16T13:40:54.639Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792158054639-508', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 6, 'Factura B0100000001 (2x Tostones Crujientes Criollos)', '2026-10-16T13:40:54.639Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792158054639-295', 2, 'Plátano verde para Tostones', 'SALIDA_VENTA', 2, 'Factura B0100000001 (2x Servicio de Chivo Liniero)', '2026-10-16T13:40:54.639Z');
INSERT INTO movimientos_inventario (id, insumo_id, insumo_nombre, tipo, cantidad, motivo, fecha) VALUES ('MOV-1792158054639-284', 1, 'Carne fresca de Chivo Liniero', 'SALIDA_VENTA', 2, 'Factura B0100000001 (2x Servicio de Chivo Liniero)', '2026-10-16T13:40:54.639Z');

-- ----------------------------------------------------------------------------
-- 11. Personal y Nómina de Empleados (4 registros)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS empleados (
  id INT PRIMARY KEY,
  nombre VARCHAR(140) NOT NULL,
  cedula VARCHAR(30),
  cargo VARCHAR(80),
  turno VARCHAR(60),
  telefono VARCHAR(40),
  estado VARCHAR(30)
);
DELETE FROM empleados;
INSERT INTO empleados (id, nombre, cedula, cargo, turno, telefono, estado) VALUES (1, 'Carlos Manuel Peña', '047-0012485-3', 'Chef Ejecutivo / Jefe de Cocina', 'Completo', '(809) 555-0112', 'Activo');
INSERT INTO empleados (id, nombre, cedula, cargo, turno, telefono, estado) VALUES (2, 'Yomaira Altagracia Cruz', '047-0098741-2', 'Cajera & Atención Delivery', 'Matutino', '(809) 555-0134', 'Activo');
INSERT INTO empleados (id, nombre, cedula, cargo, turno, telefono, estado) VALUES (3, 'José Antonio Morales', '047-0145236-8', 'Mesero de Salón Principal', 'Vespertino', '(809) 555-0155', 'Activo');
INSERT INTO empleados (id, nombre, cedula, cargo, turno, telefono, estado) VALUES (4, 'Ramón Emilio Guzmán', '047-0085214-9', 'Motorista Repartidor Delivery', 'Vespertino', '(809) 555-0178', 'Activo');

-- ----------------------------------------------------------------------------
-- 12. Directorio de Suplidores Locales (4 registros)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS proveedores (
  id INT PRIMARY KEY,
  nombre VARCHAR(160) NOT NULL,
  rnc VARCHAR(30),
  categoria VARCHAR(80),
  contacto VARCHAR(120),
  telefono VARCHAR(40),
  direccion VARCHAR(200),
  dias_entrega VARCHAR(80)
);
DELETE FROM proveedores;
INSERT INTO proveedores (id, nombre, rnc, categoria, contacto, telefono, direccion, dias_entrega) VALUES (1, 'Asociación de Criadores Caprinos de Villa Elisa', '430-01982-1', 'Carne fresca de Chivo', 'Don Ramón Tavárez', '(809) 555-0321', 'Km 4 Carretera Duarte, Villa Elisa, Monte Cristi', 'Lunes, Jueves y Sábados');
INSERT INTO proveedores (id, nombre, rnc, categoria, contacto, telefono, direccion, dias_entrega) VALUES (2, 'Productores Agrícolas de Villa Elisa', '430-02541-3', 'Plátanos verdes, Yuca y Víveres', 'Julio César Fernández', '(809) 555-0455', 'Sección El Rincón, Villa Elisa', 'Martes y Viernes');
INSERT INTO proveedores (id, nombre, rnc, categoria, contacto, telefono, direccion, dias_entrega) VALUES (3, 'Frutas del Noroeste SRL', '130-98741-2', 'Chinola campesina y Cítricos', 'Altagracia Minaya', '(809) 555-0678', 'Avenida Manzanillo Km 1, Monte Cristi', 'Miércoles y Sábados');
INSERT INTO proveedores (id, nombre, rnc, categoria, contacto, telefono, direccion, dias_entrega) VALUES (4, 'Cervecería Nacional Dominicana (Distribuidora Cibao)', '101-00054-1', 'Cerveza Presidente y Refrescos', 'Oficina Central Noroeste', '(809) 555-0800', 'Autopista Duarte Km 9, Santiago / Línea Noroeste', 'Lunes y Jueves');

-- ----------------------------------------------------------------------------
-- 13. Bitácora de Trazabilidad y Auditoría (9 registros)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bitacora_auditoria (
  id VARCHAR(30) PRIMARY KEY,
  secuencia INT,
  fecha VARCHAR(40),
  usuario VARCHAR(100),
  rol VARCHAR(60),
  ip VARCHAR(60),
  modulo VARCHAR(50),
  accion VARCHAR(80),
  severidad VARCHAR(20),
  detalle TEXT,
  hash_integridad VARCHAR(32)
);
DELETE FROM bitacora_auditoria;
INSERT INTO bitacora_auditoria (id, secuencia, fecha, usuario, rol, ip, modulo, accion, severidad, detalle, hash_integridad) VALUES ('LOG-000009', 9, '2026-12-03T19:50:24.000Z', 'Jeremi Santos', 'Gerente General', '127.0.0.1', 'SEGURIDAD_2FA', '2FA_DESACTIVADO', 'ADVERTENCIA', 'La Verificación en Dos Pasos (Google Authenticator) fue DESACTIVADA para la cuenta admin.', '6CDAC8E59AAD5A0D');
INSERT INTO bitacora_auditoria (id, secuencia, fecha, usuario, rol, ip, modulo, accion, severidad, detalle, hash_integridad) VALUES ('LOG-000008', 8, '2026-12-03T19:50:23.991Z', 'Jeremi Santos', 'Gerente General', '127.0.0.1', 'SEGURIDAD_2FA', 'LOGIN_2FA_EXITOSO', 'EXITO', 'Acceso verificado en dos pasos (Google Authenticator TOTP) para Jeremi Santos (Gerente General).', 'B508A5716178AFFC');
INSERT INTO bitacora_auditoria (id, secuencia, fecha, usuario, rol, ip, modulo, accion, severidad, detalle, hash_integridad) VALUES ('LOG-000007', 7, '2026-12-03T19:50:23.980Z', 'Jeremi Santos', 'Gerente General', '127.0.0.1', 'SEGURIDAD_2FA', '2FA_VERIFICACION_FALLIDA', 'CRITICO', 'Código 2FA inválido ingresado para el usuario admin. Acceso bloqueado.', '4D57C704C93211AE');
INSERT INTO bitacora_auditoria (id, secuencia, fecha, usuario, rol, ip, modulo, accion, severidad, detalle, hash_integridad) VALUES ('LOG-000006', 6, '2026-12-03T19:50:23.971Z', 'Jeremi Santos', 'Gerente General', '127.0.0.1', 'SEGURIDAD_2FA', 'LOGIN_2FA_REQUERIDO', 'INFO', 'Contraseña verificada para admin. Esperando código de 6 dígitos de Google Authenticator.', '0C506847C8B17C1A');
INSERT INTO bitacora_auditoria (id, secuencia, fecha, usuario, rol, ip, modulo, accion, severidad, detalle, hash_integridad) VALUES ('LOG-000005', 5, '2026-12-03T19:50:23.957Z', 'Jeremi Santos', 'Gerente General', '127.0.0.1', 'SEGURIDAD_2FA', '2FA_ACTIVADO', 'EXITO', 'Verificación en Dos Pasos (Google Authenticator) ACTIVADA oficialmente para Jeremi Santos (admin). Se emitieron 6 códigos de recuperación.', '284DE9E660892839');
INSERT INTO bitacora_auditoria (id, secuencia, fecha, usuario, rol, ip, modulo, accion, severidad, detalle, hash_integridad) VALUES ('LOG-000004', 4, '2026-12-03T19:50:23.936Z', 'Jeremi Santos', 'Gerente General', '127.0.0.1', 'SEGURIDAD_2FA', '2FA_SETUP_INICIADO', 'INFO', 'Se generó clave secreta TOTP y código QR para enlazar Google Authenticator en la cuenta admin.', 'D4F6637E10B5C83C');
INSERT INTO bitacora_auditoria (id, secuencia, fecha, usuario, rol, ip, modulo, accion, severidad, detalle, hash_integridad) VALUES ('LOG-000003', 3, '2026-12-03T19:50:23.875Z', 'Jeremi Santos', 'Gerente General', '127.0.0.1', 'AUTENTICACION', 'LOGIN_EXITOSO', 'EXITO', 'Inicio de sesión exitoso (Usuario y contraseña) para Jeremi Santos (Gerente General).', 'F1A8E76BF76F8DB2');
INSERT INTO bitacora_auditoria (id, secuencia, fecha, usuario, rol, ip, modulo, accion, severidad, detalle, hash_integridad) VALUES ('LOG-000002', 2, '2026-12-03T19:50:23.789Z', 'Arranque Inicial del Servidor', 'Sistema Automático', '127.0.0.1', 'BACKUP_SQL', 'BACKUP_SQL_AUTO', 'EXITO', 'Respaldo SQL generado: chivo_al_campo_auto_2026-12-03_15-50-23.sql (72.14 KB, 13 tablas, 187 registros).', 'D36D9B6D71B3FF44');
INSERT INTO bitacora_auditoria (id, secuencia, fecha, usuario, rol, ip, modulo, accion, severidad, detalle, hash_integridad) VALUES ('LOG-000001', 1, '2026-12-03T19:50:23.779Z', 'Sistema', 'Servidor Node.js', '127.0.0.1', 'SISTEMA', 'SERVIDOR_INICIADO', 'INFO', 'Servidor Chivo al Campo iniciado en puerto 3456 (Seguridad 2FA Google Authenticator, Bitácora Forense y Auto-Backup .SQL activos).', '0BA16ACEE1317F93');

COMMIT;
SET FOREIGN_KEY_CHECKS = 1;
-- SHA-256 INTEGRIDAD DEL ARCHIVO: 00FAA91148B139FB52648B8A7C0C8F78ADF21C048EA1AE8E81DAA9FD1B8EF028
-- FIN DEL RESPALDO SQL
