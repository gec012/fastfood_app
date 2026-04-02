-- 1. Tabla de notificaciones
CREATE TABLE IF NOT EXISTS notificaciones (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id uuid, -- Referencia a auth.users, pero dejamos flexible para dev
  titulo text NOT NULL,
  mensaje text NOT NULL,
  leida boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

-- 2. Habilitar Realtime para notificaciones
DO $$ 
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    CREATE PUBLICATION supabase_realtime;
  END IF;
  
  -- Intentamos agregar la tabla a la publicación
  BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE notificaciones;
  EXCEPTION
    WHEN duplicate_object THEN NULL; -- Ya está agregada
  END;
END $$;

-- 3. Función para generar notificaciones automáticamente
CREATE OR REPLACE FUNCTION notify_pedido_change()
RETURNS TRIGGER AS $$
DECLARE
  admin_id uuid;
BEGIN
  -- CASO 1: Nuevo pedido (Notificar a los Admins del restaurante)
  IF (TG_OP = 'INSERT') THEN
    -- Buscamos todos los admins de este restaurante
    FOR admin_id IN (SELECT user_id FROM restaurante_admins WHERE restaurante_id = NEW.restaurante_id) LOOP
      INSERT INTO notificaciones (user_id, titulo, mensaje)
      VALUES (admin_id, 'Nuevo pedido', 'Pedido #' || upper(substring(NEW.id::text, 1, 8)) || ' recibido');
    END LOOP;
  END IF;

  -- CASO 2: Cambio de estado (Notificar al Cliente)
  IF (TG_OP = 'UPDATE' AND OLD.estado <> NEW.estado) THEN
    -- Solo notificamos estados relevantes para el cliente
    IF NEW.estado IN ('preparando', 'enviado', 'entregado', 'cancelado') THEN
      INSERT INTO notificaciones (user_id, titulo, mensaje)
      VALUES (
        NEW.user_id, 
        CASE 
          WHEN NEW.estado = 'preparando' THEN 'Cocinando...'
          WHEN NEW.estado = 'enviado'    THEN '¡En camino!'
          WHEN NEW.estado = 'entregado'  THEN 'Pedido entregado'
          WHEN NEW.estado = 'cancelado'  THEN 'Pedido cancelado'
          ELSE 'Actualización'
        END,
        CASE 
          WHEN NEW.estado = 'preparando' THEN 'Tu pedido está siendo preparado'
          WHEN NEW.estado = 'enviado'    THEN 'Tu pedido está en camino 🛵'
          WHEN NEW.estado = 'entregado'  THEN '¡Tu pedido llegó! Buen provecho 🎉'
          WHEN NEW.estado = 'cancelado'  THEN 'Lo sentimos, tu pedido fue cancelado'
          ELSE 'El estado de tu pedido ha cambiado a ' || NEW.estado
        END
      );
    END IF;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 4. Trigger
DROP TRIGGER IF EXISTS tr_pedido_notificacion ON pedidos;
CREATE TRIGGER tr_pedido_notificacion
AFTER INSERT OR UPDATE ON pedidos
FOR EACH ROW EXECUTE FUNCTION notify_pedido_change();
