-- int_shield_deposit_liabilities

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with
invoices as (
    select
        child.contract_id,
        child.currency,
        child.invoice_id,
        child.amount,
        child.issued_at,
        child.updated_at,
        child.paid_at,
        child.root_invoice_id as parent_invoice_id,
        child.is_parent_invoice,
        child.type,
        child.status,
        child.payment_amount,
        parent.status as parent_invoice_status,
        child.payment_currency,
        child.payment_processed_at,
        child.money_received_at
    from {{ ref('stg_deel_public__invoice') }} as child
        left join {{ ref('stg_deel_public__invoice') }} as parent
            on child.root_invoice_id = parent.invoice_id
),

contracts as (
    select
        contract_id,
        contract_oid,
        team_id,
        contract_type
    from {{ ref('stg_deel_public__contract') }}
),

hourly_reports as (
    select
        hourly_report_id,
        invoice_id,
        shield_source_invoice_id,
        type
    from {{ ref('stg_deel_public__hourly_report') }}
),

teams as (
    select
        team_id,
        organization_id
    from {{ ref('stg_deel_public__teams') }}
),

organizations as (
    select
        organization_id,
        name
    from {{ ref('stg_deel_public__organizations') }}
),

legal_entities as (
    select
        legal_entity_id,
        name
    from {{ ref('stg_deel_public__legal_entities') }}
),

shield_deposits as (
    -- since we are using MSA invoices as the base, there are cases where a shielded invoice is connected
    -- to 1 or more MSA invoices (e.g. 1 MSA invoice cancelled and 1 MSA invoice paid, etc). Thus, we use
    -- distinct shielded invoices
    select distinct
        shield_i.contract_id,
        shield_i.currency as deposit_currency,
        shield_i.invoice_id,
        'shield_deposits' as deposit_name,
        'deposit' as category,
        shield_i.amount as amount,
        shield_i.issued_at,
        shield_i.paid_at as transacted_at,
        shield_i.money_received_at is null as is_money_received_at_missing,
        shield_c.contract_oid,
        shield_i.payment_amount,
        shield_i.payment_currency,
        le.legal_entity_id,
        le.name as legal_entity_name,
        teams.organization_id,
        o.name as organization_name
    from
        invoices as msa_i
        inner join contracts as msa_c
            on msa_i.contract_id = msa_c.contract_id
        left join hourly_reports as msa_hr
            on msa_i.invoice_id = msa_hr.invoice_id
        left join invoices as shield_i
            on msa_hr.shield_source_invoice_id = shield_i.invoice_id
        left join contracts as shield_c
            on shield_i.contract_id = shield_c.contract_id
        left join {{ ref('stg_deel_public__shield_deposit_refunds') }} as shield_deposit_refunds
            on shield_c.contract_id = shield_deposit_refunds.contract_id
        inner join teams as teams
            on shield_c.team_id = teams.team_id
        inner join organizations as o
            on teams.organization_id = o.organization_id
        inner join {{ ref('stg_deel_public__shield_contracts') }} as sadc
            on shield_c.contract_id = sadc.contract_id
        inner join {{ ref('stg_deel_public__shield_agreements') }} as sad
            on sadc.shield_agreement_datum_id = sad.shield_agreement_id
        inner join legal_entities as le
            on sad.client_legal_entity_id = le.legal_entity_id
    where
        msa_c.contract_type = 'shield_msa'
        and msa_hr.type = 'deposit'
        and shield_i.type = 'SHIELD_DEPOSIT'
        and shield_i.is_parent_invoice = false
        and msa_i.invoice_id is not null
        -- filter logic given by engineer on Shield team
        and (
            -- deposit is just paid and not refunded
            -- when msa invoice status is paid use payment_processed_at as an extra layer of security to ensure payment was made
            (msa_i.status = 'paid' and msa_i.payment_processed_at is not null and shield_i.status = 'paid')
            -- logic to check for manual refunds
            -- when msa invoice status is paid use payment_processed_at as an extra layer of security to ensure payment was made
            or (msa_i.status = 'refunded' and shield_i.status = 'failed')
            or (msa_i.status = 'paid' and msa_i.payment_processed_at is not null and shield_i.status = 'refunded')
            or (msa_i.status = 'refunded' and shield_i.status = 'paid')
            or (msa_i.status = 'failed' and shield_i.status = 'refunded')
            or (msa_i.status = 'refunded' and shield_i.status = 'refunded')
            -- logic to check for refunded on/off platform
            or (
                shield_deposit_refunds.shield_deposit_refund_id is not null and (
                    -- refunded off platform
                    shield_deposit_refunds.refunded_off_platform = true
                    -- refunded on platform
                    or (
                        shield_deposit_refunds.refunded_off_platform = false
                        and shield_deposit_refunds.refund_status = 'PAID'
                    )
                )
            )
        )

),

