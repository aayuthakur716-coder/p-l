alter table public.trades add column if not exists asset_tag text,add column if not exists total_fees numeric(30,12) not null default 0,add column if not exists base_fee numeric(30,12) not null default 0,add column if not exists gst numeric(30,12) not null default 0,add column if not exists import_source text,add column if not exists import_batch_id uuid,add column if not exists import_order_ids text[] not null default '{}';
create table if not exists public.delta_order_imports(id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,order_id text not null,trade_id uuid not null references public.trades(id) on delete cascade,created_at timestamptz not null default now(),unique(user_id,order_id));
alter table public.delta_order_imports enable row level security;
drop policy if exists delta_order_imports_owner_all on public.delta_order_imports;
create policy delta_order_imports_owner_all on public.delta_order_imports for all to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
grant select,insert,delete on public.delta_order_imports to authenticated;
create or replace function public.import_delta_trade(p_trade jsonb,p_order_ids text[]) returns uuid language plpgsql security invoker set search_path='' as $$
declare v_user uuid:=auth.uid();v_trade_id uuid;v_order text;
begin
 if v_user is null then raise exception 'Authentication required';end if;
 if coalesce(array_length(p_order_ids,1),0)=0 then raise exception 'At least one Delta order ID is required';end if;
 insert into public.trades(user_id,traded_at,symbol,exchange,market_type,position_type,calculation_model,settlement_currency,entry_price,exit_price,quantity,gross_pnl,fees,total_fees,base_fee,gst,net_pnl,asset_tag,import_source,import_batch_id,import_order_ids,external_trade_id,notes)
 values(v_user,(p_trade->>'traded_at')::timestamptz,p_trade->>'symbol','Delta Exchange',p_trade->>'market_type',p_trade->>'position_type','manual',coalesce(p_trade->>'settlement_currency','USD'),nullif(p_trade->>'entry_price','')::numeric,nullif(p_trade->>'exit_price','')::numeric,nullif(p_trade->>'quantity','')::numeric,nullif(p_trade->>'gross_pnl','')::numeric,coalesce(nullif(p_trade->>'fees','')::numeric,0),coalesce(nullif(p_trade->>'total_fees','')::numeric,0),coalesce(nullif(p_trade->>'base_fee','')::numeric,0),coalesce(nullif(p_trade->>'gst','')::numeric,0),nullif(p_trade->>'net_pnl','')::numeric,p_trade->>'asset_tag','delta_csv',nullif(p_trade->>'import_batch_id','')::uuid,p_order_ids,'delta:'||md5(array_to_string(p_order_ids,':')),p_trade->>'notes') returning id into v_trade_id;
 foreach v_order in array p_order_ids loop insert into public.delta_order_imports(user_id,order_id,trade_id) values(v_user,v_order,v_trade_id) on conflict(user_id,order_id) do nothing;end loop;
 return v_trade_id;
end;$$;
revoke all on function public.import_delta_trade(jsonb,text[]) from public,anon;
grant execute on function public.import_delta_trade(jsonb,text[]) to authenticated;
