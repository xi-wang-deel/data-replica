-- int_eor_amendment_settings.sql

{{
  config(
    materialized = 'table',
    unique_key = 'amendment_settings_item_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (

    select
        settings_items.amendment_settings_item_id,
        settings_items.amendment_settings_id,
        settings_items.setting_type,
        settings_items.item,
        settings.country as setting_country,
        settings.countersign_enabled as is_countersign_enabled,
        settings.probation_removal_allowed as is_probation_removal_allowed,
        settings.backdating_allowed as is_backdating_allowed,
        settings_items.created_at as setting_created_at,
        settings_items.updated_at as setting_updated_at
    from {{ ref('stg_deel_eor_experience__amendment_settings_items') }} as settings_items
        left join {{ ref('stg_deel_eor_experience__amendment_settings') }} as settings
            on settings_items.amendment_settings_id = settings.amendment_settings_id

)

select *
from final
