-- alert_fintech_integrity_freshness

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

-- fintech_integrity_freshness

with fintech_models as (
    select
        model,
        tags
    from {{ ref('dim_dbt_models') }}
    where schema in ('finance', 'payments', 'treasury', 'fintech')
),

unioned as (
    select
        db,
        table_schema,
        table_name,
        table_type,
        is_transient,
        created,
        last_altered
    from {{ ref('stg_snowflake_public__information_schema') }}
    where
        lower(table_schema) in ('payments', 'treasury', 'finance', 'fintech')
        and db = 'TRANSFORMATION'
    union all

    select
        db,
        table_schema,
        table_name,
        table_type,
        is_transient,
        created,
        last_altered
    from {{ ref('stg_snowflake_public__information_schema') }}
    where
        lower(table_schema) in ('payments', 'treasury', 'finance', 'fintech')
        and db = 'ANALYTICS'
),

relevant_models as (
    select
        t.db,
        t.table_schema,
        t.table_name,
        models.tags,
        t.table_type,
        t.is_transient,
        current_timestamp, -- noqa
        t.created,
        timestampdiff(minute, t.last_altered, sysdate()) as timestamp_minute_difference,
        t.last_altered,
        dd.is_weekend
    from unioned as t
        inner join fintech_models as models
            on lower(t.table_name) = models.model
        left join {{ ref('dim_date') }} as dd
            on t.last_altered::date = dd.date
),

final as (
    select
        db,
        table_schema,
        table_name,
        current_timestamp, -- noqa
        tags,
        timestamp_minute_difference,
        case
            /* Weekend hourly cadence is slower*/
            when tags ilike '%hourly%' and is_weekend = true then timestamp_minute_difference <= 450 * 5
            when tags ilike '%hourly%' then timestamp_minute_difference <= 250 * 5
            when tags ilike '%bi_daily%' then timestamp_minute_difference <= 730 * 2
            when tags ilike '%daily%' then timestamp_minute_difference <= 1442 * 2
            when tags ilike '%quicksync%' then timestamp_minute_difference <= 35 * 2
            else false -- Default to false if no matching tag/condition is met
        end as is_fresh
    from relevant_models
    where is_fresh = false
)

select
    db,
    table_schema,
    table_name,
    tags,
    timestamp_minute_difference
from final
