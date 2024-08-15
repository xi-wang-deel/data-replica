-- eor_deposits.sql

{{
  config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "finance",
    tags = ["hourly"],
    enabled = false
  )
}}

with contracts as (
    select
        fc.contract_id,
        case
            when fc.contract_type = 'eor' then 'eor'
            when scs.contract_id is not null then 'shield'
        end as deposit_type
    from
        {{ ref('stg_deel_public__contract') }} as fc
        left join {{ ref('int_eor_contracts') }} as eor
            on fc.contract_id = eor.contract_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as scs
            on fc.contract_id = scs.contract_id
    where
        fc.contract_type = 'eor'
        or scs.contract_id is not null
    group by 1, 2
),

accrual_and_severance_contracts as (
    select distinct
        das.eor_contract_id,
        eor.contract_id,
        das.type
    from
        {{ ref('stg_deel_public_eor__deposit_accruals') }} as das
        inner join {{ ref('int_eor_contracts') }} as eor
            on das.eor_contract_id = eor.eor_contract_id
    where das.type in ('STANDARD', 'SEVERANCE')
),

accrual_deposits_amounts as (
    select
        adc.contract_id as contract_id,
        i.currency as currency,
        i.invoice_id as invoice_id,
        'accrual_deposit' as deposit_name,
        'deposit' as category,
        hr.total_usd as amount_usd,
        hr.total as amount,
        i.issued_at as issued_at,
        i.paid_at as paid_at
    from
        accrual_and_severance_contracts as adc
        left join {{ ref('int_hourly_report') }} as hr
            on
                adc.contract_id = hr.contract_id
                and hr.type = 'deposit'
                and hr.description not ilike '%severance%'
        inner join {{ ref('base_invoices') }} as i
            on hr.invoice_id = i.invoice_id
    where
        adc.type = 'STANDARD'
        and hr.status = 'paid'
),

severance_deposits_amounts as (
    select
        adc.contract_id as contract_id,
        i.currency as currency,
        i.invoice_id as invoice_id,
        'severance_deposits' as deposit_name,
        'deposit' as category,
        hr.total_usd as amount_usd,
        hr.total as amount,
        i.issued_at as issued_at,
        i.paid_at as paid_at

    from accrual_and_severance_contracts as adc
        left join {{ ref('int_hourly_report') }} as hr
            on
                adc.contract_id = hr.contract_id
                and hr.type = 'deposit'
                and hr.description ilike '%severance%'
        inner join {{ ref('base_invoices') }} as i
            on hr.invoice_id = i.invoice_id
    where
        adc.type = 'SEVERANCE'
        and hr.status = 'paid'
),

deposits_public as (
    select
        deposit_id,
        eor_contract_id,
        invoice_id,
        due_date,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced
    from {{ ref('stg_deel_public__deposits') }}
),

standard_deposits_amounts as (
    select
        i.contract_id as contract_id,
        i.currency as currency,
        i.invoice_id as invoice_id,
        'standard_deposits' as deposit_name,
        'deposit' as category,
        i.amount_usd as amount_usd,
        i.amount as amount,
        i.issued_at as issued_at,
        i.paid_at as paid_at
    from
        deposits_public as ds
        inner join {{ ref('base_invoices') }} as i
            on
                ds.invoice_id = i.invoice_id
                and i.type = 'EOR_DEPOSIT'
                and i.status = 'paid'
    where
        ds.eor_contract_id not in (select adc.eor_contract_id from accrual_and_severance_contracts as adc where adc.type = 'STANDARD')
),

expected_standard_deposits as (
    select
        i.contract_id as contract_id,
        i.currency as currency,
        i.invoice_id as invoice_id,
        'expected_standard_deposits' as deposit_name,
        'expected deposit' as category,
        i.amount_usd as amount_usd,
        i.amount as amount,
        i.issued_at as issued_at,
        null as paid_at
    from
        deposits_public as ds
        inner join {{ ref('base_invoices') }} as i
            on
                ds.invoice_id = i.invoice_id
                and i.type = 'EOR_DEPOSIT'
                and i.status in ('pending', 'open', 'processing')
    where ds.eor_contract_id not in (select adc.eor_contract_id from accrual_and_severance_contracts as adc where adc.type = 'STANDARD')
),

eor_deposit_refunds as (
    select
        deposit_refund_id,
        eor_contract_id,
        refund_invoice_id,
        client_method_id,
        amount,
        total,
        is_refunded_off_platform,
        confirmed_at,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from
        {{ ref('stg_deel_public__eor_deposit_refunds') }}
),

standard_deposit_refunds as (
    select
        child.contract_id,
        case when child.invoice_id is null then i.currency else child.currency end as currency,
        coalesce(child.invoice_id, i.invoice_id) as invoice_id,
        'standard_deposit_refunds' as deposit_name,
        'refund' as category,
        case when child.invoice_id is null then i.amount_usd else child.amount_usd end as amount_usd,
        case when child.invoice_id is null then i.amount else child.amount end as amount,
        case when child.invoice_id is null then i.issued_at else child.issued_at end as issued_at,
        case when child.invoice_id is null then i.paid_at else child.paid_at end as paid_at
    from
        eor_deposit_refunds as dr
        inner join {{ ref('base_invoices') }} as i
            on dr.refund_invoice_id = i.invoice_id and i.status = 'paid'
        left join {{ ref('base_invoices') }} as child
            on i.invoice_id = child.parent_invoice_id
        left join {{ ref('int_hourly_report') }} as hr
            on child.invoice_id = hr.invoice_id and hr.type = 'deposit_refund'
    where
        hr.type = 'deposit_refund'
        or child.invoice_id is null
),

