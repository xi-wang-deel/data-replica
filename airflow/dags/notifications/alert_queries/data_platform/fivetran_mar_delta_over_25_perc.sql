with week_stats as (
    select
        date_trunc(day, measured_date) as date,
        connector_id,
        schema_name,
        table_name,
        sum(incremental_rows) as current_mar,
        lag(sum(incremental_rows), 1, 0)
            over (partition BY connector_id, schema_name, table_name  order by date) as previous_mar
    from raw.fivetran_log.incremental_mar
    group by all
)

select
    date,
    connector_id,
    schema_name,
    table_name,
    current_mar,
    previous_mar,
    (current_mar - previous_mar) as mar_diff,
    (current_mar - previous_mar) / nullif(previous_mar, 0) as mar_pct_change
from week_stats
where
    date = date_trunc(day, current_date) - interval '1 day'
    and greatest(current_mar, previous_mar) >= 50000
    and abs(mar_pct_change) >= .25
order by abs(mar_diff) desc
