-- Eliminar TODAS las políticas anteriores
DROP POLICY IF EXISTS "Imágenes públicas" ON storage.objects;
DROP POLICY IF EXISTS "Subir imágenes autenticados" ON storage.objects;
DROP POLICY IF EXISTS "Eliminar imágenes propias" ON storage.objects;
DROP POLICY IF EXISTS storage_objects_insert ON storage.objects;
DROP POLICY IF EXISTS storage_objects_select ON storage.objects;
DROP POLICY IF EXISTS storage_objects_update ON storage.objects;
DROP POLICY IF EXISTS storage_objects_delete ON storage.objects;
DROP POLICY IF EXISTS allow_all ON storage.objects;
DROP POLICY IF EXISTS any_upload ON storage.objects;
DROP POLICY IF EXISTS any_select ON storage.objects;

-- Política permisiva para desarrollo — permite todo en bucket imagenes
CREATE POLICY "Acceso total storage desarrollo"
ON storage.objects
FOR ALL
USING ( bucket_id = 'imagenes' )
WITH CHECK ( bucket_id = 'imagenes' );

-- Asegurar que el bucket sea público
UPDATE storage.buckets SET public = true WHERE id = 'imagenes';
