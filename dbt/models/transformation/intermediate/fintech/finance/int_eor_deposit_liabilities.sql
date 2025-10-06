-- int_eor_deposit_liabilities

{{
  config(
    materialized = 'table',
    schema = 'fintech',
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

    union distinct

    select
        contract_id,
        contract_oid,
        team_id,
        client_legal_entity_id,
        currency
    from {{ ref('stg_deel_public__deleted_contracts') }}
    where contract_type = 'eor'
),

contracts_joined as (
    select
        c.contract_id,
        c.contract_oid,
        c.team_id,
        c.client_legal_entity_id,
        c.currency,
        teams.organization_id,
        o.name as organization_name,
        le.legal_entity_id,
        le.name as legal_entity_name,
        ec.eor_contract_id,
        ec.refunded_off_platform_at as contract_refunded_off_platform_at,
        drct.refund_for_contract_termination_from_date
    from contracts as c
        inner join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        inner join {{ ref('stg_deel_public_eor__eors') }} as eors
            on
                ec.eor_id = eors.eor_id
                and eors.is_deel_or_affiliate = true
        left join {{ ref('stg_deel_public__organizations') }} as o
            on teams.organization_id = o.organization_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on
                teams.organization_id = le.organization_id
                and c.client_legal_entity_id = le.legal_entity_id
        left join {{ ref('int_deposit_refunds_contract_termination') }} as drct
            on
                c.contract_id = drct.contract_id
),

invoices as (
    select
        child.invoice_id,
        child.root_invoice_id,
        child.contract_id,
        child.refund_for,
        child.transaction_id,
        child.amount,
        child.payment_amount,
        child.status,
        parent.status as parent_invoice_status,
        child.currency,
        child.payment_currency,
        child.issued_at,
        child.money_received_at,
        child.paid_at,
        child.updated_at
    from {{ ref('stg_deel_public__invoice') }} as child
        left join {{ ref('stg_deel_public__invoice') }} as parent
            on child.root_invoice_id = parent.invoice_id
),

deposit_hourly_report as (
    select
        hr.contract_id,
        hr.invoice_id,
        -- determine if line item for given contract and invoice is standard or severance deposit line item
        case
            when
                -- standard accrual deposit
                (hr.type = 'deposit' and hr.deposit_accrual_type = 'STANDARD') then 'standard_accrual'
            when
                -- standard accrual deposit
                (hr.type = 'deposit' and hr.deposit_accrual_type = 'SEVERANCE') then 'severance_accrual'
            when
                -- standard one-off/amendment deposit
                (hr.type = 'deposit' and hr.deposit_id is not null)
                -- standard deposit
                or (hr.type != 'deposit' and hr.deposit_id is not null) then 'standard'
            when hr.type = 'deposit' and hr.deposit_accrual_type = 'SEVERANCE' then 'severance'

            -- there are cases where we accidentally refunded deposit twice. We have the double refunds in our model, but the below logic adds the additional invoices we sent to recoup the double refund
            when
                (hr.description ilike '%double deposit refund%')
                or (hr.description ilike '%duplicated deposit refund%')
                or (hr.description ilike '%duplicate deposit refund%')
                or (hr.description ilike '%double deposit - reconciliation%')
                or (hr.description ilike '%deposit refunded twice%')
                then 'double_refund_repayment'

        end as deposit_type,

        coalesce(sum(hr.total), 0) as deposit_paid
    from {{ ref('stg_deel_public__hourly_report') }} as hr
        inner join contracts_joined as cj
            on hr.contract_id = cj.contract_id
    where (
        hr.type = 'deposit'
        or hr.deposit_id is not null
        -- below includes specific double refund invoices we sent to recoup money
        or hr.description ilike '%double deposit refund%'
        or hr.description ilike '%duplicated deposit refund%'
        or hr.description ilike '%duplicate deposit refund%'
        or hr.description ilike '%double deposit - reconciliation%'
        or hr.description ilike '%deposit refunded twice%'
    )
    and hr.deleted_at is null
    and hr.status in ('paid', 'approved', 'processing')

    group by all
),


-- defined as: flagged as refunded off platform at some time at the contract level,
-- or there is at least 1 deposit refund marked as refunded off platform connected to the contract
contracts_refunded_off_platform as (
    select distinct c.contract_id
    from contracts_joined as c
        left join {{ ref('stg_deel_public__eor_deposit_refunds') }} as edr
            on c.eor_contract_id = edr.eor_contract_id
    where
        edr.is_refunded_off_platform = true
        or c.contract_refunded_off_platform_at is not null
),

deposit_paid as (
    select
        cj.contract_oid,
        cj.contract_id,
        coalesce(i.currency, cj.currency) as currency,
        dhr.deposit_paid,  --hourly report line item amount
        i.invoice_id,
        i.issued_at as invoice_issue_date,
        i.money_received_at as invoice_money_received_at,
        i.payment_amount as deposit_payment_amount,
        i.amount,
        i.payment_currency,
        i.transaction_id,
        cj.organization_id,
        cj.organization_name,
        cj.legal_entity_id,
        cj.legal_entity_name,
        crop.contract_id is not null as is_contract_refunded_off_platform,
        i.money_received_at is null as is_money_received_at_missing,
        dhr.deposit_type
    from contracts_joined as cj
        left join contracts_refunded_off_platform as crop
            on cj.contract_id = crop.contract_id
        inner join deposit_hourly_report as dhr
            on cj.contract_id = dhr.contract_id
        inner join invoices as i
            on
                dhr.invoice_id = i.invoice_id
                -- some refund processes can change the status of the deposit invoice to "refunded"
                and i.status in ('paid', 'refunded', 'pending', 'processing', 'credited')
    group by all
),

deposit_refund as (
    select
        cj.contract_oid,
        cj.contract_id,
        cn.invoice_id as credit_note_invoice_id,
        coalesce(cn.currency, cj.currency) as currency,
        cn.payment_amount as refund_payment_amount,
        cn.amount as credit_note_amount,
        cn.issued_at as credit_note_issue_date,
        cn.money_received_at,
        cn.payment_currency,
        cn.amount,
        cj.organization_id,
        cj.organization_name,
        cj.legal_entity_id,
        cj.legal_entity_name,
        cj.refund_for_contract_termination_from_date,
        crop.contract_id is not null as is_contract_refunded_off_platform
    from contracts_joined as cj
        left join contracts_refunded_off_platform as crop
            on cj.contract_id = crop.contract_id
        inner join {{ ref('stg_deel_public__eor_deposit_refunds') }} as edr
            on
                cj.eor_contract_id = edr.eor_contract_id
                and edr.deleted_at is null
        inner join invoices as ri
            on edr.refund_invoice_id = ri.root_invoice_id
        -- there are scenarios where a credit note is not connected via a parent refund statement to eor_deposit_refunds
        -- therefore, we join back onto the refunds on refund_for to get any credit notes that were missed for refunding
        -- a given deposit invoice
        inner join invoices as cn
            on
                ri.refund_for = cn.refund_for
                and cj.contract_id = cn.contract_id
    group by all

),

-- credit notes attached to paid deposits that are not part of deposit_refund CTE
missed_deposit_paid_refund as (
    select
        cj.contract_oid,
        cj.contract_id,
        cn.invoice_id as credit_note_invoice_id,
        coalesce(cn.currency, cj.currency) as currency,
        cn.amount as credit_note_amount,
        cn.issued_at as credit_note_issue_date,
        cn.money_received_at,
        cn.payment_currency,
        cn.payment_amount as refund_payment_amount,
        cn.amount,
        cj.organization_id,
        cj.organization_name,
        cj.legal_entity_id,
        cj.legal_entity_name,
        cj.refund_for_contract_termination_from_date,
        d.is_contract_refunded_off_platform
    from contracts_joined as cj
        inner join deposit_paid as d
            on cj.contract_id = d.contract_id
        inner join invoices as cn
            on
                d.invoice_id = cn.refund_for
                and d.contract_id = cn.contract_id
                -- filter for credit notes that we are confident have been applied
                and cn.status in ('paid', 'processed', 'pending')
        inner join {{ ref('stg_deel_public__hourly_report') }} as hr
            on
                cn.invoice_id = hr.invoice_id
                -- strict filtering for credit notes with only 1 deposit refund line item
                and cn.amount = hr.total
                and hr.type = 'deposit_refund'
        left join deposit_refund as r
            on cn.invoice_id = r.credit_note_invoice_id
    -- filter row credit notes we don't already have
    where r.credit_note_invoice_id is null
    group by all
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
        contract_oid,
        contract_id,
        invoice_id,
        currency,
        deposit_payment_amount as payment_amount,
        deposit_paid as amount,
        date_trunc(day, to_date(invoice_money_received_at)) as transacted_date,
        null as refund_for_contract_termination_from_date,
        payment_currency,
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
        refund_payment_amount as payment_amount,
        credit_note_amount as amount,
        date_trunc(day, to_date(credit_note_issue_date)) as transacted_date,
        refund_for_contract_termination_from_date,
        payment_currency,
        organization_id,
        organization_name,
        legal_entity_id,
        legal_entity_name,
        is_contract_refunded_off_platform,
        null as is_money_received_at_missing,
        'refund' as transaction_type,
        null as deposit_type
    from deposit_refund

    union all

    select
        contract_oid,
        contract_id,
        credit_note_invoice_id as invoice_id,
        currency,
        refund_payment_amount as payment_amount,
        credit_note_amount as amount,
        date_trunc(day, to_date(credit_note_issue_date)) as transacted_date,
        refund_for_contract_termination_from_date,
        payment_currency,
        organization_id,
        organization_name,
        legal_entity_id,
        legal_entity_name,
        is_contract_refunded_off_platform,
        null as is_money_received_at_missing,
        'refund' as transaction_type,
        null as deposit_type
    from missed_deposit_paid_refund
),

final as (
    select
        -- ids
        {{ dbt_utils.generate_surrogate_key(['u.contract_id' , 'u.invoice_id','u.amount', 'u.deposit_type']) }}
            as unique_key,
        u.contract_id,
        u.contract_oid,
        u.invoice_id,
        i.root_invoice_id as parent_invoice_id,
        u.organization_id,
        u.legal_entity_id,

        -- strings
        u.organization_name,
        u.legal_entity_name,
        'eor' as type,
        u.payment_currency,
        u.currency as deposit_currency,
        u.transaction_type,
        u.deposit_type,
        i.status,
        i.parent_invoice_status,
        -- numerics
        u.payment_amount,
        u.amount,
        round((u.amount / fx.fx_rate), 2) as invoice_amount_usd,
        -- booleans
        u.is_contract_refunded_off_platform,
        u.is_money_received_at_missing,
        -- dates
        i.issued_at,
        coalesce(i.paid_at, i.updated_at) as invoice_conversion_date,
        date_trunc(day, to_date(u.transacted_date)) as transacted_date,
        u.refund_for_contract_termination_from_date

    from unioned as u
        left join invoices as i
            on u.invoice_id = i.invoice_id
        left join invoice_conversion as fx
            on
                date_trunc(day, invoice_conversion_date) = fx.conversion_date
                and deposit_currency = fx.to_currency
)

select *
from final
