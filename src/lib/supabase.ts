import { createClient as createSupabaseClient } from '@supabase/supabase-js';
export function supabase(){const url=process.env.NEXT_PUBLIC_SUPABASE_URL;const key=process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;if(!url||!key)throw new Error('Set the Supabase URL and publishable key in your environment.');return createSupabaseClient(url,key);}
