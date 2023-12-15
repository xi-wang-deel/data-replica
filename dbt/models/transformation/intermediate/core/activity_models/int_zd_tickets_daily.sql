-- int_zd_tickets_daily.sql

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

business_unit_zendesk_mapping as ( -- get all revenues records
    select *
    from {{ ref('business_unit_zendesk_mapping') }}
),

tickets as ( -- import zendesk tickets where organization id is present
    select
        it.ticket_id,
        it.ticket_linked_organization_id as organization_id,
        buzm.business_unit,
--         buzm.custom_product_team as product_type,
        it.is_cx_escalated::boolean as is_cx_escalated,
        it.created_at::date as created_date
    from {{ ref('int_zendesk_support_deel__tickets') }} as it
        left join {{ ref('stg_zendesk_support_deel__tickets') }} as st -- Todo: move mapping
            on st.ticket_id = it.ticket_id
        left join business_unit_zendesk_mapping as buzm
            on st.custom_product_team = buzm.custom_product_team
    where nullif(ticket_linked_organization_id, '') is not null -- nullif to check for blanks in zendesk data
),

final as ( -- use spine to build table with a day per a ticket being created
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'tr.ticket_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        tr.*
    from
        date_base as d
        left join tickets as tr
            on d.date = tr.created_date
)

select *
from final
