{% snapshot benefit_providers_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'benefit_provider_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- snapshot is disabled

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
    updated_at,
    null as deleted_at,

    _fivetran_deleted,
    _fivetran_synced
from 
    {{ source('deel_public', 'benefit_providers') }}

{% endsnapshot %}
