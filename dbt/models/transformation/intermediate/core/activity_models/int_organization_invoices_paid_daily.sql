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
    where date <= current_date()
),

invoices as ( -- import invoice data
    select *
    from {{ ref('base_invoices') }}
),

invoice_metrics as ( -- define KPIs for invoices paid
    select
        i.paid_at::date as date, -- categorize paid_at as date field
        coalesce(te.organization_id::text, 'no_organization_attributed') as organization_id,
        coalesce(bucm.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(bucm.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        count(*) as invoices_paid,
        round(sum(i.amount_usd), 2) as amount_usd_paid
    from
        invoices as i
        left join {{ ref('stg_deel_public__teams') }} as te
            on i.team_id = te.team_id
        left join {{ ref('business_unit_contract_mapping') }} as bucm
            on i.final_invoice_contract_type = bucm.contract_type
    where
        i.is_paid = true
        and i.type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1, 2, 3, 4
),

final as ( -- combine invoice KPIs and date spine
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'im.organization_id', 'im.business_unit', 'im.primary_product_code']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        im.organization_id,
        im.business_unit,
        im.primary_product_code,
        im.invoices_paid,
        im.amount_usd_paid
    from
        date_base as d
        inner join invoice_metrics as im
            on d.date = im.date
            -- joining on paid date so we have a record per day where organization has a payment executed
)

select *
from final
