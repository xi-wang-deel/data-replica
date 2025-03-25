base as (
    with refund_data as (
        with refund_invoices as (
            select
                r.id::text as externalid,
                ft.currency,
                ft.amount,
                ft.usdamount,
                ft.createdat as transactiondate,
                i.organization_id::text as externalentityid,
                fa.netsuiteaccountid,
                dle.netsuite_id::text as subsidiaryid,
                dle.platformlegalentityid as ftlegalentityid,
                c.oid as contractoid,
                i.invoice_id as invoiceid,
                refund_invoice.id::text as refundinvoiceid,
                -- region_query.region as region,
                refund_invoice.sender_legal_entity_id as billinglegalentityid,
                refund_invoice.issued_at as refundinvoicetransactiondate,
                refund_invoice_contract.oid as refundinvoicecontractoid,
                refund_invoice_contract.id as refundinvoicecontractid,
                -- e.netsuite_subsidiary_id::text as netsuiteSubsidiaryId,
                -- e.legalentityid::text as eorLegalEntityId,
                -- e.billinglegalentityid::text as eorBillingLegalEntityId,
                -- CASE
                --     WHEN e.isdeel THEN 'deel'
                --     WHEN e.isaffiliate THEN 'affiliate'
                --     ELSE 'partner'
                -- END AS EORType,
                -- COALESCE(e.country, 'US') as country,
                -- e.id as EORId,
                not coalesce(ft.direction = 'OUTGOING', false) as isfailed
            from
                deel_treasury.reconciliations as r
            inner join deel_treasury.financial_transactions as ft
                on
                    r.id = ft.reconciliationid
                    and ft.deletedat is null
            inner join deel_treasury.financial_accounts as fa
                on
                    ft.financialaccountid = fa.id
                    and fa.deletedat is null
            inner join
                deel_treasury.deel_legal_entities as dle
                on fa.deellegalentityid = dle.id
            inner join
                deel_public.withdrawal as w
                on r.deelplatformid::text = w.id::text
            inner join
                deel_public.transaction as t
                on w.internal_tx_id::text = t.id::text
            inner join
                deel_public.eor_deposit_refunds as edr
                on t.item_id::text = edr.refund_statement_id::text
            inner join
                deel_public.eorcontracts as ec
                on edr.eor_contract_id = ec.id
            inner join deel_public.contract as c on ec.contractid = c.id
            inner join
                deel_public.invoice as i
                on edr.refund_statement_id = i.id
            inner join
                deel_public.invoice as refund_invoice
                on i.id = refund_invoice.root_invoice_id
            -- JOIN LATERAL (
            inner join
                deel_public.contract as refund_invoice_contract
                on refund_invoice.contract_id = refund_invoice_contract.id
            where
                r.isreconciled
                and r.deletedat is null
                and r.deelplatformtype = 'Withdrawal'
                and w.purpose = 'client_refund'
                and r.id > 0
                and ft.createdat = :daterange
        ),

        eor_data as (
            select
                _e.id,
                1 as priority,
                refund_invoices.refundinvoiceid
            from
                raw.deel_public.eors as _e
            left join
                refund_invoices
                on
                    _e.local_collection_billing_legal_entity_id
                    = refund_invoices.billinglegalentityid
            union
            select
                _e.id,
                2 as priority,
                refund_invoices.refundinvoiceid
            from
                raw.deel_public.eors as _e
            left join
                refund_invoices
                on
                    _e.billinglegalentityid
                    = refund_invoices.billinglegalentityid
            inner join raw.deel_public.eorcontracts as _ec
                on
                    refund_invoices.refundinvoicecontractid = _ec.contractid
                    and _e.id = _ec.eorid
                    and _e.country = _ec.employmentcountry
            union
            select
                _e.id,
                3 as priority,
                refund_invoices.refundinvoiceid
            from
                raw.deel_public.eors as _e
            left join
                refund_invoices
                on _e.legalentityid = refund_invoices.billinglegalentityid
            inner join raw.deel_public.eorcontracts as _ec
                on
                    refund_invoices.refundinvoicecontractid = _ec.contractid
                    and _e.id = _ec.eorid
                    and _e.country = _ec.employmentcountry
            union
            select
                _e.id,
                4 as priority,
                refund_invoices.refundinvoiceid
            from
                raw.deel_public.eors as _e
            left join deel_public.eorcontracts as _ec
                on
                    _e.id = _ec.eorid
                    and _e.country = _ec.employmentcountry
            left join
                refund_invoices
                on _ec.contractid = refund_invoices.refundinvoicecontractid
        ),

        found_eor as (
            select *
            from
                eor_data qualify row_number() over (
                partition by
                    refundinvoiceid,
                    id
                order by
                    priority
            ) = 1
        ),

        refund_invoices_with_eor as (
            select
                refund_invoices.*,
                e.netsuite_subsidiary_id::text as netsuitesubsidiaryid,
                e.legalentityid::text as eorlegalentityid,
                e.billinglegalentityid::text as eorbillinglegalentityid,
                e.id as eorid,
                case
                    when e.isdeel then 'deel'
                    when e.isaffiliate then 'affiliate'
                    else 'partner'
                end as eortype,
                coalesce(e.country, 'US') as country
            from
                refund_invoices
            inner join
                found_eor
                on
                    refund_invoices.refundinvoiceid
                    = found_eor.refundinvoiceid
            inner join deel_public.eors as e on found_eor.id = e.id
        )

        select *
        from
            refund_invoices_with_eor
    )

    select *
    from
        refund_data qualify
        row_number() over (
            partition by refund_data.externalid
            order by
                refund_data.externalid
        ) = 1 -- Snowflake equivalent for DISTINCT ON (externalId)
    order by
        refund_data.externalid
),

netsuite_base_eor_deposit_refund as (
    select
        nt.id as netsuite_id,
        nt.custbodytms_reconciliation_id as rec_id
    from
        netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversaldate is null
        and not nt.isreversal
        and nt.externalid like '%EOR_DEPOSIT_REFUND%'
),

agg as (
    select
        'eor_deposit_refund' as event_type,
        iff(
            netsuite_base_eor_deposit_refund.netsuite_id is not null,
            true,
            false
        ) as is_migrated,
        count(*)
    from
        base
    left join
        netsuite_base_eor_deposit_refund
        on base.externalid = netsuite_base_eor_deposit_refund.rec_id
    group by all
),