-- rpt_order_form_dbc_usage.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'order_forms',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

with fee_applied_per_statement as (
    select
        fee_transactions.invoice_id,
        -- we ensure absolute value if credits are negative
        sum(abs(fee_transactions.amount)) as fee_applied_amount_usd
    from {{ ref('fact_fee_balance_transactions') }} as fee_transactions
    where
        fee_transactions.canceled_at is null
        and fee_transactions.type in ('PREPAID_BILLING_DEBIT', 'PREPAID_BILLING_EXPIRED_CREDIT', 'DEEL_CREDIT_SPENDING')
    group by 1
),

-- cte to join statement, child invoice, attributes, contracts, and fee summary; calculate allocation
invoice_level_allocation as (
    select
        payment_statements.organization_id,
        org.name as organization_name,
        payment_statements.issued_at,
        payment_statements.invoice_id as parent_invoice_id,
        payment_statements.fee_credit_applied,
        payment_statements.status,
        contracts.name as contract_name,
        payment_statements.paid_at,
        child_invoices.invoice_id as child_invoice_id,
        child_invoices.contract_id,
        fee_summary.fee_applied_amount_usd,
        child_invoices.type as child_invoice_type,
        child_invoices.amount as child_invoice_amount,
        invoice_attributes.primary_product_code,
        -- calculate total amount of relevant child invoices per parent statement
        sum(child_invoices.amount) over (partition by payment_statements.invoice_id) as total_child_invoice_amount_per_statement,
        -- allocate the aggregated fee applied amount proportionally based on the child invoice amount relative to the total
        -- using abs() as fee_applied_amount_usd is already positive from the first cte sum(abs())
        -- div0 handles potential division by zero if total_child_invoice_amount_per_statement is zero
        div0(child_invoices.amount, total_child_invoice_amount_per_statement) * fee_summary.fee_applied_amount_usd as redistributed_fee_amount_usd
    from
        {{ ref('dim_payment_statements') }} as payment_statements
        left join {{ ref('dim_child_invoices') }} as child_invoices
            on payment_statements.invoice_id = child_invoices.parent_invoice_id
            -- include only specific fee-related child invoice types or specific internal contract ids
            and (
                child_invoices.type in (
                    'BACKGROUND_CHECK_FEE_ONE_OFF',
                    'DEEL_PERCENTAGE_FEE',
                    'ENGAGE_PLUGINS',
                    'ENTITY_SETUP_SERVICE',
                    'GLOBAL_PAYROLL_FEES',
                    'IMPLEMENTATION_DELAY',
                    'LATE_PAYMENT_FEE',
                    'LEGAL_CONSULTING',
                    'LEGAL_EQUITY',
                    'MANAGED_HR',
                    'MISSING_SAAS_FEE',
                    'MOBILITY_OFFCYCLE',
                    'NETX_FEE',
                    'PARTNER',
                    'PAYMENT_PROCESSING_FEE',
                    'SHIELD_PERCENTAGE_MANAGEMENT_FEE', 'SHIELD_STANDALONE_MANAGEMENT_FEE', 'STANDALONE_SAAS_FEE', 'US_PAYROLL', 'US_PAYROLL_FEE'
                )
                or child_invoices.contract_id in (
                    -230, -243, -241, -211, -221, -245, -236, -234, -235, -214, -224,
                    -226, -232, -250, -207, -208
                )
            )
        left join {{ ref('dim_invoice_attributes') }} as invoice_attributes
            on child_invoices.invoice_id = invoice_attributes.invoice_id
        left join fee_applied_per_statement as fee_summary
            on payment_statements.invoice_id = fee_summary.invoice_id
        left join {{ ref('dim_contracts') }} as contracts
            on child_invoices.contract_id = contracts.contract_id
        left join {{ ref('dim_organization') }} as org
            on payment_statements.organization_id = org.organization_id
    where
        payment_statements.fee_credit_applied > 0 -- only include statements where a fee credit was actually applied
        and payment_statements.status in ('paid', 'processing') -- only include paid or processing statements
        and fee_summary.fee_applied_amount_usd is not null -- ensure there was a fee amount to distribute
),

-- cte to aggregate redistributed amounts monthly by product, and potentially by contract/type details
final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_trunc(month, paid_at)::date', 'primary_product_code', 'organization_id']) }} as unique_key,
        date_trunc(month, paid_at)::date as paid_month,
        primary_product_code,
        organization_id,
        organization_name,
        -- conditionally select contract id only if it's negative (assuming negative indicates a special internal contract)
        iff(contract_id < 0, contract_id, null) as internal_contract_id,
        iff(contract_id < 0, contract_name, null) as internal_contract_name,
        child_invoice_type,
        sum(redistributed_fee_amount_usd) as consumed_dbc_credits
    from
        invoice_level_allocation
    group by all
)

select *
from final
