-- int_deposits

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_hourly_report as (
    select *
    from {{ ref('int_hourly_report') }}
),

int_child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

int_credit_notes as (
    select *
    from {{ ref('int_credit_notes') }}
),

int_fintech_child_invoices_shield as (
    select *
    from {{ ref('int_fintech_child_invoices_shield') }}
),

stg_deel_public__eor_deposit_refunds as (
    select *
    from {{ ref('stg_deel_public__eor_deposit_refunds') }}
),

stg_deel_public__hourly_report as (
    select *
    from {{ ref('stg_deel_public__hourly_report') }}
),

stg_deel_public__eor_contracts as (
    select *
    from {{ ref('stg_deel_public__eor_contracts') }}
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

child_and_credit_notes_invoices as ( --noqa
    {{ dbt_utils.union_relations([ref('int_child_invoices'), ref('int_credit_notes')]) }} --noqa
), --noqa

int_finance_contracts as (
    select *
    from {{ ref('int_finance_contracts') }}
),

int_refund_statements as (
    select *
    from {{ ref('int_refund_statements') }}
),

int_deposit_refunds_contract_termination as (
    select
        contract_id,
        refund_for_contract_termination_from_date
    from {{ ref('int_deposit_refunds_contract_termination') }}
),

int_client_balance_transactions as (
    select distinct adjusted_item_id as invoice_id
    from {{ ref('int_client_balance_transactions') }}
    where
        cancelled_at is null
        and available_at is not null
        and adjusted_type in ('REFUND', 'DEPOSIT_REFUND', 'MANUAL_ADJUSTMENT', 'OVERPAYMENT', 'PAYMENT', 'EOR_FUNDING_PAY_OUT')
),

/* DEPOSITS */
deposits_eor__hourly_report as (
    select
        hr.contract_id,
        hr.invoice_id,
        ci.status,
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

        coalesce(sum(ihr.total), 0) as amount,
        coalesce(sum(ihr.total_usd), 0) as amount_usd

    from stg_deel_public__hourly_report as hr
        left join int_child_invoices as ci
            on hr.invoice_id = ci.invoice_id
        left join int_finance_contracts as c
            on ci.contract_id = c.contract_id
        left join int_hourly_report as ihr
            on hr.hourly_report_id = ihr.hourly_report_id
    where
        c.contract_type = 'eor'
        and (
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
        and ci.status in ('paid', 'processing', 'refund', 'pending', 'credited', 'refunded')
    group by all
),

deposits_eor__not_in_hourly_report as ( /* eor deposits in the child model, but not in hourly report */
    select ci.*
    from int_child_invoices as ci
    where
        ci.type in ('EOR_DEPOSIT')
        and ci.status in ('paid', 'processing', 'refund', 'pending', 'credited', 'refunded')
        and not exists (
            select 1
            from deposits_eor__hourly_report as ehr
            where ci.invoice_id = ehr.invoice_id
        )
),

deposits_gp__hourly_report as ( /*GP invoices from hourly report */
    select
        hr.contract_id,
        hr.invoice_id,
        ci.status,
        null as deposit_type,
        coalesce(sum(hr.total), 0) as amount,
        coalesce(sum(hr.total_usd), 0) as amount_usd
    from int_hourly_report as hr
        left join int_child_invoices as ci
            on hr.invoice_id = ci.invoice_id
    where
        hr.type = 'gp_deposit'
        and hr.invoice_id is not null --2 invoices
    group by all
),

deposits_shield__shield_deposit_amount as ( /* shield invoices with deposit lc*/
    select *
    from int_fintech_child_invoices_shield
    where
        abs(total_shield_deposit_lc) > 0
),

deposits_shield__credited_deposits as ( /* shield credited invoices */
    select *
    from int_fintech_child_invoices_shield as i
    where
        description ilike '%deposit invoice for%'
        and type = 'shield_without_parent_invoice_id__credited_without_hr'
        and not exists ( /* this shouldn't happen, but being cautions to avoid errors */
            select 1
            from deposits_shield__shield_deposit_amount as d
            where
                i.invoice_id = d.invoice_id
        )
),

union_deposits as (
    select
        contract_id,
        invoice_id,
        deposit_type,
        status,
        amount,
        amount_usd,
        'eor' as type,
        'deposit' as transaction_type,
        'hourly_report' as data_source,
        '1.1 hourly_report.type is deposits' as data_description
    from deposits_eor__hourly_report

    union all

    select
        contract_id,
        invoice_id,
        null as deposit_type,
        status,
        amount,
        amount_usd,
        'eor' as type,
        'deposit' as transaction_type,
        'child_invoices' as data_source,
        '1.2 child_invoice.type = EOR_DEPOSIT' as data_description
    from deposits_eor__not_in_hourly_report

    union all

    select
        contract_id,
        invoice_id,
        deposit_type,
        status,
        amount,
        amount_usd,
        'gp' as type,
        'deposit' as transaction_type,
        'hourly_report' as data_source,
        '2.1 hourly_report.type = gp_deposit' as data_description
    from deposits_gp__hourly_report

    union all

    select
        contract_id,
        invoice_id,
        null as deposit_type,
        status,
        amount,
        amount_usd,
        'shield' as type,
        'deposit' as transaction_type,
        'int_fintech_child_invoices_shield' as data_source,
        '3.1 int_fintech_child_invoices_shield where total_shield_deposit_lc >0' as data_description
    from deposits_shield__shield_deposit_amount

    union all

    select
        contract_id,
        invoice_id,
        null as deposit_type,
        status,
        amount,
        amount_usd,
        'shield' as type,
        'deposit' as transaction_type,
        'int_fintech_child_invoices_shield' as data_source,
        '3.2 int_fintech_child_invoices_shield, credited where description = deposit invoice for' as data_description
    from deposits_shield__credited_deposits
),

/* REFUNDS */
contracts_refunded_off_platform as ( /* list of contracts that were refunded off platform */
    select
        c.contract_id,
        max(ec.refunded_off_platform_at is not null or edr.is_refunded_off_platform) as is_refunded_off_platform
    from int_finance_contracts as c
        left join stg_deel_public__eor_contracts as ec
            on c.contract_id = ec.contract_id
        left join stg_deel_public__eor_deposit_refunds as edr
            on c.eor_contract_id = edr.eor_contract_id
    where
        ec.refunded_off_platform_at is not null or edr.is_refunded_off_platform
    group by all
),

refunds_eor__standard as ( /* standard eor refunds */
    select
        fc.contract_id,
        cn.refund_for as refund_for_invoice_id,
        cn.invoice_id as credit_note_invoice_id,

        null as deposit_type,
        cn.currency as currency,
        fc.contract_type,
        ud.status as refund_source_deposit_status,

        cn.amount,
        cn.amount_usd

    from stg_deel_public__eor_deposit_refunds as edr
        left join int_finance_contracts as fc
            on edr.eor_contract_id = fc.eor_contract_id
        left join int_credit_notes as ri
            on edr.refund_invoice_id = ri.parent_invoice_id
        -- there are scenarios where a credit note is not connected via a parent refund statement to eor_deposit_refunds
        -- therefore, we join back onto the refunds on refund_for to get any credit notes that were missed for refunding
        -- a given deposit invoice
        left join int_credit_notes as cn
            on
                ri.refund_for = cn.refund_for
                and fc.contract_id = cn.contract_id
        left join union_deposits as ud
            on cn.refund_for = ud.invoice_id

    where
        edr.deleted_at is null
        and cn.invoice_id is not null
    group by all
),

refunds_eor__hourly_report_deposits as ( /*EOR refunds in the hourly report, but not in eor_deposit_refunds*/
    select
        cn.contract_id,
        cn.refund_for as refund_for_invoice_id,
        hr.invoice_id as credit_note_invoice_id,

        null as deposit_type,
        cn.currency as currency,
        c.contract_type,
        ud.status as refund_source_deposit_status,

        sum(hr.total) as amount,
        sum(hr.total_usd) as amount_usd

    from int_hourly_report as hr
        inner join int_credit_notes as cn
            on hr.invoice_id = cn.invoice_id
        left join int_finance_contracts as c
            on cn.contract_id = c.contract_id
        left join union_deposits as ud
            on cn.refund_for = ud.invoice_id
    where
        hr.type = 'deposit_refund'
        and cn.status in ('paid', 'processed', 'pending')
        and c.contract_type = 'eor'
        and not exists (
            select 1
            from refunds_eor__standard as re
            where
                cn.invoice_id = re.credit_note_invoice_id
        )
    group by all
    having sum(hr.total) < 0
),

refunds_gp as (
    select
        c.contract_id,
        cn.refund_for as refund_for_invoice_id,
        cn.invoice_id as credit_note_invoice_id,

        null as deposit_type,
        cn.currency as currency,
        c.contract_type,
        ci.status as refund_source_deposit_status,

        cn.amount,
        cn.amount_usd

    from int_credit_notes as cn
        inner join int_child_invoices as ci
            on cn.refund_for = ci.invoice_id
        left join int_finance_contracts as c
            on cn.contract_id = c.contract_id
    where
        cn.type in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
        and ci.type in ('GP_DEPOSIT', 'GP_DEPOSIT_STATEMENT')
),

refunds_shield__one_shield_child_invoice as (
    /* use distinct because one credit_note.refund_for might have many shield_child_invoice_id*/
    select distinct

        /*  to net the deposit contract balance, we’re using the deposit contract_id and joining with the shield_credit_note_invoice_id
            while the ideal field would be credit_note_invoice_id, shield_credit_note_invoice_id provides more complete data */
        s.contract_id,
        cn.invoice_id,

        s.invoice_id as refund_for_invoice_id,
        s.status as refund_source_deposit_status,

        cn.amount,
        cn.amount_usd

    from int_credit_notes as cn
        left join int_fintech_child_invoices_shield as s
            on cn.refund_for = s.shield_child_invoice_id /* shield_child_invoice_id has a higher deposit completness than the invoice_id*/
    where
        s.total_shield_deposit_lc > 0
        and s.count_shield_child_invoice = 1
),

refunds_shield__many_shield_child_invoice as (
    /* use distinct because one credit_note.refund_for might have many shield_child_invoice_id*/
    select distinct
        s.contract_id,
        cn.invoice_id,

        s.invoice_id as refund_for_invoice_id,
        s.status as refund_source_deposit_status,

        coalesce(s.credit_note_amount, s.shield_credit_note_amount) as amount,
        coalesce(s.credit_note_amount_usd, s.shield_credit_note_amount_usd) as amount_usd

    from int_credit_notes as cn
        left join int_fintech_child_invoices_shield as s
            on cn.refund_for = s.shield_child_invoice_id
    where
        s.total_shield_deposit_lc > 0
        and s.count_shield_child_invoice > 1
        and s.rn_count_shield_child_invoice = 1
),

refunds_shield__without_credit_note as ( /* cases where the refund was done of platform and the status of the deposit shows that the deposit was refunded */
    select
        contract_id,
        coalesce(shield_child_invoice_id, invoice_id) as invoice_id,
        coalesce(shield_child_invoice_id, invoice_id) as refund_for_invoice_id,

        status as refund_source_deposit_status,

        total_shield_deposit_lc * -1 as amount,
        total_shield_deposit_usd * -1 as amount_usd

    from int_fintech_child_invoices_shield
    where
        has_deposit_refund = true
        and deposit_refund_source != 'credit_note'
),

union_refunds as (
    select
        contract_id,
        credit_note_invoice_id as invoice_id,
        refund_for_invoice_id,
        null as deposit_type,
        refund_source_deposit_status,
        amount,
        amount_usd,
        'eor' as type,
        'refund' as transaction_type,
        'credit_note' as data_source,
        '4.1 credit_note.refund_for exists in eor_deposit_refunds' as data_description
    from refunds_eor__standard

    union all

    select
        contract_id,
        credit_note_invoice_id as invoice_id,
        refund_for_invoice_id,
        null as deposit_type,
        refund_source_deposit_status,
        amount,
        amount_usd,
        'eor' as type,
        'refund' as transaction_type,
        'hourly_report' as data_source,
        '4.2 hourly_report.type = deposit_refund and not exists in eor_deposit_refunds' as data_description
    from refunds_eor__hourly_report_deposits

    union all

    select
        contract_id,
        credit_note_invoice_id as invoice_id,
        refund_for_invoice_id,
        null as deposit_type,
        refund_source_deposit_status,
        amount,
        amount_usd,
        'gp' as type,
        'refund' as transaction_type,
        'credit_note' as data_source,
        '5.1 credit_note.type in (CREDIT_NOTE, CREDIT_STATEMENT) and deposit_child_invoice.type in (GP_DEPOSIT, GP_DEPOSIT_STATEMENT)'
            as data_description
    from refunds_gp

    union all

    select
        contract_id,
        invoice_id as invoice_id,
        refund_for_invoice_id,
        null as deposit_type,
        refund_source_deposit_status,
        amount,
        amount_usd,
        'shield' as type,
        'refund' as transaction_type,
        'credit_note' as data_source,
        '6.1 credit_note.refund for exists in int_fintech_child_invoices_shield where total_shield_deposit_lc > 0 and count_shield_child_invoice = 1'
            as data_description
    from refunds_shield__one_shield_child_invoice

    union all

    select
        contract_id,
        invoice_id as invoice_id,
        refund_for_invoice_id,
        null as deposit_type,
        refund_source_deposit_status,
        amount,
        amount_usd,
        'shield' as type,
        'refund' as transaction_type,
        'credit_note' as data_source,
        '6.2 credit_note.refund for exists in int_fintech_child_invoices_shield where total_shield_deposit_lc > 0 and count_shield_child_invoice > 1'
            as data_description
    from refunds_shield__many_shield_child_invoice

    union all

    select
        contract_id,
        invoice_id,
        refund_for_invoice_id,
        null as deposit_type,
        refund_source_deposit_status,
        amount,
        amount_usd,
        'shield' as type,
        'refund' as transaction_type,
        'int_fintech_child_invoices_shield' as data_source,
        '7.1 int_fintech_child_invoices_shield.has_deposit_refund = true and int_fintech_child_invoices_shield.deposit_refund_source != credit_note'
            as data_description
    from refunds_shield__without_credit_note
),

refunds__credit_notes_amount as (
    /* cases where the full credit note amount matches the full credit amount,
    but the deposits model were not able to capture it with the logic above
    for these cases, the model will add the negative amount of the deposit amount */
    select
        cn.contract_id,
        coalesce(cis1.invoice_id, cn.refund_for) as refund_for_invoice_id,
        cn.invoice_id as credit_note_invoice_id,

        ud.type,
        null as deposit_type,
        cn.currency as currency,
        c.contract_type,
        ud.status as refund_source_deposit_status,

        sum(ud.amount) * -1 as amount,
        sum(ud.amount_usd) * -1 as amount_usd
    from int_credit_notes as cn
        inner join union_deposits as ud
            on cn.refund_for = ud.invoice_id
        inner join int_child_invoices as ci
            on cn.refund_for = ci.invoice_id
        left join int_finance_contracts as c
            on cn.contract_id = c.contract_id
        left join int_fintech_child_invoices_shield as cis1
            on cn.invoice_id = cis1.shield_credit_note_invoice_id
    where
        abs(cn.amount + ci.amount) < 0.01
        and (
            ud.type in ('gp', 'eor')
            or (ud.type in ('shield') and refund_source_deposit_status = 'credited')
        )
    group by all
),

refunds__credit_notes_amount_filtered as (
    select *
    from refunds__credit_notes_amount as cn
    where not exists (/* exclude credit notes already captured by previous logic */
        select 1
        from union_refunds as re1
        where
            cn.credit_note_invoice_id = re1.invoice_id
    )
    and not exists (/* for Shield: exclude credit notes for deposit invoices that already have a credit note in the model */
        select 1
        from union_refunds as re2
        where cn.refund_for_invoice_id = re2.refund_for_invoice_id
    )
),

unioned_deposits_refunds as (
    select
        contract_id,
        invoice_id,
        null as refund_for_invoice_id,
        deposit_type,
        null as refund_source_deposit_status,
        amount,
        amount_usd,
        type,
        transaction_type,
        data_source,
        data_description
    from union_deposits

    union all

    select
        contract_id,
        invoice_id,
        refund_for_invoice_id,
        null as deposit_type,
        refund_source_deposit_status,
        amount,
        amount_usd,
        type,
        transaction_type,
        data_source,
        data_description
    from union_refunds

    union all

    select
        contract_id,
        credit_note_invoice_id as invoice_id,
        refund_for_invoice_id,
        null as deposit_type,
        refund_source_deposit_status,
        amount,
        amount_usd,
        type,
        'refund' as transaction_type,
        'credit_note' as data_source,
        '8.0 credit notes with the same amount as the deposit refund' as data_description
    from refunds__credit_notes_amount_filtered
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['hr.invoice_id', 'hr.contract_id', 'hr.type', 'hr.deposit_type', 'hr.transaction_type']) }}
            as unique_key,
        hr.invoice_id,
        c.contract_id,
        i.parent_invoice_id,
        hr.refund_for_invoice_id,
        i.organization_id,
        i.recipient_legal_entity_id,
        -- Strings
        hr.type,
        o.name as organization_name,
        le.name as recipient_legal_entity_name,
        c.contract_aggregation,
        hr.data_source,
        hr.data_description,
        hr.transaction_type,
        hr.deposit_type,
        i.currency,
        i.payment_currency,
        i.status,
        hr.refund_source_deposit_status,
        c.name as contract_name,
        c.status as contract_status,
        -- Numerics
        hr.amount,
        hr.amount_usd,
        -- Booleans
        coalesce(r.is_refunded_off_platform, false) as is_refunded_off_platform,
        coalesce(cb.invoice_id is not null, false) as is_from_client_balance,
        case
            when hr.type = c.contract_aggregation then true
            when c.contract_aggregation in ('cor', 'cor_fee') and hr.type = 'shield' then true
            else false
        end as is_matching_type,
        -- Dates
        drct.refund_for_contract_termination_from_date,
        -- Timestamps
        i.issued_at, --this is capturing the deposit.invoice_id for shield refunds
        i.paid_at,
        case
            when hr.transaction_type = 'deposit' then i.issued_at
            when hr.transaction_type = 'refund' and hr.type = 'shield' then coalesce(i.paid_at, i.issued_at)
            when hr.transaction_type = 'refund' and i.parent_invoice_id is not null then coalesce(rs.paid_at, rs.issued_at) /* use the refund statement date */
            when hr.transaction_type = 'refund' and i.parent_invoice_id is null then coalesce(i.paid_at, i.issued_at)
        end as accounting_transaction_at
        -- Semi-structured data

    from unioned_deposits_refunds as hr
        left join child_and_credit_notes_invoices as i
            on hr.invoice_id = i.invoice_id
        left join contracts_refunded_off_platform as r
            on hr.contract_id = r.contract_id
        left join int_finance_contracts as c
            on hr.contract_id = c.contract_id
        left join int_client_balance_transactions as cb
            on i.parent_invoice_id = cb.invoice_id
        left join int_refund_statements as rs
            on i.parent_invoice_id = rs.invoice_id
        left join organizations as o
            on i.organization_id = o.organization_id
        left join legal_entities as le
            on i.recipient_legal_entity_id = le.legal_entity_id
        left join int_deposit_refunds_contract_termination as drct
            on hr.contract_id = drct.contract_id
    where
        i.status not in ('cancelled', 'failed')
)

select *
from final
