-- int_zd_ticket_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

-- Todo: talk with CX around key KPIs and refactoring work to integrate into this modeling
-- Do we want to have a record per day a ticket was open?
-- Flag creation and solved date - count those as 1
-- Once aggregated, we have on a day, how many tickets were open - of those how many are created and how many solved on that day

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
),

business_unit_zendesk_mapping as ( -- Todo: move business mapping upstream
    select *
    from {{ ref('business_unit_zendesk_mapping') }}
),

tickets as ( -- import zendesk tickets where organization id is present
    select
        it.ticket_id,
        coalesce(it.ticket_linked_organization_id::text, 'no_organization_attributed') as organization_id_coalesce,
        buzm.business_unit,
        it.is_cx_escalated::boolean as is_cx_escalated,
        it.created_at::date as created_date
    from {{ ref('int_zendesk_support_deel__tickets') }} as it
        left join {{ ref('stg_zendesk_support_deel__tickets') }} as st
            on st.ticket_id = it.ticket_id
        left join business_unit_zendesk_mapping as buzm
            on st.custom_product_team = buzm.custom_product_team
    where nullif(organization_id_coalesce, '') is not null -- nullif to check for blanks in zendesk data
),

final as ( -- use spine to build table with a day per a ticket being created
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'tr.ticket_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        tr.ticket_id,
        tr.organization_id_coalesce as organization_id,
        tr.business_unit,
        tr.is_cx_escalated,
        tr.created_date
    from
        date_base as d
        left join tickets as tr
            on d.date = tr.created_date
)

select *
from final