accrual_and_severance_deposit_refunds as (
    select
        child.contract_id as contract_id,
        child.currency as currency,
        child.invoice_id as invoice_id,
        'accrual_and_severance_deposit_refunds' as deposit_name,
        'refund' as category,
        child.amount_usd as amount_usd,
        child.amount as amount,
        child.issued_at as issued_at,
        child.paid_at as paid_at
    from
        eor_deposit_refunds as dr
        inner join {{ ref('base_invoices') }} as i
            on dr.refund_invoice_id = i.invoice_id and i.status = 'paid'
        left join {{ ref('base_invoices') }} as child
            on i.invoice_id = child.parent_invoice_id
        inner join {{ ref('int_hourly_report') }} as hr
            on child.invoice_id = hr.invoice_id and hr.type = 'refund'
    where hr.type = 'refund'
),

shield_deposits as (
    select
        child_invoices.contract_id as contract_id,
        child_invoices.currency as currency,
        child_invoices.invoice_id as invoice_id,
        'shield_deposits' as deposit_name,
        'deposit' as category,
        child_invoices.amount_usd as amount_usd,
        child_invoices.amount as amount,
        child_invoices.issued_at as issued_at,
        child_invoices.paid_at as paid_at
    from
        {{ ref('base_invoices') }} as child_invoices
        inner join {{ ref('base_invoices') }} as parent_invoices
            on child_invoices.parent_invoice_id = parent_invoices.invoice_id
        left join {{ ref('base_invoices') }} as shield_msa_invoices
            on parent_invoices.shield_msa_invoice_id = shield_msa_invoices.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as fact_contracts
            on child_invoices.contract_id = fact_contracts.contract_id
        left join {{ ref('stg_deel_public__shield_deposit_refunds') }} as shield_deposit_refunds
            on fact_contracts.contract_id = shield_deposit_refunds.contract_id
    where
        child_invoices.type = 'SHIELD_DEPOSIT'
        and child_invoices.is_parent_invoice = false
        and parent_invoices.is_parent_invoice = true
        and shield_msa_invoices.invoice_id is not null
        and (
            (shield_msa_invoices.status = 'paid' and child_invoices.status = 'paid')
            or (shield_msa_invoices.status = 'refunded' and child_invoices.status = 'failed')
            or (shield_msa_invoices.status = 'paid' and child_invoices.status = 'refunded')
            or (shield_deposit_refunds.shield_deposit_refund_id is not null and shield_deposit_refunds.refunded_off_platform = true)
        )
),

shield_deposit_refunds as (
    select
        child_invoices.contract_id,
        child_invoices.currency as currency,
        child_invoices.invoice_id as invoice_id,
        'shield_deposit_refunds' as deposit_name,
        'refund' as category,
        child_invoices.amount_usd * -1 as amount_usd,
        child_invoices.amount * -1 as amount,
        child_invoices.issued_at as issued_at,
        child_invoices.updated_at as paid_at
    from
        {{ ref('base_invoices') }} as child_invoices
        inner join {{ ref('base_invoices') }} as parent_invoices
            on child_invoices.parent_invoice_id = parent_invoices.invoice_id
        left join {{ ref('base_invoices') }} as shield_msa_invoices
            on parent_invoices.shield_msa_invoice_id = shield_msa_invoices.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as fact_contracts
            on child_invoices.contract_id = fact_contracts.contract_id
        left join {{ ref('stg_deel_public__shield_deposit_refunds') }} as shield_deposit_refunds
            on fact_contracts.contract_id = shield_deposit_refunds.contract_id
    where
        child_invoices.type = 'SHIELD_DEPOSIT'
        and child_invoices.is_parent_invoice = false
        and parent_invoices.is_parent_invoice = true
        and shield_msa_invoices.invoice_id is not null
        and (
            (shield_msa_invoices.status = 'refunded' and child_invoices.status = 'failed')
            or (shield_msa_invoices.status = 'paid' and child_invoices.status = 'refunded')
            or (shield_deposit_refunds.shield_deposit_refund_id is not null and shield_deposit_refunds.refunded_off_platform = true)
        )
),

agg_table as (
    select *
    from severance_deposits_amounts

    union all

    select *
    from accrual_deposits_amounts

    union all

    select *
    from standard_deposits_amounts

    union all

    select *
    from expected_standard_deposits

    union all

    select *
    from standard_deposit_refunds

    union all

    select *
    from accrual_and_severance_deposit_refunds

    union all

    select *
    from shield_deposits

    union all

    select *
    from shield_deposit_refunds
),

is_paired_tms_transaction_table as (
    select
        i.invoice_id,
        max(p.is_paired_tms_transaction) as is_paired_tms_transaction
    from
        {{ ref('fintech__margin_payin') }} as p
        left join {{ ref('fact_invoices') }} as i
            on p.invoice_id = i.parent_invoice_id
    group by 1
),

final as (
    select
        -- IDs
        ag.contract_id,
        ag.invoice_id,
        fi.transaction_id,
        fi.parent_invoice_id,
        -- Strings
        ag.currency,
        ag.deposit_name,
        ag.category,
        c.deposit_type,
        -- Numerics
        ag.amount_usd,
        ag.amount,
        -- Booleans
        coalesce(tms.is_paired_tms_transaction, false) as is_paired_tms_transaction,
        -- Dates
        -- Timestamps
        ag.issued_at,
        ag.paid_at
        -- Semi-structured data
    from
        agg_table as ag
        left join is_paired_tms_transaction_table as tms
            on ag.invoice_id = tms.invoice_id
        left join contracts as c
            on ag.contract_id = c.contract_id
        left join {{ ref('fact_invoices') }} as fi
            on ag.invoice_id = fi.invoice_id
    where ag.contract_id is not null
)

select *
from final
