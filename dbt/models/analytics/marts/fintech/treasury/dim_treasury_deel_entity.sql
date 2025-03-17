-- dim_treasury_deel_entity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

select
    -- IDs
    tle.treasury_legal_entity_id,
    tle.legal_entity_id,
    -- Strings
    tu.email as owner_email,
    case
        when tle.country = 'Macedonia' then 'North Macedonia'
        when tle.country = 'South Korea' then 'Korea, Republic of'
        when tle.country = 'Russia' then 'Russian Federation'
        when tle.country = 'Vietnam' then 'Viet Nam'
        else tle.country
    end as country,
    tle.address,
    tle.city,
    tle.display_name,
    tle.legal_name,
    tle.state,
    -- Numerics
    tle.zip_code,
    tle.vat_id,
    tle.tax_code,
    -- Booleans

    -- Dates

    -- Timestamps
    tle.created_at
    -- Semi-structured data

from {{ ref('stg_deel_treasury__legal_entities') }} as tle
    left join {{ ref('stg_deel_treasury__users') }} as tu
        on tle.owner_user_id = tu.user_id
