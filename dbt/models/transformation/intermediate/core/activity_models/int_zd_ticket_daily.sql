-- int_zd_ticket_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with tickets as ( -- import zendesk tickets where organization id is present
    select
        it.ticket_id,
        coalesce(it.ticket_linked_organization_id::text, 'no_organization_attributed') as organization_id_coalesce,
        coalesce(buzm.business_unit, 'no_business_unit_attributed') as business_unit,
        it.is_cx_escalated::boolean as is_cx_escalated,
        it.created_at::date as created_date
    from {{ ref('int_zendesk_support_deel__tickets') }} as it
        left join {{ ref('stg_zendesk_support_deel__tickets') }} as st
            on st.ticket_id = it.ticket_id
        left join {{ ref('business_unit_zendesk_mapping') }} as buzm
            on st.custom_product_team = buzm.custom_product_team
    where
        nullif(organization_id_coalesce, '') is not null -- nullif to check for blanks in zendesk data
        and st.status != 'deleted'
),

final as ( -- use spine to build table with a day per a ticket being created
    select
        {{ dbt_utils.generate_surrogate_key(['created_date', 'ticket_id']) }} as unique_key,
        created_date as date,
        ticket_id,
        organization_id_coalesce as organization_id,
        business_unit,
        is_cx_escalated,
        created_date
    from tickets
)

select *
from final
