--eor_one_off_revenue.sql
{{ config(
    materialized = 'view',
    schema = 'revenue',
    tags = ['daily']
)
}}

with final as (
--include all one-off management fees that were issued between the 1st of the month and today
    select
        date_trunc(month, current_date) as reporting_month,
        sr.contract_id,
        sum(sr.amount) as one_off_management_fee_revenue
    from {{ ref('stg_deel_public__service_reports') }} as sr
        left join {{ ref('int_child_invoices') }} as inv
            on sr.invoice_id = inv.invoice_id
    where
        sr.type = 'eor_one_off_management_fee'
        and inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and date_trunc(day, inv.issued_at) between reporting_month and current_date
    group by all
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['reporting_month', 'contract_id']) }} as unique_key
from final
