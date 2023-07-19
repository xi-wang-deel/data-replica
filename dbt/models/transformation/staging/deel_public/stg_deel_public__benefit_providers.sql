-- stg_deel_public__benefit_providers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as benefit_provider_id,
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
    from
        {{ source('deel_public', 'benefit_providers') }}
    where _fivetran_deleted = false
)

select *
from final
