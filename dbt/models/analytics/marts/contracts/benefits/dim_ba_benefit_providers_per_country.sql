-- dim_ba_benefit_providers_per_country.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'benefits',
    tags = ['daily', 'eor']
) }}

with final as (

    select

        -- IDs
        legal_entity_id,

        -- Strings
        legal_entity_name,
        country_code,
        country_name,
        global_providers_health,
        global_providers_life,
        global_providers_pension,
        global_providers_meal_voucher,
        local_providers_health,
        local_providers_life,
        local_providers_pension,
        local_providers_meal_voucher,

        -- Booleans
        is_internal

    from {{ ref('int_ba_benefit_providers_per_country') }}

)

select *
from final
