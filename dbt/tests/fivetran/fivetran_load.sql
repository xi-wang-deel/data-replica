{% set schemas = ['public', 'payments', 'hr', 'treasury', 'cards', 'accounting'] %}

with fivetran_tables as (
    select max(write_to_table_end) as max_date
    from raw.fivetran_log_fivetran_platform.fivetran_platform__audit_table
    where connector_name = '{{ var("connector_name", "deel") }}'
)

select
    max_date::date as sync_day,
    date_part(hour, max_date) as sync_hour,
    current_timestamp
from
    fivetran_tables
where
    sync_day = current_date
    and datediff(minute, max_date, current_timestamp) >= 60

union all
select
    max_date::date as sync_day,
    date_part(hour, max_date) as sync_hour,
    current_timestamp
from
    fivetran_tables
where
    sync_day != current_date
