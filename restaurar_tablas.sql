-- ── LIMPIEZA (Opcional, descomentar si se quiere resetear todo) ──
-- DROP TABLE IF EXISTS seguimiento CASCADE;
-- DROP TABLE IF EXISTS pedido_items CASCADE;
-- DROP TABLE IF EXISTS pedidos CASCADE;
-- DROP TABLE IF EXISTS direcciones CASCADE;
-- DROP TABLE IF EXISTS productos CASCADE;
-- DROP TABLE IF EXISTS restaurantes CASCADE;

-- ── ESTRUCTURA DE TABLAS ────────────────────────────────────────────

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
  owner_id uuid REFERENCES auth.users,
  created_at timestamp with time zone DEFAULT now()
);

-- Nueva tabla para administradores de restaurantes
CREATE TABLE IF NOT EXISTS restaurante_admins (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id uuid REFERENCES auth.users ON DELETE CASCADE,
  restaurante_id uuid REFERENCES restaurantes ON DELETE CASCADE,
  created_at    timestamp with time zone DEFAULT now(),
  UNIQUE(user_id, restaurante_id)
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

-- ── CONFIGURACIÓN REALTIME ───────────────────────────────
-- Esto permite que la app reciba cambios en vivo sin refrescar
DO $$ 
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    CREATE PUBLICATION supabase_realtime;
  END IF;
END $$;

ALTER PUBLICATION supabase_realtime ADD TABLE pedidos;
ALTER PUBLICATION supabase_realtime ADD TABLE seguimiento;

-- ── STORAGE POLICIES ────────────────────────────────────────────
-- Permite que cualquiera suba/vea fotos en el bucket 'imagenes' (Solo para desarrollo local)
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies 
        WHERE tablename = 'objects' 
        AND schemaname = 'storage' 
        AND policyname = 'Acceso total storage desarrollo'
    ) THEN
        CREATE POLICY "Acceso total storage desarrollo"
        ON storage.objects
        FOR ALL
        USING ( bucket_id = 'imagenes' )
        WITH CHECK ( bucket_id = 'imagenes' );
    END IF;
END $$;

-- ── DATOS DE PRUEBA (SEED DATA) ────────────────────────────────────

-- Insertar Restaurantes
INSERT INTO restaurantes (nombre, descripcion, categoria, tiempo_entrega, costo_envio, rating, imagen_url) 
SELECT 'Pizza Masterclass', 'La mejor pizza artesanal de la ciudad', 'Pizzas', '15-25 min', 250, 4.8, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400'
WHERE NOT EXISTS (SELECT 1 FROM restaurantes WHERE nombre = 'Pizza Masterclass');

INSERT INTO restaurantes (nombre, descripcion, categoria, tiempo_entrega, costo_envio, rating, imagen_url) 
SELECT 'The Burger Joint', 'Hamburguesas gourmet con ingredientes premium', 'Burgers', '20-35 min', 199, 4.5, 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400'
WHERE NOT EXISTS (SELECT 1 FROM restaurantes WHERE nombre = 'The Burger Joint');

INSERT INTO restaurantes (nombre, descripcion, categoria, tiempo_entrega, costo_envio, rating, imagen_url) 
SELECT 'Sushi Zen Garden', 'Sushi fresco preparado al momento', 'Sushi', '25-40 min', 300, 4.9, 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=400'
WHERE NOT EXISTS (SELECT 1 FROM restaurantes WHERE nombre = 'Sushi Zen Garden');

INSERT INTO restaurantes (nombre, descripcion, categoria, tiempo_entrega, costo_envio, rating, imagen_url) 
SELECT 'Empanadas del Norte', 'Empanadas salteñas auténticas', 'Empanadas', '10-20 min', 0, 4.7, 'https://images.unsplash.com/photo-1604467715878-83e57e8bc129?w=400'
WHERE NOT EXISTS (SELECT 1 FROM restaurantes WHERE nombre = 'Empanadas del Norte');

-- Insertar Productos (Margherita)
INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id, 'Margherita', 'Tomate, mozzarella y albahaca fresca', 850, 'Pizzas', 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=400'
FROM restaurantes WHERE nombre = 'Pizza Masterclass'
AND NOT EXISTS (SELECT 1 FROM productos WHERE nombre = 'Margherita' AND restaurante_id = restaurantes.id);

-- Insertar Productos (Pepperoni)
INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id, 'Pepperoni', 'Salsa de tomate, mozzarella y pepperoni', 1100, 'Pizzas', 'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=400'
FROM restaurantes WHERE nombre = 'Pizza Masterclass'
AND NOT EXISTS (SELECT 1 FROM productos WHERE nombre = 'Pepperoni' AND restaurante_id = restaurantes.id);

-- Insertar Productos (Classic Cheeseburger)
INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id, 'Classic Cheeseburger', 'Carne de res, queso cheddar, lechuga y tomate', 1200, 'Burgers', 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400'
FROM restaurantes WHERE nombre = 'The Burger Joint'
AND NOT EXISTS (SELECT 1 FROM productos WHERE nombre = 'Classic Cheeseburger' AND restaurante_id = restaurantes.id);

-- Insertar Productos (Salmon Roll x8)
INSERT INTO productos (restaurante_id, nombre, descripcion, precio, categoria, imagen_url)
SELECT id, 'Salmon Roll x8', 'Roll de salmón fresco con palta y pepino', 1350, 'Rolls', 'https://images.unsplash.com/photo-1617196034183-421b4040ed20?w=400'
FROM restaurantes WHERE nombre = 'Sushi Zen Garden'
AND NOT EXISTS (SELECT 1 FROM productos WHERE nombre = 'Salmon Roll x8' AND restaurante_id = restaurantes.id);
