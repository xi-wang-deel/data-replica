{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with gp_entity_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where experience_type = 'GP'
),

entities as (
    select *
    from {{ ref('dim_legal_entity') }}
),

final as (
    select
        -- IDs
        gp_entity_settings.payroll_legal_entity_id,
        gp_entity_settings.icp_id,
        entities.organization_id,

        -- Strings
        gp_entity_settings.cycle_type,
        entities.legal_entity_name,
        entities.country_code,

        -- Booleans
        gp_entity_settings.is_payroll_entity_active,

        -- Dates
        entities.created_at,
        entities.updated_at

    from gp_entity_settings
    left join entities
        on gp_entity_settings.payroll_legal_entity_id = entities.legal_entity_id
)

select *
from final
