CREATE OR REPLACE FUNCTION crear_pedido(
  p_user_id UUID,
  p_restaurante_id UUID,
  p_direccion_id UUID,
  p_total NUMERIC,
  p_metodo_pago TEXT,
  p_items JSONB
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_pedido_id UUID;
  v_estado TEXT;
  v_item JSONB;
  v_rol TEXT;
BEGIN
  -- SEGURIDAD: Verificar identidad
  IF auth.uid() IS NULL OR auth.uid() != p_user_id THEN
    RAISE EXCEPTION 'No autorizado. Solo cuentas validadas pueden realizar pedidos.';
  END IF;

  -- SEGURIDAD 2: Verificar que su rol sea estrictamente 'cliente'
  SELECT rol INTO v_rol FROM profiles WHERE id = auth.uid();
  IF v_rol != 'cliente' THEN
    RAISE EXCEPTION 'Acción rechazada. Solo los usuarios con rol de cliente pueden hacer pedidos.';
  END IF;

  -- 1. Definir el estado inicial basado en el método de pago
  IF p_metodo_pago = 'efectivo' THEN
    v_estado := 'pendiente';
  ELSE
    v_estado := 'pendiente_pago';
  END IF;

  -- 2. Insertar el pedido y obtener el ID
  INSERT INTO pedidos (
    user_id, 
    restaurante_id, 
    direccion_id, 
    estado, 
    total, 
    metodo_pago
  )
  VALUES (
    p_user_id,
    p_restaurante_id,
    p_direccion_id,
    v_estado,
    p_total,
    p_metodo_pago
  )
  RETURNING id INTO v_pedido_id;

  -- 3. Iterar sobre el JSONB e insertar los items
  FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
  LOOP
    INSERT INTO pedido_items (
      pedido_id, 
      producto_id, 
      cantidad, 
      precio_unitario
    )
    VALUES (
      v_pedido_id,
      (v_item->>'producto_id')::UUID,
      (v_item->>'cantidad')::INTEGER,
      (v_item->>'precio_unitario')::NUMERIC
    );
  END LOOP;

  -- 4. Insertar la traza (seguimiento) inicial
  INSERT INTO seguimiento (
    pedido_id, 
    estado, 
    descripcion
  )
  VALUES (
    v_pedido_id,
    v_estado,
    'Pedido recibido'
  );

  RETURN v_pedido_id;
END;
$$;
