-- int_eor_amendment_flow_items.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with amendment_flow_items as (
    select *
    from {{ ref('stg_deel_eor_experience__amendment_flow_items') }}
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
        is_admin_update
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
        afi.is_admin_update
    from custom_amendment_flow_items as afi
        full outer join {{ ref('stg_deel_eor_experience__custom_amendment_items') }} as cai
            on afi.amendment_flow_id = cai.amendment_flow_id

)

select *
from final
