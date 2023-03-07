{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    tle.treasury_legal_entity_id,
    tle.legal_entity_id,
    tle.created_at,
    tu.email as owner_email,
    case
        when tle.country = 'Macedonia' then 'North Macedonia'
        when tle.country = 'South Korea' then 'Korea, Republic of'
        when tle.country = 'Russia' then 'Russian Federation'
        when tle.country = 'Vietnam' then 'Viet Nam'
        else tle.country
    end as country,
    tle.zip_code,
    tle.address,
    tle.city,
    tle.display_name,
    tle.legal_name,
    tle.vat_id,
    tle.tax_code,
    tle.state
from {{ active_snapshot('treasury_legal_entities_snapshot') }} tle
    left join {{ active_snapshot('treasury_users_snapshot') }} tu
        on tu.user_id = tle.owner_user_id