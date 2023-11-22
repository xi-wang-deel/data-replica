-- int_gp_deposit_liabilities

{{
  config(
    materialized = 'table',
    schema = 'finance',
    tags = ['hourly']
  )
}}

with deposits as (
    select
        c.contract_id,
        c.contract_oid,
        hr.invoice_id,
        hr.hourly_report_id,
        'gp' as type,
        c.currency,
        hr.amount,
        to_date(i.money_received_at) as transacted_date
    from {{ ref('stg_deel_public__hourly_report') }} as hr
        inner join {{ ref('stg_deel_public__contract') }} as c
            on hr.contract_id = c.contract_id
        inner join {{ ref('stg_deel_public__legal_entities') }} as le
            on c.client_legal_entity_id = le.legal_entity_id
        inner join {{ ref('stg_deel_public__invoice') }} as i
            on hr.invoice_id = i.invoice_id
    where
        hr.type = 'gp_deposit'
        and hr.status not in ('not_payable', 'approved', 'processing')
),

final as (
    select
        -- IDs
        contract_id,
        contract_oid,
        invoice_id,
        hourly_report_id,
        -- Strings
        type,
        currency,
        -- Numerics
        amount,
        iff(amount > 0, 'deposit', 'refund') as transaction_type,
        -- Booleans
        -- Dates
        -- Timestamps
        transacted_date
    -- Semi-structured data

    from deposits
)

select *
from final
