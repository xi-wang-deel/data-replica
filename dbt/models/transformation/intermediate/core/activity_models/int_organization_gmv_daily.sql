-- int_organization_gmv_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
),

invoices as ( -- add custom logic for invoice records
    select
        *,
        -- Custom Invoice Type Field
        case
            when is_parent_invoice = true and currency != payment_currency then 'mass_pay_fx_invoice'
            when is_parent_invoice = true then 'mass_pay_invoice'
            when contract_id < 0 and is_parent_invoice = false then 'deel_invoice'
            when contract_id < 0 and is_parent_invoice = false and currency != payment_currency then 'deel_fx_invoice'
            when contract_id > 0 and is_parent_invoice = false and currency != payment_currency then 'contractor_fx_invoice'
            when contract_id > 0 and is_parent_invoice = false then 'contractor_invoice'
            else 'other_invoice'
        end as custom_invoice_type
    from {{ ref('base_invoices') }}
    where
        type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
        and status in ('paid', 'processing', 'pending', 'open')
        and contract_id not in ('-223', '-200')
),

invoice_gmv_metrics as ( -- define KPIs for gmv metrics
    select
        i.issued_at::date as date, -- categorize issued_at as date field
        te.organization_id,
        i.business_unit,
        count(distinct i.invoice_id) as count_invoices,
        count(distinct iff(i.status = 'paid', i.invoice_id, null)) as count_invoices_paid,
        round(sum(iff(i.status in ('paid', 'processing', 'pending', 'open'), i.amount_usd, null)), 2) as gmv_amount_usd,
        round(sum(iff(i.status = 'paid', i.amount_usd, null)), 2) as gmv_paid_amount_usd,
        round(sum(iff(i.status = 'processing', i.amount_usd, null)), 2) as gmv_processing_amount_usd,
        round(sum(iff(i.status = 'pending', i.amount_usd, null)), 2) as gmv_pending_amount_usd,
        round(sum(iff(i.status = 'open', i.amount_usd, null)), 2) as gmv_open_amount_usd
    from
        invoices as i
        left join {{ ref('stg_deel_public__teams') }} as te
            on i.team_id = te.team_id
        left join {{ ref('business_unit_contract_mapping') }} as bucm
            on i.final_invoice_contract_type = bucm.contract_type_main
    group by all
),

final as ( -- combine gmv KPIs and date spine
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'igm.organization_id', 'igm.business_unit']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        igm.organization_id,
        igm.business_unit,
        igm.count_invoices,
        igm.count_invoices_paid,
        igm.gmv_amount_usd,
        igm.gmv_paid_amount_usd,
        igm.gmv_processing_amount_usd,
        igm.gmv_pending_amount_usd,
        igm.gmv_open_amount_usd
    from
        date_base as d
        left join invoice_gmv_metrics as igm
            on d.date = igm.date
            -- joining on issued date so we have a record per day where organization has gmv recorded
)

select *
from final
