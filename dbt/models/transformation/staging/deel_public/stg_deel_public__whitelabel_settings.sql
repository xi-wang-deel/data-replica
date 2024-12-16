-- stg_deel_public__whitelabel_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id::varchar as whitelabel_setting_id,
        organization_id::varchar as organization_id,

        -- Strings
        business_name as organization_name,
        address as organization_address,
        custom_domain as custom_domain_url,

        email_sender_name as sender_name,
        email_sender_address as sender_email,
        email_light_mode_bg_color_header,
        email_light_mode_bg_color_body,
        email_light_mode_bg_color_footer,
        email_dark_mode_header_bg_color,
        email_dark_mode_body_bg_color,
        email_dark_mode_footer_bg_color,

        -- Booleans
        deleted_at is not null as is_whitelabel_disabled,

        -- Timestamps
        created_at as whitelabel_enabled_at,
        deleted_at as whitelabel_disabled_at,
        updated_at as whitelabel_setting_updated_at,
        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_public', 'white_label_settings') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_org_id('organization_id') }}

)

select *
from final
