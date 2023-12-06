-- dim_gp_expenses.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        er.expense_request_id,
        er.contract_id,
        c.contract_oid,
        p.last_organization_id,
        c.client_legal_entity_id,
        er.decided_by_profile_id,
        er.payroll_event_id,
        er.expense_category_id,
        er.approved_category_id,
        er.public_id,

        er.description,
        er.vendor_name,
        er.name,
        er.decision_reason,
        er.status,
        er.receipt_currency,
        epc.payroll_cycle_reference,
        c.country,

        er.vat_rate_percentage,
        er.vat_amount_in_entity_currency,
        er.vat_amount_in_receipt_currency,
        er.receipt_amount_in_entity_currency,
        er.approved_amount_in_entity_currency,
        er.receipt_amount,

        er.is_business_expense,

        er.receipt_date,
        er.decided_at,
        er.created_at,
        er.updated_at
    from
        {{ ref('stg_deel_public__expense_requests') }} as er
        left join {{ ref('stg_deel_public__contract') }} as c
            on c.contract_id = er.contract_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on p.last_organization_id = c.client_profile_id
        left join {{ ref('fact_payroll_cycles') }} as epc
            on epc.payroll_event_id = er.payroll_event_id
    where c.contract_type_main = 'gp'
)

select *
from final
