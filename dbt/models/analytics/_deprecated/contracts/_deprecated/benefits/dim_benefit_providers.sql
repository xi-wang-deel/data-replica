-- dim_benefit_providers.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['eor', 'hourly'],
    enabled = False
) }}

with final as (
    select
        benefit_provider_id,
        eor_id,
        benefit_id,

        home_page_url,
        contribution_settings,
        visibility,
        contribution_type,
        is_unisure,
        is_plan_based,
        after_onboarding_banner_for_employee,
        onboarding_banner_for_client,
        after_onboarding_banner_for_client,
        max_contribution,
        min_contribution,
        name,
        quote_banner,
        currency,
        onboarding_banner_for_employee,

        created_at,
        updated_at
    from {{ ref('stg_deel_public__benefit_providers') }}
)

select *
from final
