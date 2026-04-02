-- 1. Asegurar Múltiples Tablas y Habilitar RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE direcciones ENABLE ROW LEVEL SECURITY;
ALTER TABLE restaurantes ENABLE ROW LEVEL SECURITY;
ALTER TABLE productos ENABLE ROW LEVEL SECURITY;
ALTER TABLE pedidos ENABLE ROW LEVEL SECURITY;
ALTER TABLE pedido_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE seguimiento ENABLE ROW LEVEL SECURITY;

-- 2. Políticas para PERFILES
-- Cualquiera puede ver su propio perfil
CREATE POLICY "Un usuario puede ver su propio perfil" ON profiles
  FOR SELECT USING (auth.uid() = id);

-- Un usuario puede actualizar su propio perfil
CREATE POLICY "Un usuario puede actualizar su propio perfil" ON profiles
  FOR UPDATE USING (auth.uid() = id);

-- 3. Políticas para DIRECCIONES
CREATE POLICY "Dueño puede ver direcciones" ON direcciones
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Dueño puede insertar direcciones" ON direcciones
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Dueño puede actualizar direcciones" ON direcciones
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Dueño puede eliminar direcciones" ON direcciones
  FOR DELETE USING (auth.uid() = user_id);

-- 4. Políticas para RESTAURANTES Y PRODUCTOS
-- (Cualquiera los puede leer para mostrar en la app principal)
CREATE POLICY "Ver Restaurantes Publicamente" ON restaurantes
  FOR SELECT USING (true);

CREATE POLICY "Ver Productos Publicamente" ON productos
  FOR SELECT USING (true);

-- 5. Políticas para PEDIDOS, ITEMS Y SEGUIMIENTOS
-- Un cliente solo puede ver sus pedidos. (Asumimos que el restaurante lo maneja otra política o es para una v2)
CREATE POLICY "Dueños pueden ver pedidos" ON pedidos
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Dueño puede ver items pedido" ON pedido_items
  FOR SELECT USING (
    pedido_id IN (SELECT id FROM pedidos WHERE user_id = auth.uid())
  );

CREATE POLICY "Dueño puede ver seguimiento" ON seguimiento
  FOR SELECT USING (
    pedido_id IN (SELECT id FROM pedidos WHERE user_id = auth.uid())
  );

-- NOTA IMPORTANTE: No damos permiso INSERT explícito en pedidos 
-- porque utilizamos la función RPC (crear_pedido) con "SECURITY DEFINER", 
-- esto permite crear el pedido internamente saltando la validación RLS externa.
