-- Phase 1: Database Migration for Trials and Product Discounts

-- 1. Updates for restaurants (Trials / Initial Promotion)
ALTER TABLE IF EXISTS public.restaurantes 
ADD COLUMN IF NOT EXISTS es_promocion BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS promocion_vence_at TIMESTAMPTZ;

COMMENT ON COLUMN public.restaurantes.es_promocion IS 'Indica si el restaurante está en periodo de prueba/promoción inicial.';
COMMENT ON COLUMN public.restaurantes.promocion_vence_at IS 'Fecha en la que expira la promoción inicial.';

-- 2. Updates for products (Promotions / Offers)
ALTER TABLE IF EXISTS public.productos
ADD COLUMN IF NOT EXISTS precio_oferta DECIMAL(10,2);

COMMENT ON COLUMN public.productos.precio_oferta IS 'Precio rebajado del producto si está en oferta. Si es NULL, se usa el precio normal.';

-- 3. (Opcional) Trigger para deshabilitar automáticamente si la promo vence?
-- Por ahora lo manejaremos por lógica de App o un Edge Function, 
-- pero dejamos las columnas listas.
