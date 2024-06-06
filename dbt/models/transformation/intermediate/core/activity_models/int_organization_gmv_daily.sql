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
    where date <= current_date()
),

invoices as ( -- import invoices for gmv calcs
    select *
    from {{ ref('base_invoices') }}
    where
        (type not in ('REFUND_STATEMENT', 'CREDIT_NOTE') or type is null)
        and status in ('paid', 'processing', 'pending', 'open')
        and status is not null
        and (contract_id not in ('-223', '-200') or contract_id is null)
),

invoice_gmv_metrics as ( -- define KPIs for gmv metrics
    select
        i.issued_at::date as date, -- categorize issued_at as date field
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

final as ( -- combine gmv KPIs and date spine
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'igm.organization_id', 'igm.business_unit']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        igm.organization_id,
        igm.business_unit,
        igm.primary_product_code,
        igm.count_invoices,
        igm.count_invoices_paid,
        igm.gmv_amount_usd,
        igm.gmv_paid_amount_usd,
        igm.gmv_processing_amount_usd,
        igm.gmv_pending_amount_usd,
        igm.gmv_open_amount_usd
    from
        date_base as d
        inner join invoice_gmv_metrics as igm
            on d.date = igm.date
            -- joining on issued date so we have a record per day where organization has gmv recorded
)

select *
from final
