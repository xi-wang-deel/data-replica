-- int_organization_gmv_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('int_date') }}
    where date <= current_date()
),

base_invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_payment_statements')
    ]) }}
),

invoices as ( -- import invoices for gmv calcs
    select
        i.invoice_id,
        i.organization_id,
        i.status,
        i.issued_at,
        i.paid_at,
        i.amount_usd,
        bu.primary_product_code,
        bu.business_unit
    from base_invoices as i
        left join {{ ref('int_invoice_attributes') }} as atts
            on i.invoice_id = atts.invoice_id
        left join {{ ref('stg_seeds_business_units') }} as bu
            on atts.primary_product_code = bu.primary_product_code
    where
        (i.type not in ('REFUND_STATEMENT', 'CREDIT_NOTE') or i.type is null)
        and i.status in ('paid', 'processing', 'pending', 'open')
        and i.status is not null
        and (i.contract_id not in ('-223', '-200') or i.contract_id is null)
        and date_trunc('month', i.issued_at) <= date_trunc(month, current_date) -- include all issued invoices for up to the current month (used in fact_ monthly aggregate table)
),

issued_invoice_gmv_metrics as ( -- define KPIs for gmv metrics
    select
        date_trunc(month, issued_at)::date as reporting_month, -- categorize issued_at as month field
        coalesce(organization_id::text, 'no_organization_attributed') as organization_id_c,
        coalesce(business_unit, 'no_business_unit_attributed') as business_unit_c,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code_c,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id_c', 'business_unit_c', 'primary_product_code_c']) }} as unique_key,
        round(sum(iff(status in ('paid', 'processing', 'pending', 'open'), amount_usd, null)), 2) as gmv_amount_usd_by_issue_date,
        round(sum(iff(status = 'paid', amount_usd, null)), 2) as gmv_paid_amount_usd_by_issue_date,
        round(sum(iff(status = 'processing', amount_usd, null)), 2) as gmv_processing_amount_usd_by_issue_date,
        round(sum(iff(status = 'pending', amount_usd, null)), 2) as gmv_pending_amount_usd_by_issue_date,
        round(sum(iff(status = 'open', amount_usd, null)), 2) as gmv_open_amount_usd_by_issue_date
    from invoices
    where issued_at is not null
    group by all
),

paid_invoice_gmv_metrics as ( -- define KPIs for gmv metrics
    select
        date_trunc(month, paid_at)::date as reporting_month, -- categorize paid_at as month field
        coalesce(organization_id::text, 'no_organization_attributed') as organization_id_c,
        coalesce(business_unit, 'no_business_unit_attributed') as business_unit_c,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code_c,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id_c', 'business_unit_c', 'primary_product_code_c']) }} as unique_key,
        round(sum(iff(status in ('paid', 'processing'), amount_usd, null)), 2) as gmv_amount_usd_by_paid_date,
        round(sum(iff(status = 'paid', amount_usd, null)), 2) as gmv_paid_amount_usd_by_paid_date,
        round(sum(iff(status = 'processing', amount_usd, null)), 2) as gmv_processing_amount_usd_by_paid_date
    from invoices
    where paid_at is not null
    group by all
),

active_org_ranges as ( -- Union all datasets with start and end date per object
    select
        organization_id_c::text as organization_id,
        business_unit_c as business_unit,
        primary_product_code_c as primary_product_code,
        min(reporting_month)::date as start_date,
        max(reporting_month)::date as end_date
    from issued_invoice_gmv_metrics
    group by all

    union all

    select
        organization_id_c::text as organization_id,
        business_unit_c as business_unit,
        primary_product_code_c as primary_product_code,
        min(reporting_month)::date as start_date,
        max(reporting_month)::date as end_date
    from paid_invoice_gmv_metrics
    group by all
),

combined_org_ranges as ( -- get start and end date per org per - used in date spine
    select
        organization_id,
        business_unit,
        primary_product_code,
        date_trunc(month, min(start_date))::date as start_date,
        date_trunc(month, max(end_date))::date as end_date
    from active_org_ranges
    group by all
),

active_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'cor.organization_id', 'cor.business_unit', 'cor.primary_product_code']) }} as unique_key,
        d.date as reporting_month,
        cor.organization_id,
        cor.business_unit,
        cor.primary_product_code
    from
        date_base as d
        inner join combined_org_ranges as cor
            on d.date between cor.start_date and cor.end_date
),

final as ( -- create unique key
    select
        acods.unique_key,
        acods.reporting_month,
        acods.organization_id,
        acods.business_unit,
        acods.primary_product_code,

        -- GMV Metrics by Issued At Month
        iim.gmv_amount_usd_by_issue_date::numeric(38, 2) as gmv_amount_usd_by_issue_date,
        iim.gmv_paid_amount_usd_by_issue_date::numeric(38, 2) as gmv_paid_amount_usd_by_issue_date,
        iim.gmv_processing_amount_usd_by_issue_date::numeric(38, 2) as gmv_processing_amount_usd_by_issue_date,
        iim.gmv_pending_amount_usd_by_issue_date::numeric(38, 2) as gmv_pending_amount_usd_by_issue_date,
        iim.gmv_open_amount_usd_by_issue_date::numeric(38, 2) as gmv_open_amount_usd_by_issue_date,
        -- GMV Metrics by Paid At Month
        pim.gmv_amount_usd_by_paid_date::numeric(38, 2) as gmv_amount_usd_by_paid_date,
        pim.gmv_paid_amount_usd_by_paid_date::numeric(38, 2) as gmv_paid_amount_usd_by_paid_date,
        pim.gmv_processing_amount_usd_by_paid_date::numeric(38, 2) as gmv_processing_amount_usd_by_paid_date

    from active_org_date_spine as acods
        left join issued_invoice_gmv_metrics as iim
            on acods.unique_key = iim.unique_key
        left join paid_invoice_gmv_metrics as pim
            on acods.unique_key = pim.unique_key
)

select *
from final
