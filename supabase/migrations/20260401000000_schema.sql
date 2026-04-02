-- ── Tablas Principales ──────────────────────────────────

CREATE TABLE IF NOT EXISTS profiles (
  id uuid REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  nombre text,
  email text,
  rol text DEFAULT 'cliente', -- cliente | restaurante | admin
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS restaurantes (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  nombre text NOT NULL,
  descripcion text,
  imagen_url text,
  categoria text,
  tiempo_entrega text,
  costo_envio decimal(10,2) DEFAULT 0,
  rating decimal(3,2) DEFAULT 0,
  cantidad_calificaciones int DEFAULT 0,
  activo boolean DEFAULT true,
  estado text DEFAULT 'aprobado',
  motivo_rechazo text,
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
  user_id uuid REFERENCES auth.users ON DELETE CASCADE,
  calle text NOT NULL,
  numero text,
  ciudad text NOT NULL,
  provincia text,
  es_principal boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS pedidos (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id uuid REFERENCES auth.users ON DELETE CASCADE,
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

-- ── Realtime Enable ──────────────────────────────────
ALTER PUBLICATION supabase_realtime ADD TABLE pedidos;
ALTER PUBLICATION supabase_realtime ADD TABLE seguimiento;
