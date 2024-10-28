-- fintech_integrity_freshness

with fintech_models as (
select
        model,
        tags
    from analytics.data_internal.dim_dbt_models
    where schema in ('finance', 'payments', 'treasury', 'fintech')
),

unioned as (
select
    table_catalog,
    table_schema,
    table_name,
    table_type,
    is_transient,
    created,
    last_altered
from analytics.information_schema.tables
where lower(table_schema) in ('payments', 'treasury', 'finance', 'fintech')
union all

select
    table_catalog,
    table_schema,
    table_name,
    table_type,
    is_transient,
    created,
    last_altered
from transformation.information_schema.tables
where lower(table_schema) in ('payments', 'treasury', 'finance', 'fintech')
),

relevant_models as (
select
    t.table_catalog,
    t.table_schema,
    t.table_name,
    models.tags,
    t.table_type,
    t.is_transient,
    current_timestamp,
    t.created,
    timestampdiff(minute, t.last_altered, sysdate()) as timestamp_minute_difference,
    t.last_altered,
    dd.is_weekend
from unioned as t
    inner join fintech_models as models
        on lower(t.table_name) = models.model
    left join dev_analytics.utils.dim_date as dd
        on t.last_altered::date = dd.date
),

final as (
select
    table_catalog,
    table_schema,
    table_name,
    current_timestamp,
    tags,
    timestamp_minute_difference,
    case
        when tags ilike '%hourly%' and timestamp_minute_difference <=250 then TRUE
        when tags ilike '%hourly%' and timestamp_minute_difference > 250 then FALSE
        /* Weekend hourly cadence is slower*/
        when tags ilike '%hourly%' and is_weekend = TRUE and timestamp_minute_difference <=450 then TRUE
        when tags ilike '%hourly%' and is_weekend = TRUE and timestamp_minute_difference > 450 then FALSE

        when tags ilike '%bi_daily%' and timestamp_minute_difference <=730 then TRUE
        when tags ilike '%bi_daily%' and timestamp_minute_difference > 730 then FALSE

        when tags ilike '%daily%' and timestamp_minute_difference <=1442 then TRUE
        when tags ilike '%daily%' and timestamp_minute_difference > 1442 then FALSE

        when tags ilike '%quicksync%' and timestamp_minute_difference <=35 then TRUE
        when tags ilike '%quicksync%' and timestamp_minute_difference > 35 then FALSE
        end as is_fresh
    from relevant_models
    where is_fresh = FALSE
)

select
    table_catalog,
    table_schema,
    table_name,
    tags,
    timestamp_minute_difference
from final
