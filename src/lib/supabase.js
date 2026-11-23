import { createClient } from '@supabase/supabase-js';

// Misma base de datos que usa la tienda (clave publicable: segura en el navegador;
// lo que protege los datos son las políticas RLS de Supabase, no esta clave).
const SUPABASE_URL = 'https://iqynujgpuatvxvlzuuwt.supabase.co';
const SUPABASE_PUBLISHABLE_KEY = 'sb_publishable_4HTuvGBCesz-3iqFqkeTbg_W8ed1JUK';

export const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY);
