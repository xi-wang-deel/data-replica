-- int_organization_gmv_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with invoices as ( -- import invoices for gmv calcs
    select *
    from {{ ref('base_invoices') }}
    where
        (type not in ('REFUND_STATEMENT', 'CREDIT_NOTE') or type is null)
        and status in ('paid', 'processing', 'pending', 'open')
        and status is not null
        and (contract_id not in ('-223', '-200') or contract_id is null)
        and date_trunc('month', issued_at) <= date_trunc(month, current_date) -- include all issued invoices for up to the current month (used in fact_ monthly aggregate table)
),

invoice_gmv_metrics as ( -- define KPIs for gmv metrics
    select
        i.issued_at::date as reporting_date, -- categorize issued_at as date field
        coalesce(te.organization_id::text, 'no_organization_attributed') as organization_id,
        coalesce(bucm.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(bucm.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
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
            on i.final_invoice_contract_type = bucm.contract_type
    group by all
),

final as ( -- create unique key
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date' , 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        reporting_date,
        organization_id,
        business_unit,
        primary_product_code,
        count_invoices,
        count_invoices_paid,
        gmv_amount_usd,
        gmv_paid_amount_usd,
        gmv_processing_amount_usd,
        gmv_pending_amount_usd,
        gmv_open_amount_usd
    from invoice_gmv_metrics
)

select *
from final
