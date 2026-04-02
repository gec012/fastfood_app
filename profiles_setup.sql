CREATE TABLE IF NOT EXISTS profiles (
  id         uuid REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  nombre     text,
  rol        text DEFAULT 'cliente',
  created_at timestamp with time zone DEFAULT now()
);

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, nombre, rol)
  VALUES (
    new.id,
    new.raw_user_meta_data->>'nombre',
    COALESCE(new.raw_user_meta_data->>'rol', 'cliente')
  );
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
