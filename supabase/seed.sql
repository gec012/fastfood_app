-- ── Datos de prueba (Seed) ────────────────────────────────────

-- Restaurantes
INSERT INTO restaurantes (nombre, descripcion, categoria, tiempo_entrega, costo_envio, rating, imagen_url) VALUES
(
  'Pizza Masterclass',
  'La mejor pizza artesanal de la ciudad',
  'Pizzas',
  '15-25 min',
  250,
  4.8,
  'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400'
),
(
  'The Burger Joint',
  'Hamburguesas gourmet con ingredientes premium',
  'Burgers',
  '20-35 min',
  199,
  4.5,
  'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400'
),
(
  'Sushi Zen Garden',
  'Sushi fresco preparado al momento',
  'Sushi',
  '25-40 min',
  300,
  4.9,
  'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=400'
),
(
  'Empanadas del Norte',
  'Empanadas salteñas auténticas',
  'Empanadas',
  '10-20 min',
  0,
  4.7,
  'https://images.unsplash.com/photo-1604467715878-83e57e8bc129?w=400'
);

-- Productos de Pizza Masterclass
INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id, 'Margherita', 'Tomate, mozzarella y albahaca fresca', 850, 'Pizzas', 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=400'
FROM restaurantes WHERE nombre = 'Pizza Masterclass';

INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id, 'Pepperoni', 'Salsa de tomate, mozzarella y pepperoni', 1100, 'Pizzas', 'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=400'
FROM restaurantes WHERE nombre = 'Pizza Masterclass';

-- Productos de The Burger Joint
INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id, 'Classic Cheeseburger', 'Carne de res, queso cheddar, lechuga y tomate', 1200, 'Burgers', 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400'
FROM restaurantes WHERE nombre = 'The Burger Joint';

INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id, 'Papas fritas', 'Papas crocantes con sal y especias', 450, 'Acompañamientos', 'https://images.unsplash.com/photo-1576107232684-1279f390859f?w=400'
FROM restaurantes WHERE nombre = 'The Burger Joint';

-- Productos de Sushi Zen Garden
INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id, 'Salmon Roll x8', 'Roll de salmón fresco con palta y pepino', 1350, 'Rolls', 'https://images.unsplash.com/photo-1617196034183-421b4040ed20?w=400'
FROM restaurantes WHERE nombre = 'Sushi Zen Garden';

-- Productos de Empanadas del Norte
INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id, 'Empanada de carne x4', 'Carne cortada a cuchillo con huevo y aceitunas', 800, 'Empanadas', 'https://images.unsplash.com/photo-1604467715878-83e57e8bc129?w=400'
FROM restaurantes WHERE nombre = 'Empanadas del Norte';
