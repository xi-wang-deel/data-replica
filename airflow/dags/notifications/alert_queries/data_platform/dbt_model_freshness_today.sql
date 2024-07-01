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
    having
        hours_since_last_sync > 4
        and hours_since_last_sync <= 24
),

aggregate as ( -- aggregate to a single granularity so we can apply a filter in select statement in following section
    select count(*) as table_count
    from table_freshness
)

select iff(table_count > 200, true, false) as check_value from aggregate
