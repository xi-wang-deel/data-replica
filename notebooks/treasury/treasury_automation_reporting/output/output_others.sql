
                    with one_off_service as (
    select i.id as externalid
    from
        invoice as i
    inner join contract as c on i.contract_id = c.id
    inner join legalentities as le
        on
            i.recipient_legal_entity_id = le.id
            and le.deletedat is NULL
    where
        i.type in (
            'LEGAL_CONSULTING',
            'LEGAL_EQUITY',
            'US_PAYROLL',
            'ENTITY_SETUP_SERVICE',
            'PAYGROUP'
        )
        and c.contract_type = 'one_off_service_fee'
        -- AND i.deleted_at IS NULL
        and i.status in ('paid', 'processing', 'pending', 'refunded')
        and COALESCE(i.issued_at, i.created_at) = :daterange
),


netsuite_data_one_off_service as (
    select
        nt.id,
        custbodydeel_invoice_id as invoice_id,
        coalesce(
            regexp_substr(nt.externalid, '^CONSULTING_SERVICE:(.+)', 1, 1, 'e'),
            regexp_substr(nt.externalid, '^EQUITY_SERVICE:(.+)', 1, 1, 'e'),
            regexp_substr(nt.externalid, '^US_PAYROLL_SERVICE:(.+)', 1, 1, 'e'),
            regexp_substr(
                nt.externalid, '^ENTITY_SETUP_SERVICE:(.+)', 1, 1, 'e'
            ),
            regexp_substr(nt.externalid, '^PAYGROUP_REVENUE:(.+)', 1, 1, 'e')
        ) as check_invoice_id
    from netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversal is NULL
        and check_invoice_id is not NULL
),

one_off_service_agg as (
    select
        'one_off_service' as event_type,
        iff(netsuite_data_one_off_service.id is not NULL, TRUE, FALSE)
            as is_migrated,
        count(*)

    from one_off_service
    left join
        netsuite_data_one_off_service
        on netsuite_data_one_off_service.invoice_id = one_off_service.externalid::text
    group by all
),bad_debt_write_off as (
    select invoice.id::text as externalid
    from invoice
    inner join contract as c on invoice.contract_id = c.id
    where
        invoice.deleted_at is NULL
        and invoice.is_written_off = TRUE
        and invoice.contract_id > 0
        and invoice.amount > 0
        and c.contract_type = 'eor'
        and COALESCE(due_date, issued_at)::date = :daterange
),

netsuite_data_bad_debt_write_off as (
    select externalid
    from
        netsuite2.transaction
    where
        not _fivetran_deleted
        and createddate >= '2024-01-01'
        and externalid like 'BAD_DEBT_WRITE_OFF%'
),

bad_debt_write_off_agg as (
    select
        'bad_debt_write_off' as event_type,
        iff(
            netsuite_data_bad_debt_write_off.externalid is not NULL, TRUE, FALSE
        ) as bad_debt_write_off,
        count(bad_debt_write_off.externalid)
    from
        bad_debt_write_off
    left join
        netsuite_data_bad_debt_write_off
        on
            netsuite_data_bad_debt_write_off.externalid
            = concat('BAD_DEBT_WRITE_OFF:', bad_debt_write_off.externalid)
    group by all
),stripe_fee as (
    select r.id as externalId
    from deel_treasury.reconciliations as r
    inner join
        deel_treasury.financial_transactions as ft
        on r.id = ft.reconciliationid and ft.deletedat is NULL
    inner join deel_treasury.financial_accounts as fa
        on
            ft.financialaccountid = fa.id
            and fa.deletedat is NULL
            and fa.id not in (3978)
    inner join deel_treasury.deel_legal_entities as dle
        on
            fa.deellegalentityid = dle.id
            and dle.deletedat is NULL
            and dle.id not in (1419)
    where
        r.deletedat is NULL
        and r.isreconciled
        and ft.provider = 'stripe'
        and r.explanation = 'stripe_fee'
        and not r._fivetran_deleted
        AND ft.createdat =:daterange

),

stripe_fee_agg as (
    select
        'stripe_fee' as event_type,
        iff(nt.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(distinct stripe_fee.externalId)
    from
        stripe_fee
    left join netsuite2.transaction as nt
        on
            nt.externalid = ('STRIPE_FEE:' || stripe_fee.externalid)
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
    group by all
),

                    unioned as (
                        select 'others' as event_category, * from one_off_service_agg union all select 'others' as event_category, * from bad_debt_write_off_agg union all select 'others' as event_category, * from stripe_fee_agg
                    )
                    select * from unioned
                    order by 1, 2
                