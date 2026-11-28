-- Gives back the yard steel for every piece that is fab complete on the Fab Tracker page right now
-- (the pieces brought over from the JP Fab Tracker). Pieces marked fab complete AFTER you run this
-- still come out of the yard as normal. Nothing in the tracker itself is changed.
insert into public.app_settings (id, data)
select 'fab-yard-exclude',
       jsonb_build_object('at', now(), 'ids', coalesce(jsonb_agg(id order by id), '[]'::jsonb))
  from public.fab_pieces
 where coalesce(data->>'fabComplete', '') <> ''
on conflict (id) do update set data = excluded.data;

-- To undo (all those pieces come out of the yard again):
--   delete from public.app_settings where id = 'fab-yard-exclude';
