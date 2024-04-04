-- int_eor_deposit_liabilities

{{
  config(
    materialized = 'table',
    schema = 'finance',
    tags = ['hourly']
  )
}}

with contracts as (
    select
        contract_id,
        contract_oid,
        team_id,
        client_legal_entity_id,
        currency
    from {{ ref('stg_deel_public__contract') }}
    where contract_type = 'eor'
),

invoices as (
    select
        invoice_id,
        root_invoice_id,
        contract_id,
        refund_for,
        transaction_id,
        amount,
        payment_amount,
        status,
        currency,
        payment_currency,
        issued_at,
        money_received_at
    from {{ ref('stg_deel_public__invoice') }}
),

deposit_hourly_report as (
    select
        hr.contract_id,
        hr.invoice_id,
        -- determine if line item for given contract and invoice is standard or severance deposit line item
        case
            when
                -- standard accrual deposit
                (hr.type = 'deposit' and hr.deposit_accrual_type = 'STANDARD')
                -- standard one-off/amendment deposit
                or (hr.type = 'deposit' and hr.deposit_id is not null)
                -- standard deposit
                or (hr.type != 'deposit' and hr.deposit_id is not null) then 'standard'
            when hr.type = 'deposit' and hr.deposit_accrual_type = 'SEVERANCE' then 'severance'
        end as deposit_type,
        coalesce(sum(hr.total), 0) as deposit_paid
    from {{ ref('stg_deel_public__hourly_report') }} as hr
        inner join contracts as c
            on hr.contract_id = c.contract_id
    where
        (hr.type = 'deposit' or hr.deposit_id is not null)
        and hr.deleted_at is null
        and hr.status = 'paid'
    group by all
),

contracts_with_refunds_refunded_off_platform as (
    select distinct eor_contract_id
    from {{ ref('stg_deel_public__eor_deposit_refunds') }}
    where is_refunded_off_platform = true
),

deposit_paid as (
    select
        c.contract_oid,
        c.contract_id,
        coalesce(i.currency, c.currency) as currency,
        dhr.deposit_paid,
        i.invoice_id,
        i.issued_at as invoice_issue_date,
        i.money_received_at as invoice_money_received_at,
        i.payment_amount as deposit_payment_amount,
        i.payment_currency,
        i.transaction_id,
        teams.organization_id,
        o.name as organization_name,
        le.legal_entity_id,
        le.name as legal_entity_name,
        ec.refunded_off_platform_at is not null or cwrrop.eor_contract_id is not null as is_contract_refunded_off_platform,
        i.money_received_at is null as is_money_received_at_missing,
        dhr.deposit_type
    from contracts as c
        inner join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        inner join {{ ref('stg_deel_public_eor__eors') }} as eors
            on
                ec.eor_id = eors.eor_id
                and (eors.is_affiliate = true or eors.is_deel = true)
        left join contracts_with_refunds_refunded_off_platform as cwrrop
            on ec.eor_contract_id = cwrrop.eor_contract_id
        inner join deposit_hourly_report as dhr
            on c.contract_id = dhr.contract_id
        inner join invoices as i
            on
                dhr.invoice_id = i.invoice_id
                -- some refund processes can change the status of the deposit invoice to "refunded"
                and i.status in ('paid', 'refunded')
        left join {{ ref('stg_deel_public__organizations') }} as o
            on teams.organization_id = o.organization_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on
                teams.organization_id = le.organization_id
                and c.client_legal_entity_id = le.legal_entity_id
    group by all
),

deposit_refund as (
    select
        c.contract_oid,
        c.contract_id,
        cn.invoice_id as credit_note_invoice_id,
        coalesce(cn.currency, c.currency) as currency,
        cn.amount as credit_note_amount,
        cn.issued_at as credit_note_issue_date,
        cn.money_received_at,
        cn.payment_currency,
        cn.payment_amount as refund_payment_amount,
        teams.organization_id,
        o.name as organization_name,
        le.legal_entity_id,
        le.name as legal_entity_name,
        ec.refunded_off_platform_at is not null or cwrrop.eor_contract_id is not null as is_contract_refunded_off_platform
    from contracts as c
        inner join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        inner join {{ ref('stg_deel_public_eor__eors') }} as eors
            on
                ec.eor_id = eors.eor_id
                and (eors.is_affiliate = true or eors.is_deel = true)
        left join contracts_with_refunds_refunded_off_platform as cwrrop
            on ec.eor_contract_id = cwrrop.eor_contract_id
        inner join {{ ref('stg_deel_public__eor_deposit_refunds') }} as edr
            on
                ec.eor_contract_id = edr.eor_contract_id
                and edr.deleted_at is null
        inner join invoices as ri
            on edr.refund_invoice_id = ri.root_invoice_id
        -- there are scenarios where a credit note is not connected via a parent refund statement to eor_deposit_refunds
        -- therefore, we join back onto the refunds on refund_for to get any credit notes that were missed for refunding
        -- a given deposit invoice
        inner join invoices as cn
            on
                ri.refund_for = cn.refund_for
                and c.contract_id = cn.contract_id
        left join {{ ref('stg_deel_public__organizations') }} as o
            on teams.organization_id = o.organization_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on
                teams.organization_id = le.organization_id
                and c.client_legal_entity_id = le.legal_entity_id
    group by all

),

unioned as (
    select
        contract_oid,
        contract_id,
        invoice_id,
        currency,
        deposit_paid as invoice_amount,
        date_trunc(day, to_date(invoice_money_received_at)) as transacted_date,
        payment_currency,
        deposit_payment_amount as payment_amount,
        organization_id,
        organization_name,
        legal_entity_id,
        legal_entity_name,
        is_contract_refunded_off_platform,
        is_money_received_at_missing,
        'deposit' as transaction_type,
        deposit_type
    from deposit_paid

    union all

    select
        contract_oid,
        contract_id,
        credit_note_invoice_id as invoice_id,
        currency,
        credit_note_amount as invoice_amount,
        date_trunc(day, to_date(credit_note_issue_date)) as transacted_date,
        payment_currency,
        refund_payment_amount as payment_amount,
        organization_id,
        organization_name,
        legal_entity_id,
        legal_entity_name,
        is_contract_refunded_off_platform,
        null as is_money_received_at_missing,
        'refund' as transaction_type,
        null as deposit_type
    from deposit_refund
),

final as (
    select
        -- ids
        {{ dbt_utils.generate_surrogate_key(['contract_id' , 'invoice_id','invoice_amount', 'deposit_type']) }}
            as unique_key,
        contract_id,
        contract_oid,
        invoice_id,
        organization_id,
        legal_entity_id,

        -- strings
        organization_name,
        legal_entity_name,
        'eor' as type,
        payment_currency,
        currency as deposit_currency,
        transaction_type,
        deposit_type,

        -- numerics
        payment_amount,
        invoice_amount,

        -- booleans
        is_contract_refunded_off_platform,
        is_money_received_at_missing,

        -- dates
        date_trunc(day, to_date(transacted_date)) as transacted_date

    from unioned
)

select *
from final
