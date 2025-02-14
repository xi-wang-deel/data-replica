-- int_gp_deposit_liabilities

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with invoices as (
    select
        child.invoice_id,
        child.root_invoice_id as parent_invoice_id,
        child.status,
        parent.status as parent_invoice_status,
        child.updated_at,
        child.paid_at
    from {{ ref('stg_deel_public__invoice') }} as child
        left join {{ ref('stg_deel_public__invoice') }} as parent
            on child.root_invoice_id = parent.invoice_id
),

deposits as (
    select
        c.contract_id,
        c.contract_oid,
        hr.invoice_id,
        hr.hourly_report_id,
        i.status,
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

refund_payables as (
    select distinct invoice_id
    from deposits
),

refunds as (
    select
        c.contract_id,
        c.contract_oid,
        cn.invoice_id,
        hr.hourly_report_id,
        ci.organization_id,
        si.status,
        le.legal_entity_id,
        o.name as organization_name,
        le.name as legal_entity_name,
        'gp' as type,
        cn.currency,
        cn.amount,
        cn.payment_amount,
        cn.created_at as transacted_date,
        cn.refund_for,
        cn.money_received_at is null as is_money_received_at_missing,
        drct.refund_for_contract_termination_from_date,
        cn.type as cn_type,
        ci.type as ci_type
    from {{ ref('int_credit_notes') }} as cn
        inner join {{ ref('int_child_invoices') }} as ci
            on cn.refund_for = ci.invoice_id
        inner join {{ ref('stg_deel_public__contract') }} as c
            on cn.contract_id = c.contract_id
        inner join {{ ref('stg_deel_public__legal_entities') }} as le
            on cn.recipient_legal_entity_id = le.legal_entity_id
        inner join {{ ref('stg_deel_public__organizations') }} as o
            on ci.organization_id = o.organization_id
        inner join {{ ref('stg_deel_public__invoice') }} as si
            on cn.refund_for = si.invoice_id
        inner join {{ ref('stg_deel_public__hourly_report') }} as hr
            on cn.invoice_id = hr.invoice_id
        inner join refund_payables as rp
            on cn.refund_for = rp.invoice_id
        inner join {{ ref('int_deposit_refunds_contract_termination') }} as drct
            on
                c.contract_id = drct.contract_id
    where
        cn.type in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
        and ci.type in ('GP_DEPOSIT', 'GP_DEPOSIT_STATEMENT')
),

invoice_conversion as (
    select
        fx_rate,
        conversion_date,
        to_currency
    from {{ ref('int_forex') }}
),

unioned as (
    select
        contract_id,
        contract_oid,
        invoice_id,
        hourly_report_id,
        organization_id,
        legal_entity_id,
        organization_name,
        legal_entity_name,
        type,
        status,
        currency as payment_currency,
        currency as deposit_currency,
        'standard' as deposit_type,
        'refund' as transaction_type,
        payment_amount,
        amount,
        transacted_date,
        refund_for_contract_termination_from_date,
        is_money_received_at_missing
    from refunds

    union all

    select
        contract_id,
        contract_oid,
        invoice_id,
        hourly_report_id,
        organization_id,
        legal_entity_id,
        organization_name,
        legal_entity_name,
        type,
        status,
        payment_currency,
        currency as deposit_currency,
        'standard' as deposit_type,
        'deposit' as transaction_type,
        payment_amount,
        amount,
        transacted_date,
        null as refund_for_contract_termination_from_date,
        is_money_received_at_missing
    from deposits
),


final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['u.contract_id' , 'u.invoice_id', 'u.amount', 'u.hourly_report_id']) }}
            as unique_key,
        u.contract_id,
        u.contract_oid,
        u.invoice_id,
        i.parent_invoice_id,
        u.hourly_report_id,
        u.organization_id,
        u.legal_entity_id,
        -- Strings
        u.organization_name,
        u.legal_entity_name,
        u.type,
        u.status,
        i.parent_invoice_status,
        u.payment_currency,
        u.deposit_currency,
        u.deposit_type,
        -- Numerics
        u.payment_amount,
        u.amount,
        round((u.amount / fx.fx_rate), 2) as invoice_amount_usd,
        u.transaction_type,
        -- Booleans
        iff(u.transaction_type = 'deposit', u.is_money_received_at_missing, null) as is_money_received_at_missing,
        -- Dates
        -- Timestamps
        coalesce(i.paid_at, i.updated_at) as invoice_conversion_date,
        u.transacted_date,
        u.refund_for_contract_termination_from_date
    -- Semi-structured data

    from unioned as u
        left join invoices as i
            on u.invoice_id = i.invoice_id
        left join invoice_conversion as fx
            on
                date_trunc(day, invoice_conversion_date) = fx.conversion_date
                and u.deposit_currency = fx.to_currency
)

select *
from final
