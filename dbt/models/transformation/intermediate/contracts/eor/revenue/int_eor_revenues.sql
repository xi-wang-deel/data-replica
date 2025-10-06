-- int_eor_revenues.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with max_date_by_currency as (
    select
        to_currency,
        max(conversion_date) as max_created_at_fx
    from {{ ref('int_forex') }}
    group by 1
),

max_conversion_date as (
    select
        fxt.conversion_date,
        fxt.from_currency,
        fxt.to_currency,
        fxt.fx_rate
    from {{ ref('int_forex') }} as fxt
    -- keep only max date per currency
        inner join max_date_by_currency as mdbc
            on
                fxt.to_currency = mdbc.to_currency
                and fxt.conversion_date = mdbc.max_created_at_fx
),

rev_eor_revenues as ( -- only import revenue records for eor where related to management fee
    select
        report_id,
        invoice_id,
        invoice_issued_at,
        invoice_amount,
        invoice_currency,
        contract_id,
        invoice_status,
        contract_currency,
        eor_country,
        eor_type,
        profile_id,
        employee_legal_name,
        employee_email,
        eor_email,
        eor_name,
        has_management_line_item,
        has_local_collection_line_item,
        management_fee,
        management_fee_usd,
        local_collection_fee,
        local_collection_fee_usd,
        eor_management_commission,
        adjustments,
        adjustments_usd,
        fx_rate,
        amount as revenue_amount,
        amount_usd as revenue_amount_usd,
        -- mobility revenues
        expense_fees,
        expense_fees_usd,
        documentation_fee,
        documentation_fee_usd,
        mobility_management_fee,
        mobility_management_fee_usd,
        immigration_fees,
        immigration_fees_usd,
        immigration_fees_split,
        immigration_fees_usd_split,
        null as standalone_fee_usd,
        mobility_revenue,
        mobility_revenue_usd
    from {{ ref('rev_eor_revenues') }}

    union all

    select --- we don't have local currency amounts in service reports model, so we using the usd amount as local to mimic the revenue models
        report_id,
        invoice_id,
        invoice_issued_at,
        invoice_amount,
        invoice_currency,
        contract_id,
        invoice_status,
        contract_currency,
        eor_country,
        eor_type,
        profile_id,
        employee_legal_name,
        employee_email,
        eor_email,
        eor_name,
        has_management_line_item,
        has_local_collection_line_item,
        management_fee_usd as management_fee,
        management_fee_usd,
        local_collection_fee_usd as local_collection_fee,
        local_collection_fee_usd,
        eor_management_commission,
        adjustments_usd as adjustments,
        adjustments_usd,
        fx_rate,
        amount_usd as revenue_amount,
        amount_usd as revenue_amount_usd,
        -- mobility revenues
        expense_fees_usd as expense_fees,
        expense_fees_usd,
        documentation_fee_usd as documentation_fee,
        documentation_fee_usd,
        mobility_management_fee_usd as mobility_management_fee,
        mobility_management_fee_usd,
        immigration_fees_usd as immigration_fees,
        immigration_fees_usd,
        immigration_fees_usd_split as immigration_fees_split,
        immigration_fees_usd_split,
        null as standalone_fee_usd,
        mobility_revenue_usd as mobility_revenue,
        mobility_revenue_usd
    from {{ ref('rev_eor_revenues_service_report') }}

    union all

    select --- adding standalone fees. source is manual in the moment of implementation
        null as report_id,
        invoice_id,
        revenue_date as invoice_issued_at,
        null as invoice_amount,
        'USD' as invoice_currency,
        null as contract_id,
        null as invoice_status,
        null as contract_currency,
        null as eor_country,
        null as eor_type,
        null as profile_id,
        null as employee_legal_name,
        null as employee_email,
        null as eor_email,
        null as eor_name,
        null as has_management_line_item,
        null as has_local_collection_line_item,
        null as management_fee,
        null as management_fee_usd,
        null as local_collection_fee,
        null as local_collection_fee_usd,
        null as eor_management_commission,
        null as adjustments,
        null as adjustments_usd,
        null as fx_rate,
        revenue_in_usd as revenue_amount,
        revenue_in_usd as revenue_amount_usd,
        -- mobility revenues
        null as expense_fees,
        null as expense_fees_usd,
        null as documentation_fee,
        null as documentation_fee_usd,
        null as mobility_management_fee,
        null as mobility_management_fee_usd,
        null as immigration_fees,
        null as immigration_fees_usd,
        null as immigration_fees_split,
        null as immigration_fees_usd_split,
        revenue_in_usd as standalone_fee_usd,
        revenue_in_usd as mobility_revenue,
        revenue_in_usd as mobility_revenue_usd
    from {{ ref('fact_revenues_base') }}
    where revenue_stream_id = 72
)

select
    {{ dbt_utils.generate_surrogate_key(['r.report_id', 'r.invoice_id', 'r.invoice_issued_at']) }} as unique_key,
    r.report_id,
    r.invoice_id,
    r.invoice_issued_at,
    r.invoice_amount,
    r.invoice_currency,
    r.contract_id,
    r.invoice_status,
    r.contract_currency,
    r.eor_country,
    r.eor_type,
    r.employee_legal_name,
    r.employee_email,
    r.eor_email,
    r.eor_name,
    r.has_management_line_item,
    r.has_local_collection_line_item,
    r.management_fee,
    r.management_fee_usd,
    r.local_collection_fee,
    r.local_collection_fee_usd,
    r.eor_management_commission,
    r.adjustments,
    r.adjustments_usd,
    r.fx_rate,
    r.revenue_amount,
    r.revenue_amount_usd,
    fxt.conversion_date as latest_fx_date,
    iff(r.contract_currency in ('USD', 'USDC'), 1, coalesce(r.fx_rate, fxt.fx_rate)) as latest_fx_rate,
    coalesce(r.revenue_amount_usd, r.revenue_amount / latest_fx_rate) as revenue_amount_usd_latest_rate,
    -- mobility revenues
    r.expense_fees,
    r.expense_fees_usd,
    r.documentation_fee,
    r.documentation_fee_usd,
    r.mobility_management_fee,
    r.mobility_management_fee_usd,
    r.immigration_fees,
    r.immigration_fees_usd,
    r.immigration_fees_split,
    r.immigration_fees_usd_split,
    r.standalone_fee_usd,
    r.mobility_revenue,
    r.mobility_revenue_usd
from
    rev_eor_revenues as r
    left join max_conversion_date as fxt
        on r.contract_currency = fxt.to_currency
