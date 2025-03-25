base as (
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

agg as (
    select
        'bad_debt_write_off' as event_type,
        iff(
            netsuite_data_bad_debt_write_off.externalid is not NULL, TRUE, FALSE
        ) as bad_debt_write_off,
        count(base.externalid)
    from
        base
    left join
        netsuite_data_bad_debt_write_off
        on
            netsuite_data_bad_debt_write_off.externalid
            = concat('BAD_DEBT_WRITE_OFF:', base.externalid)
    group by all
),