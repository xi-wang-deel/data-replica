-- dim_health_provider.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['eor', 'hourly'],
    enabled = False
) }}

with final as (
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
        updated_at
    from {{ source('deel_public', 'health_providers') }} -- selecting from source because these tables are deprecated
    where _fivetran_deleted = false
)

select *
from final
