-- fact_contractor_liabilities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}
--- calculations for Treasury FX Exposure
with b as (
    select
        p.email,
        t.currency,
        sum(t.amount) as total,
        array_agg(t.transaction_id) as transaction_id,
        max(t.created_at) as created_at
    from
        {{ ref('stg_deel_public__transactions') }} as t
        inner join {{ ref('stg_deel_public__profile') }} as p
            on
                t.profile_id = p.profile_id
                and p.profile_type = 'contractor'
    where
        t.deleted_at is null
        and t.created_at <= current_date()
    group by 1, 2
)

select
    -- IDs

    -- Strings

    -- Numerics
    b.currency,
    sum(b.total) as amount
    -- Booleans

    -- Dates

    -- Timestamps

    -- Semi-structured data

from b
group by b.currency
having sum(b.total) != 0
