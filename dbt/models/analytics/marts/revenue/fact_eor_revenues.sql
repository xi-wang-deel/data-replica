--fact_eor_revenues.sql
{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"],
) }}

with final as (

    select

        -- Primary Key
        report_id,

        -- IDs
        invoice_id,
        contract_id,

        -- Strings
        invoice_currency,
        invoice_status,
        contract_currency,
        eor_country,
        eor_type,
        employee_legal_name,
        employee_email,
        eor_email,
        eor_name,

        -- Numerics
        invoice_amount,
        management_fee,
        management_fee_usd,
        local_collection_fee,
        local_collection_fee_usd,
        eor_management_commission,
        adjustments,
        adjustments_usd,
        fx_rate,
        revenue_amount,
        revenue_amount_usd,
        latest_fx_rate,
        revenue_amount_usd_latest_rate,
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
        standalone_fee_usd,
        mobility_revenue,
        mobility_revenue_usd,

        -- Booleans
        has_management_line_item,
        has_local_collection_line_item,

        -- Dates
        latest_fx_date,

        -- Timestamps
        invoice_issued_at

    from {{ ref('int_eor_revenues') }}

)

select *
from final