shield_deposit_refunds as (
    -- since we are using MSA invoices as the base, there are cases where a shielded invoice is connected
    -- to 1 or more MSA invoices (e.g. 1 MSA invoice cancelled and 1 MSA invoice paid, etc). Thus, we use
    -- distinct shielded invoices
    select distinct
        shield_i.contract_id,
        case
            when shield_deposit_refunds.shield_deposit_refund_id is not null then shield_deposit_refunds.currency
            else shield_i.currency
        end as deposit_currency,
        shield_i.invoice_id as invoice_id,
        'shield_deposit_refunds' as deposit_name,
        'refund' as category,
        -- for refunded amount, use shield_deposit_refunds.total when available
        -- total is positive when is_refunded_off_platform = true and negative when is_refunded_on_platform = true
        -- Therefore, we take the absolute value and multiple by -1 since we want refunds to all be negative in this model
        case
            when shield_deposit_refunds.shield_deposit_refund_id is not null then abs(shield_deposit_refunds.total) * -1.0
            else shield_i.amount * -1.0
        end as amount,
        shield_i.issued_at as issued_at,
        shield_i.updated_at as transacted_at,
        shield_c.contract_oid,
        shield_i.payment_amount,
        shield_i.payment_currency,
        le.legal_entity_id,
        le.name as legal_entity_name,
        teams.organization_id,
        o.name as organization_name,
        drct.refund_for_contract_termination_from_date
    from
        invoices as msa_i
        inner join contracts as msa_c
            on msa_i.contract_id = msa_c.contract_id
        left join hourly_reports as msa_hr
            on msa_i.invoice_id = msa_hr.invoice_id
        left join invoices as shield_i
            on msa_hr.shield_source_invoice_id = shield_i.invoice_id
        left join contracts as shield_c
            on shield_i.contract_id = shield_c.contract_id
        left join {{ ref('stg_deel_public__shield_deposit_refunds') }} as shield_deposit_refunds
            on shield_c.contract_id = shield_deposit_refunds.contract_id
        inner join teams as teams
            on shield_c.team_id = teams.team_id
        inner join organizations as o
            on teams.organization_id = o.organization_id
        inner join {{ ref('stg_deel_public__shield_contracts') }} as sadc
            on shield_c.contract_id = sadc.contract_id
        inner join {{ ref('stg_deel_public__shield_agreements') }} as sad
            on sadc.shield_agreement_datum_id = sad.shield_agreement_id
        inner join legal_entities as le
            on sad.client_legal_entity_id = le.legal_entity_id
        left join {{ ref('int_deposit_refunds_contract_termination') }} as drct
            on
                shield_c.contract_id = drct.contract_id
    where
        msa_c.contract_type = 'shield_msa'
        and msa_hr.type = 'deposit'
        and shield_i.type = 'SHIELD_DEPOSIT'
        and shield_i.is_parent_invoice = false
        and msa_i.invoice_id is not null
        -- filter logic given by engineer on Shield team
        and (
            -- logic to check for manual refunds
            -- when msa invoice status is paid use payment_processed_at as an extra layer of security to ensure payment was made
            (msa_i.status = 'refunded' and shield_i.status = 'failed')
            or (msa_i.status = 'paid' and msa_i.payment_processed_at is not null and shield_i.status = 'refunded')
            or (msa_i.status = 'refunded' and shield_i.status = 'paid')
            or (msa_i.status = 'failed' and shield_i.status = 'refunded')
            or (msa_i.status = 'refunded' and shield_i.status = 'refunded')
            -- logic to check for refunded on/off platform
            or (
                shield_deposit_refunds.shield_deposit_refund_id is not null and (
                    -- refunded off platform
                    shield_deposit_refunds.refunded_off_platform = true
                    -- refunded on platform
                    or (
                        shield_deposit_refunds.refunded_off_platform = false
                        and shield_deposit_refunds.refund_status = 'PAID'
                    )
                )
            )
        )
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
        sd.contract_id,
        sd.contract_oid,
        sd.invoice_id,
        sd.legal_entity_id,
        sd.organization_id,
        sd.legal_entity_name,
        sd.organization_name,
        'shield' as type,
        sd.payment_amount,
        sd.payment_currency,
        sd.deposit_currency,
        sd.amount,
        sd.transacted_at,
        null as refund_for_contract_termination_from_date,
        'standard' as deposit_type,
        sd.is_money_received_at_missing
    from shield_deposits as sd

    union all

    select
        sdr.contract_id,
        sdr.contract_oid,
        sdr.invoice_id,
        sdr.legal_entity_id,
        sdr.organization_id,
        sdr.legal_entity_name,
        sdr.organization_name,
        'shield' as type,
        sdr.payment_amount,
        sdr.payment_currency,
        sdr.deposit_currency,
        sdr.amount,
        sdr.transacted_at,
        sdr.refund_for_contract_termination_from_date,
        null as deposit_type,
        null as is_money_received_at_missing
    from shield_deposit_refunds as sdr

),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['u.contract_id' , 'u.invoice_id','u.amount', 'u.deposit_type']) }}
            as unique_key,
        u.contract_id,
        u.contract_oid,
        u.invoice_id,
        i.parent_invoice_id,
        u.legal_entity_id,
        u.organization_id,
        -- Strings
        u.legal_entity_name,
        u.organization_name,
        'shield' as type,
        i.status,
        i.parent_invoice_status,
        u.payment_currency,
        u.deposit_currency,
        u.deposit_type,
        -- Numerics
        u.payment_amount,
        u.amount,
        round((u.amount / fx.fx_rate), 2) as invoice_amount_usd,
        iff(u.amount > 0, 'deposit', 'refund') as transaction_type,
        -- Booleans
        u.is_money_received_at_missing,
        -- Dates
        coalesce(i.paid_at, i.updated_at) as invoice_conversion_date,
        to_date(u.transacted_at) as transacted_date,
        u.refund_for_contract_termination_from_date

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
