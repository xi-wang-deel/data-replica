-- int_organization_payables_monthly.sql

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

invoices as ( -- import invoice data
    select
        i.invoice_id,
        i.organization_id,
        i.status,
        i.is_paid,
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
    where i.type not in (
        'GP_DEPOSIT', 'EOR_DEPOSIT', 'SHIELD_DEPOSIT', 'GP_DEPOSIT_STATEMENT', 'REFUND_STATEMENT',
        'CREDIT_STATEMENT', 'CREDIT_NOTE', 'PREPAID_BILLING_FUNDING_STATEMENT', 'PREPAID_BILLING_STATEMENT'
    )
),

paid_invoice_metrics as ( -- define KPIs for invoices paid
    select
        date_trunc(month, issued_at::date) as reporting_month,
        coalesce(organization_id::text, 'no_organization_attributed') as organization_id_c,
        coalesce(business_unit, 'no_business_unit_attributed') as business_unit_c,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code_c,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id_c', 'business_unit_c', 'primary_product_code_c']) }} as unique_key,
        count(*) as invoices_paid,
        invoices_paid > 0 as is_organization_paid_monthly
    from invoices
    where
        is_paid = true
        and issued_at is not null
    group by 1, 2, 3, 4, 5
),

issued_invoice_metrics as ( -- define KPIs for invoices issued
    select
        date_trunc(month, issued_at::date) as reporting_month,
        coalesce(organization_id::text, 'no_organization_attributed') as organization_id_c,
        coalesce(business_unit, 'no_business_unit_attributed') as business_unit_c,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code_c,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id_c', 'business_unit_c', 'primary_product_code_c']) }} as unique_key,
        count(*) as invoices_issued,
        invoices_issued > 0 as is_organization_payable_monthly
    from invoices
    where
        issued_at is not null
        and status in ('paid', 'processing')
    group by 1, 2, 3, 4, 5
),

contracts_payable_metrics as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'business_unit', 'primary_product_code']) }} as unique_key,
        reporting_month,
        organization_id::text as organization_id,
        business_unit,
        primary_product_code,
        count(distinct case when is_payable = true then contract_id end) as contracts_payable,
        count(distinct case when is_payable = true and is_new_contract = true then contract_id end) as contracts_payable_new,
        count(distinct case when is_payable_activated = true then contract_id end) as contracts_payable_activated,
        count(distinct case when is_payable_deactivated = true then contract_id end) as contracts_payable_deactivated,
        contracts_payable > 0 as has_contracts_payable_monthly,
        contracts_payable_new > 0 as has_contracts_payable_new_monthly
    from {{ ref('int_contract_payable_monthly') }}
    group by 1, 2, 3, 4, 5
),

active_org_ranges as ( -- Union all datasets with start and end date per object
    select
        organization_id_c::text as organization_id,
        business_unit_c as business_unit,
        primary_product_code_c as primary_product_code,
        min(reporting_month)::date as start_date,
        max(reporting_month)::date as end_date
    from paid_invoice_metrics
    group by all

    union all

    select
        organization_id_c::text as organization_id,
        business_unit_c as business_unit,
        primary_product_code_c as primary_product_code,
        min(reporting_month)::date as start_date,
        max(reporting_month)::date as end_date
    from issued_invoice_metrics
    group by all

    union all

    select
        organization_id,
        business_unit,
        primary_product_code,
        min(reporting_month)::date as start_date,
        max(reporting_month)::date as end_date
    from contracts_payable_metrics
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

final as ( -- combine invoice KPIs and date spine
    select
        acods.unique_key,
        acods.reporting_month,
        acods.organization_id,
        acods.business_unit,
        acods.primary_product_code,
        pim.is_organization_paid_monthly,
        iim.is_organization_payable_monthly,
        cpm.contracts_payable,
        cpm.contracts_payable_new,
        cpm.contracts_payable_activated,
        cpm.contracts_payable_deactivated,
        cpm.has_contracts_payable_monthly,
        cpm.has_contracts_payable_new_monthly

    from active_org_date_spine as acods
        left join issued_invoice_metrics as iim
            on acods.unique_key = iim.unique_key
        left join paid_invoice_metrics as pim
            on acods.unique_key = pim.unique_key
        left join contracts_payable_metrics as cpm
            on
                acods.reporting_month = cpm.reporting_month
                and acods.organization_id = cpm.organization_id::text
                and acods.business_unit = cpm.business_unit
                and acods.primary_product_code = cpm.primary_product_code
)

select *
from final
