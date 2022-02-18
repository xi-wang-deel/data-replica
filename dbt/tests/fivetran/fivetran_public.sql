select
    a.done::date as sync_day,
    date_part(hour, a.done) as sync_hour,
    sum(a.rows_updated_or_inserted) as total_rows
from raw.deel_public.fivetran_audit a
where
    sync_day = current_date
    and sync_hour != date_part(hour, current_timestamp)
    and sync_hour = (select max(date_part(hour, i.done)) from raw.deel_public.fivetran_audit i where i.done::date = a.done::date)
group by 1, 2
