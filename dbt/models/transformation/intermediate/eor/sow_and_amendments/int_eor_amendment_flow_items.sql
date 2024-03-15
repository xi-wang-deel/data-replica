-- int_eor_amendment_flow_items.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with amendment_settings as (

    select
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
    qualify row_number() over (partition by settings_items.item, settings.country order by settings_items.updated_at desc) = 1

),

amendment_flow_items as (
    select
        items.*,
        settings.amendment_settings_id,
        settings.setting_type,
        settings.setting_country,
        settings.is_countersign_enabled,
        settings.is_probation_removal_allowed,
        settings.is_backdating_allowed,
        settings.setting_created_at,
        settings.setting_updated_at
    from {{ ref('stg_deel_eor_experience__amendment_flow_items') }} as items
        left join {{ ref('stg_deel_eor_experience__amendment_flows') }} as flows
            on items.amendment_flow_id = flows.amendment_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on flows.eor_contract_id = ec.eor_contract_id
        left join amendment_settings as settings
            on
                items.item = settings.item
                and ec.employment_country = settings.setting_country
),

custom_amendment_flow_items as (
    select *
    from amendment_flow_items
    where amendment_type = 'CUSTOM'
),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['amendment_item_id']) }} as unique_key,
        amendment_item_id,
        amendment_flow_id,
        null as custom_amendment_item_id,
        null as custom_amendment_legal_ticket_id,
        initcap(regexp_replace(regexp_replace(item, '([a-z0-9])([A-Z])', '\\1 \\2'), '( Increase| Decrease)', '')) as item,
        item as context,
        amendment_type,
        previous_value,
        new_value,
        null as custom_amendment_status,
        null as custom_amendment_rejection_reason,
        null as custom_amendment_description,
        is_admin_update,
        amendment_settings_id,
        setting_type,
        setting_country,
        is_countersign_enabled,
        is_probation_removal_allowed,
        is_backdating_allowed,
        setting_created_at,
        setting_updated_at
    from amendment_flow_items
    where amendment_type != 'CUSTOM'

    union all

    select
        {{ dbt_utils.generate_surrogate_key(['afi.amendment_item_id', 'cai.custom_amendment_item_id']) }} as unique_key,
        afi.amendment_item_id,
        cai.amendment_flow_id,
        cai.custom_amendment_item_id,
        cai.legal_ticket_id as custom_amendment_legal_ticket_id,
        case
            when cai.type = 'FIELD' then initcap(regexp_replace(cai.context, '([a-z0-9])([A-Z])', '\\1 \\2'))
            else 'Other (Custom)'
        end as item,
        cai.context,
        'CUSTOM' as amendment_type,
        afi.previous_value,
        afi.new_value,
        cai.status as custom_amendment_status,
        cai.rejection_reason as custom_amendment_rejection_reason,
        cai.description as custom_amendment_description,
        afi.is_admin_update,
        afi.amendment_settings_id,
        afi.setting_type,
        afi.setting_country,
        afi.is_countersign_enabled,
        afi.is_probation_removal_allowed,
        afi.is_backdating_allowed,
        afi.setting_created_at,
        afi.setting_updated_at
    from custom_amendment_flow_items as afi
        full outer join {{ ref('stg_deel_eor_experience__custom_amendment_items') }} as cai
            on afi.amendment_flow_id = cai.amendment_flow_id

)

select

    -- Primary Key
    unique_key,

    -- IDs
    amendment_item_id,
    amendment_flow_id,
    custom_amendment_item_id,
    custom_amendment_legal_ticket_id,
    amendment_settings_id,

    -- Strings
    item,
    context,
    amendment_type,
    previous_value,
    new_value,
    custom_amendment_status,
    custom_amendment_rejection_reason,
    custom_amendment_description,
    setting_type,
    setting_country,

    -- Booleans
    is_admin_update,
    is_countersign_enabled,
    is_probation_removal_allowed,
    is_backdating_allowed

from final
