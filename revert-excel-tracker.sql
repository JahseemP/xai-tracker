-- Undo the yard steel that was pulled by the old Excel tracker ("Update app" button / file upload).
-- Keeps everything from the Fab Tracker page. Safe to run more than once.

-- 1) Turn off the Excel tracker feeds (kept, just switched off, so this can be undone).
update public.app_settings
   set data = data || '{"retired": true}'::jsonb
 where id like 'fab-feed-%';

-- 2) Back up, then remove, any FAB/DROP lines an older upload saved straight into the yard.
create table if not exists public.raw_steel_excel_backup as select * from public.raw_steel where false;
insert into public.raw_steel_excel_backup select * from public.raw_steel r
 where r.id like 'fab-%' and r.id not like 'fab-app-%'
   and not exists (select 1 from public.raw_steel_excel_backup b where b.id = r.id);
delete from public.raw_steel where id like 'fab-%' and id not like 'fab-app-%';

-- To undo:
--   update public.app_settings set data = data - 'retired' where id like 'fab-feed-%';
--   insert into public.raw_steel select * from public.raw_steel_excel_backup on conflict (id) do nothing;
