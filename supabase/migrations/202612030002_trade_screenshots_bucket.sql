insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('trade-screenshots','trade-screenshots',false,10485760,array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do update set public=false,file_size_limit=10485760,allowed_mime_types=excluded.allowed_mime_types;

create policy "Users can upload their own trade screenshots"
on storage.objects for insert to authenticated
with check (bucket_id='trade-screenshots' and (storage.foldername(name))[1]=(select auth.uid())::text);

create policy "Users can view their own trade screenshots"
on storage.objects for select to authenticated
using (bucket_id='trade-screenshots' and (storage.foldername(name))[1]=(select auth.uid())::text);

create policy "Users can delete their own trade screenshots"
on storage.objects for delete to authenticated
using (bucket_id='trade-screenshots' and (storage.foldername(name))[1]=(select auth.uid())::text);