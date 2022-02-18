select
    done::date as sync_day,
    date_part(hour, done) as sync_hour,
    sum(rows_updated_or_inserted) as total_rows
from raw.deel_public.fivetran_audit
where
    sync_day = current_date
    and sync_hour != date_part(hour, current_timestamp)
group by 1, 2
order by 1 desc, 2 desc
limit 1