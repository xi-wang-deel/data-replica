-- int_dbc_used_allocation

{{ config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['daily']
) }}

with fee_applied_per_statement as (
    select
        fee_transactions.invoice_id,
        -- we ensure absolute value if credits are negative
        sum(abs(fee_transactions.amount)) as fee_applied_amount_usd
    from {{ ref('stg_deel_public__fee_balance_transactions') }} as fee_transactions
    where
        fee_transactions.canceled_at is null
        and fee_transactions.type in ('PREPAID_BILLING_DEBIT', 'PREPAID_BILLING_EXPIRED_CREDIT', 'DEEL_CREDIT_SPENDING')
    group by 1
),

child_invoices as (
    select
        invoice_id,
        contract_id,
        type,
        amount,
        parent_invoice_id
    from {{ ref('int_child_invoices') }}
    -- include only specific fee-related child invoice types or specific internal contract ids
    where (
        type in (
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
        or contract_id in (
            -230, -243, -241, -211, -221, -245, -236, -234, -235, -214, -224,
            -226, -232, -250, -207, -208
        )
    )
),

-- cte to join statement, child invoice, attributes, contracts, and fee summary; calculate allocation
invoice_level_allocation as (
    select
        payment_statements.organization_id,
        payment_statements.issued_at,
        payment_statements.invoice_id as parent_invoice_id,
        payment_statements.fee_credit_applied,
        payment_statements.status,
        payment_statements.paid_at,
        child_invoices.invoice_id as child_invoice_id,
        child_invoices.contract_id,
        fee_summary.fee_applied_amount_usd,
        child_invoices.type as child_invoice_type,
        child_invoices.amount as child_invoice_amount,
        -- calculate total amount of relevant child invoices per parent statement
        sum(child_invoices.amount) over (partition by payment_statements.invoice_id) as total_child_invoice_amount_per_statement,
        -- allocate the aggregated fee applied amount proportionally based on the child invoice amount relative to the total
        -- using abs() as fee_applied_amount_usd is already positive from the first cte sum(abs())
        -- div0 handles potential division by zero if total_child_invoice_amount_per_statement is zero
        div0(child_invoices.amount, total_child_invoice_amount_per_statement) * fee_summary.fee_applied_amount_usd as redistributed_fee_amount_usd
    from
        {{ ref('int_payment_statements') }} as payment_statements
        left join child_invoices
            on payment_statements.invoice_id = child_invoices.parent_invoice_id
        left join fee_applied_per_statement as fee_summary
            on payment_statements.invoice_id = fee_summary.invoice_id
    where
        payment_statements.fee_credit_applied > 0 -- only include statements where a fee credit was actually applied
        and payment_statements.status in ('paid', 'processing') -- only include paid or processing statements
        and fee_summary.fee_applied_amount_usd is not null -- ensure there was a fee amount to distribute
        and child_invoices.invoice_id is not null -- exclude child invoices without a parent
)

select *
from invoice_level_allocation
