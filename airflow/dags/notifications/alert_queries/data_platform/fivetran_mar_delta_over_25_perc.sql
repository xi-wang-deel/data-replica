with week_stats as (
    select
        date_trunc(day, measured_date) as date,
        connector_id as connector_name,
        schema_name,
        table_name,
        sum(incremental_rows) as mar_curr,
        lag(sum(incremental_rows), 1, 0)
            over (partition BY connector_name, schema_name, table_name  order by date) as mar_prev
    from raw.fivetran_log.incremental_mar
    group by all
)

select
    date,
    connector_name,
    schema_name,
    table_name,
    mar_curr,
    mar_prev,
    (mar_curr - mar_prev) as mar_change,
    round((mar_change) / nullif(mar_prev, 0), 1) * 100 || '%' as mar_pct_change
from week_stats
where
    date = date_trunc(day, current_date) - interval '1 day'
    and greatest(mar_curr, mar_prev) >= 10000000
    and div0(mar_change, mar_prev) >= .25
order by div0(mar_change, mar_prev) desc
