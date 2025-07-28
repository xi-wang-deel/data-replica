-- finance_profiles

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        profile_id,
        user_id,
        team_id,
        current_legal_entity_id,
        last_organization_id,

        -- Strings
        profile_type,
        adjusted_profile_type,
        profile_category,
        country,
        kyc
    from {{ ref('int_finance_profiles') }}
)

select *
from final
