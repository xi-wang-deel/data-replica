with table_freshness as (
    select
       connector_name,
       schema_name,
       table_name::varchar as table_name,
       date_trunc(minute, max(write_to_table_end)) as last_write_at,
       abs(timestampdiff(hour, current_timestamp, max(write_to_table_end))) as hours_since_last_sync
    from raw.fivetran_log_fivetran_platform.fivetran_platform__audit_table
    where
        connector_name = 'deel'
        and table_name != 'fivetran_audit'
    group by all
    having hours_since_last_sync > 3
),

table_aggregate_stats as (
    select
        case
            when hours_since_last_sync <= 24 then '1) Within 1 day'
            when hours_since_last_sync > 24 and hours_since_last_sync <= 72 then '2) Within 1-3 days'
            when hours_since_last_sync > 72 and hours_since_last_sync <= 168 then '3) Within 3-7 days'
            else '4) Over one week'
        end as last_sync_window,
        count(*) as count_tables
    from table_freshness
    group by 1
    order by 1
)

select
   *
from table_aggregate_stats
order by 1
