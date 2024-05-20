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
        to_date(i.money_received_at) as transacted_date,
        teams.organization_id,
        o.name as organization_name,
        le.legal_entity_id,
        le.name as legal_entity_name,
        i.payment_amount,
        i.payment_currency,
        i.money_received_at is null as is_money_received_at_missing
    from {{ ref('stg_deel_public__hourly_report') }} as hr
        inner join {{ ref('stg_deel_public__contract') }} as c
            on hr.contract_id = c.contract_id
        inner join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
        inner join {{ ref('stg_deel_public__legal_entities') }} as le
            on
                c.client_legal_entity_id = le.legal_entity_id
                and teams.organization_id = le.organization_id
        inner join {{ ref('stg_deel_public__invoice') }} as i
            on hr.invoice_id = i.invoice_id
        left join {{ ref('stg_deel_public__organizations') }} as o
            on teams.organization_id = o.organization_id
    where
        hr.type = 'gp_deposit'
        and hr.status not in ('not_payable', 'approved', 'processing')
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['contract_id' , 'invoice_id', 'amount', 'hourly_report_id']) }}
            as unique_key,
        contract_id,
        contract_oid,
        invoice_id,
        hourly_report_id,
        organization_id,
        legal_entity_id,
        -- Strings
        organization_name,
        legal_entity_name,
        type,
        payment_currency,
        currency as deposit_currency,
        'standard' as deposit_type,
        -- Numerics
        payment_amount,
        amount as invoice_amount,
        iff(amount > 0, 'deposit', 'refund') as transaction_type,
        -- Booleans
        iff(transaction_type = 'deposit', is_money_received_at_missing, null) as is_money_received_at_missing,
        -- Dates
        -- Timestamps
        transacted_date
    -- Semi-structured data

    from deposits
)

select *
from final
