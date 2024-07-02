-- int_organization_invoices_paid_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with invoices as ( -- import invoice data
    select *
    from {{ ref('base_invoices') }}
),

invoice_metrics as ( -- define KPIs for invoices paid
    select
        i.paid_at::date as reporting_date, -- categorize paid_at as date field
        coalesce(te.organization_id::text, 'no_organization_attributed') as organization_id,
        coalesce(bucm.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(bucm.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        count(*) as invoices_paid,
        round(sum(i.amount_usd), 2) as invoice_paid_amount_usd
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
        {{ dbt_utils.generate_surrogate_key(['reporting_date' , 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        reporting_date,
        organization_id,
        business_unit,
        primary_product_code,
        invoices_paid,
        invoice_paid_amount_usd
    from invoice_metrics
)

select *
from final
