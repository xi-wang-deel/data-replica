{% snapshot health_providers_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'health_provider_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- snapshot is disabled


select 
    id as health_provider_id,
    name,
    currency,
    type,
    ending_rule,
    days_to_cancel,
    employee_editing_message,
    pricing_info_link,
    home_page_url,
    client_info_banner,
    fixed_price as is_fixed_price,
    is_unisure,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'health_providers') }}

{% endsnapshot %}
