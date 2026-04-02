-- ── Tablas ────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS restaurantes (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  nombre text NOT NULL,
  descripcion text,
  imagen_url text,
  categoria text,
  tiempo_entrega text,
  costo_envio decimal(10,2) DEFAULT 0,
  rating decimal(3,2) DEFAULT 0,
  activo boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS productos (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  restaurante_id uuid REFERENCES restaurantes ON DELETE CASCADE,
  nombre text NOT NULL,
  descripcion text,
  precio decimal(10,2) NOT NULL,
  imagen_url text,
  categoria text,
  disponible boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS direcciones (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id uuid,
  calle text NOT NULL,
  numero text,
  ciudad text NOT NULL,
  provincia text,
  es_principal boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS pedidos (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id uuid,
  restaurante_id uuid REFERENCES restaurantes,
  direccion_id uuid REFERENCES direcciones,
  estado text DEFAULT 'pendiente_pago',
  total decimal(10,2) NOT NULL,
  metodo_pago text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS pedido_items (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  pedido_id uuid REFERENCES pedidos ON DELETE CASCADE,
  producto_id uuid REFERENCES productos,
  cantidad int NOT NULL,
  precio_unitario decimal(10,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS seguimiento (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  pedido_id uuid REFERENCES pedidos ON DELETE CASCADE,
  estado text NOT NULL,
  descripcion text,
  created_at timestamp with time zone DEFAULT now()
);

-- ── Replicación Realtime ───────────────────────────────

ALTER PUBLICATION supabase_realtime ADD TABLE pedidos;
ALTER PUBLICATION supabase_realtime ADD TABLE seguimiento;

-- ── Storage ────────────────────────────────────────────

-- Política permisiva para desarrollo
DO $$ BEGIN
  CREATE POLICY "Acceso total storage desarrollo"
  ON storage.objects
  FOR ALL
  USING ( bucket_id = 'imagenes' )
  WITH CHECK ( bucket_id = 'imagenes' );
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

-- ── Datos de prueba ────────────────────────────────────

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
SELECT id,
  'Margherita',
  'Tomate, mozzarella y albahaca fresca',
  850,
  'Pizzas',
  'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=400'
FROM restaurantes WHERE nombre = 'Pizza Masterclass';

INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id,
  'Pepperoni',
  'Salsa de tomate, mozzarella y pepperoni',
  1100,
  'Pizzas',
  'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=400'
FROM restaurantes WHERE nombre = 'Pizza Masterclass';

INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id,
  'Cuatro Quesos',
  'Mozzarella, gorgonzola, parmesano y brie',
  1250,
  'Pizzas',
  'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=400'
FROM restaurantes WHERE nombre = 'Pizza Masterclass';

-- Productos de The Burger Joint
INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id,
  'Classic Cheeseburger',
  'Carne de res, queso cheddar, lechuga y tomate',
  1200,
  'Burgers',
  'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400'
FROM restaurantes WHERE nombre = 'The Burger Joint';

INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id,
  'Bacon Burger',
  'Carne de res, bacon crocante y salsa especial',
  1450,
  'Burgers',
  'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=400'
FROM restaurantes WHERE nombre = 'The Burger Joint';

INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id,
  'Papas fritas',
  'Papas crocantes con sal y especias',
  450,
  'Acompañamientos',
  'https://images.unsplash.com/photo-1576107232684-1279f390859f?w=400'
FROM restaurantes WHERE nombre = 'The Burger Joint';

-- Productos de Sushi Zen Garden
INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id,
  'Salmon Roll x8',
  'Roll de salmón fresco con palta y pepino',
  1350,
  'Rolls',
  'https://images.unsplash.com/photo-1617196034183-421b4040ed20?w=400'
FROM restaurantes WHERE nombre = 'Sushi Zen Garden';

INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id,
  'Tuna Nigiri x4',
  'Atún fresco sobre arroz de sushi',
  1100,
  'Nigiri',
  'https://images.unsplash.com/photo-1534482421-64566f976cfa?w=400'
FROM restaurantes WHERE nombre = 'Sushi Zen Garden';

-- Productos de Empanadas del Norte
INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id,
  'Empanada de carne x4',
  'Carne cortada a cuchillo con huevo y aceitunas',
  800,
  'Empanadas',
  'https://images.unsplash.com/photo-1604467715878-83e57e8bc129?w=400'
FROM restaurantes WHERE nombre = 'Empanadas del Norte';

INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id,
  'Empanada de pollo x4',
  'Pollo jugoso con especias y verduras',
  750,
  'Empanadas',
  'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=400'
FROM restaurantes WHERE nombre = 'Empanadas del Norte';

INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id,
  'Empanada de humita x4',
  'Choclo cremoso con especias típicas del norte',
  700,
  'Empanadas',
  'https://images.unsplash.com/photo-1604467715878-83e57e8bc129?w=400'
FROM restaurantes WHERE nombre = 'Empanadas del Norte';
