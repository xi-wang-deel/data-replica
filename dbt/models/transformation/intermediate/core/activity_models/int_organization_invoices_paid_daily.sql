-- int_organization_invoices_paid_daily.sql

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
),

invoice_metrics as ( -- define KPIs for invoices paid
    select
        i.paid_at::date as date, -- categorize paid_at as date field
        te.organization_id,
        'n/a' as business_unit,
--         i.custom_invoice_type as product_type,
        count(*) as invoices_paid,
        round(sum(i.amount_usd), 2) as amount_usd_paid
--         count_if(i.custom_invoice_type = 'contractor_invoice') as contractor_invoices_paid,
--         round(sum(iff(i.custom_invoice_type = 'contractor_invoice', i.amount_usd, 0)), 2) as contractor_amount_usd_paid,
--         count_if(i.custom_invoice_type = 'contractor_fx_invoice') as contractor_fx_invoices_paid,
--         round(sum(iff(i.custom_invoice_type = 'contractor_fx_invoice', i.amount_usd, 0)), 2) as contractor_fx_amount_usd_paid,
--         count_if(i.custom_invoice_type = 'deel_invoice') as deel_invoices_paid,
--         round(sum(iff(i.custom_invoice_type = 'deel_invoice', i.amount_usd, 0)), 2) as deel_amount_usd_paid,
--         count_if(i.custom_invoice_type = 'deel_fx_invoice') as deel_fx_invoices_paid,
--         round(sum(iff(i.custom_invoice_type = 'deel_fx_invoice', i.amount_usd, 0)), 2) as deel_fx_amount_usd_paid,
--         count_if(i.custom_invoice_type = 'mass_pay_invoice') as mass_pay_invoices_paid,
--         round(sum(iff(i.custom_invoice_type = 'mass_pay_invoice', i.amount_usd, 0)), 2) as mass_pay_amount_usd_paid,
--         count_if(i.custom_invoice_type = 'mass_pay_fx_invoice') as mass_pay_fx_invoices_paid,
--         round(sum(iff(i.custom_invoice_type = 'mass_pay_fx_invoice', i.amount_usd, 0)), 2) as mass_pay_fx_amount_usd_paid
    from
        invoices as i
        left join {{ ref('stg_deel_public__teams') }} as te
            on i.team_id = te.team_id
    where
        i.is_paid = true
        and i.type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1, 2, 3
),

final as ( -- combine invoice KPIs and date spine
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'im.organization_id', 'im.business_unit']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        im.organization_id,
        im.business_unit,
--         im.product_type,
        im.invoices_paid,
        im.amount_usd_paid
--         im.contractor_invoices_paid,
--         im.contractor_amount_usd_paid,
--         im.contractor_fx_invoices_paid,
--         im.contractor_fx_amount_usd_paid,
--         im.deel_invoices_paid,
--         im.deel_amount_usd_paid,
--         im.deel_fx_invoices_paid,
--         im.deel_fx_amount_usd_paid,
--         im.mass_pay_invoices_paid,
--         im.mass_pay_amount_usd_paid,
--         im.mass_pay_fx_invoices_paid,
--         im.mass_pay_fx_amount_usd_paid
    from
        date_base as d
        left join invoice_metrics as im
            on d.date = im.date
            -- joining on paid date so we have a record per day where organization has a payment executed
)

select *
from final
