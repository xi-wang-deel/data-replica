
                    with client_refund as (
    select r.id::text as externalid
    from
        deel_public.invoice as i
    inner join deel_treasury.reconciliations as r
        on
            i.id = r.deelplatformid
            and r.isreconciled
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is NULL
    left join
        deel_public.eor_deposit_refunds as edr
        on i.id = edr.refund_statement_id
    inner join deel_treasury.financial_accounts as fa
        on
            ft.financialaccountid = fa.id
            and fa.deletedat is NULL
    inner join
        deel_treasury.deel_legal_entities as dle
        on fa.deellegalentityid = dle.id
    where
        r.isreconciled
        and r.deletedat is NULL
        and r.deelplatformtype = 'ClientRefund'
        --AND edr.id IS NULL -- not a eor refund
        -- amount is close to the payment amount, bigger amount done manually
        and abs(ft.amount - abs(i.payment_amount)) < 10
        and ft.direction = 'OUTGOING'
        and ft.createdat = :daterange
    union
    select r.id::text as externalid
    from
        withdrawal as w
    inner join deel_treasury.reconciliations as r
        on
            w.id = r.deelplatformid
            and r.deelplatformtype = 'Withdrawal'
            and r.isreconciled
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is NULL
    inner join transaction as t on w.internal_tx_id = t.id
    inner join deel_treasury.financial_accounts as fa
        on
            ft.financialaccountid = fa.id
            and fa.deletedat is NULL
    inner join
        deel_treasury.deel_legal_entities as dle
        on fa.deellegalentityid = dle.id
    left join
        client_balance_transactions as cb
        on
            w.id = cb.item_id
            and cb.cancelled_at is NULL
            and cb.type = 'WITHDRAWAL'
    where
        r.isreconciled
        and r.deletedat is NULL
        and r.deelplatformtype = 'Withdrawal'
        and w.purpose = 'client_refund'
        and ft.direction = 'OUTGOING'
        and ft.createdat = :daterange
        and cb.id is NULL
),

netsuite_data_client_refund as (
    select
        nt.id as netsuite_id,
        nt.custbodytms_reconciliation_id as rec_id
    from
        netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversaldate is NULL
        and not nt.isreversal
        and nt.externalid like '%REFUND%'
),

client_refund_agg as (

    select
        'client_refund' as event_type,
        iff(netsuite_data_client_refund.netsuite_id is not NULL, TRUE, FALSE)
            as is_migrated,
        count(client_refund.externalid)
    from
        client_refund
    left join
        netsuite_data_client_refund
        on client_refund.externalid = netsuite_data_client_refund.rec_id
    group by all
),eor_payslip as (
    select r.id::text as externalid
    from deel_treasury.reconciliations as r
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is NULL
    inner join payslips as p
        on
            r.deelplatformid = p.id
            and p.deletedat is NULL
    inner join eorcontracts as ec on p.eorcontractid = ec.id
    inner join eors as e on ec.eorid = e.id and e.isdeel
    inner join deel_treasury.deel_legal_entities as billing_dle
        on
            e.netsuite_subsidiary_id = billing_dle.netsuite_id
            and billing_dle.deletedat is NULL
    inner join legalentities as billing_le
        on
            billing_dle.platform_legal_entity_id = billing_le.id
            and billing_le.deletedat is NULL
    inner join deel_treasury.financial_accounts as paying_fa
        on
            ft.financialaccountid = paying_fa.id and paying_fa.deletedat is NULL
    left join deel_treasury.deel_legal_entities as paying_dle
        on
            paying_fa.deellegalentityid = paying_dle.id
            and paying_dle.deletedat is NULL
    left join legalentities as paying_le
        on
            paying_dle.platform_legal_entity_id = paying_le.id
            and paying_le.deletedat is NULL
    where
        r.isreconciled
        and r.deletedat is NULL
        and r.deelplatformtype = 'Payslip'
        aND ft.createdat = :daterange
        and e.id not in (1554)
        and paying_fa.id not in (1876)
        -- We only support intercompany flow if deel inc is one of the parties
        and not (
            billing_le.id != paying_le.id
            and billing_dle.netsuite_id != 3
            and billing_dle.netsuite_id != 3
        )
        and ft.createdat = :daterange

    group by r.id
),

netuite_data_eor_payslip as (
    select
        externalid,
        custbodytms_reconciliation_id as reconciliation_id
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like 'EOR_PAYSLIP%'
),

eor_payslip_agg as (
    select
        'eor_payslip' as event_type,
        iff(netuite_data_eor_payslip.externalid is not NULL, TRUE, FALSE)
            as is_migrated,
        count(*)
    from eor_payslip
    left join
        netuite_data_eor_payslip
        on eor_payslip.externalid = netuite_data_eor_payslip.reconciliation_id
    group by all
),
eor_invoice_issued as (
    with invoices1 as (
        select
            invoice.id,
            invoice.invoice_id,
            invoice.currency,
            le.organizationid::text as organization_id,
            c.oid as contract_oid,
            invoice.type,
            invoice.sender_legal_entity_id as invoice_sender_legal_entity_id,
            c.id as c_id,
            COALESCE(invoice.issued_at, invoice.created_at) as issued_at,
            invoice.rates['rates'] as rates,
            case
                when invoice.type = 'eor_deposit' then 0
                else invoice.amount
            end as amount,

            case
                when invoice.type = 'eor_deposit' then invoice.amount
                else 0
            end as deposit_amount,
            COALESCE(invoice.due_date, invoice.issued_at) as duedate
        from
            raw.deel_public.invoice
        inner join
            raw.deel_public.contract as c
            on invoice.contract_id = c.id and c.contract_type = 'eor'
        inner join raw.deel_public.profile as p on invoice.contractor_id = p.id
        inner join
            raw.deel_public.legalentities as le
            on
                invoice.recipient_legal_entity_id = le.id
                and le.deletedat is NULL
        where
            invoice.status in ('pending', 'processing', 'paid', 'refunded')
            and invoice.deleted_at is NULL
            and invoice.amount > 0
            and le.organizationid not in (5295, 34305)
            and invoice.contract_id > 0
            and c.contract_type = 'eor'
            and invoice.id > 0
            and invoice.type not in ('EOR_FUNDING_STATEMENT')
            and COALESCE(invoice.issued_at, invoice.created_at) = :daterange
    ),

    prev_founde as (
        select
            _e.id,
            1 as priority,
            invoices1.invoice_id
        from raw.deel_public.eors as _e
        left join
            invoices1
            on
                _e.local_collection_billing_legal_entity_id
                = invoices1.invoice_sender_legal_entity_id
        union
        select
            _e.id,
            2 as priority,
            invoices1.invoice_id
        from raw.deel_public.eors as _e
        left join
            invoices1
            on
                _e.billinglegalentityid
                = invoices1.invoice_sender_legal_entity_id
        inner join
            raw.deel_public.eorcontracts as _ec
            on
                invoices1.c_id = _ec.contractid
                and _e.id = _ec.eorid
                and _e.country = _ec.employmentcountry
        union
        select
            _e.id,
            3 as priority,
            invoices1.invoice_id
        from raw.deel_public.eors as _e
        left join
            invoices1
            on _e.legalentityid = invoices1.invoice_sender_legal_entity_id
        inner join
            raw.deel_public.eorcontracts as _ec
            on
                invoices1.c_id = _ec.contractid
                and _e.id = _ec.eorid
                and _e.country = _ec.employmentcountry
        union
        select
            _e.id,
            4 as priority,
            invoices1.invoice_id
        from
            raw.deel_public.eors as _e
        left join deel_public.eorcontracts as _ec
            on
                _e.id = _ec.eorid
                and _e.country = _ec.employmentcountry
        left join invoices1 on _ec.contractid = invoices1.c_id
    ),

    founde as (
        select *
        from prev_founde
        qualify
            ROW_NUMBER() over (partition by invoice_id, id order by priority)
            = 1
    ),

    invoices2 as (
        select
            invoices1.id,
            invoices1.invoice_id,
            invoices1.issued_at,
            invoices1.currency,
            invoices1.organization_id,
            invoices1.rates,
            e.id as eorid,
            e.netsuite_subsidiary_id,
            invoices1.amount,
            invoices1.deposit_amount,
            invoices1.contract_oid,
            invoices1.duedate,
            invoices1.type,
            COALESCE(
                invoices1.invoice_sender_legal_entity_id, e.legalentityid
            ) as billing_legal_entity_id,
            case
                when e.isdeel then 'deel'
                when e.isaffiliate then 'affiliate'
                else 'partner'
            end as eortype,
            COALESCE(e.country, 'us') as country
        from
            invoices1
        inner join founde on invoices1.invoice_id = founde.invoice_id
        inner join raw.deel_public.eors as e on founde.id = e.id
        where
            (e.isdeel or e.isaffiliate)
            and (
                e.netsuite_subsidiary_id is NULL
                or e.netsuite_subsidiary_id not in (155, 213, 156)
            )
    ),

    region_query as (
        select distinct
            region,
            invoices2.invoice_id
        from raw.deel_treasury.deel_legal_entities as dle
        left join invoices2 on dle.country = invoices2.country
        qualify ROW_NUMBER() over (partition by invoice_id order by region) = 1
    ),

    invoices as (
        select
            invoices2.id,
            invoices2.invoice_id,
            invoices2.issued_at,
            invoices2.currency,
            invoices2.organization_id,
            invoices2.rates,
            invoices2.eorid,
            invoices2.billing_legal_entity_id,
            invoices2.eortype,
            invoices2.netsuite_subsidiary_id,
            invoices2.amount,
            invoices2.deposit_amount,
            invoices2.contract_oid,
            invoices2.country,
            region_query.region,
            invoices2.duedate,
            invoices2.type
        from
            invoices2
        left join region_query on invoices2.invoice_id = region_query.invoice_id
        order by invoices2.id asc
    ),

    accrued_deposits as (
        select
            hr.invoice_id,
            SUM(hr.total) as total
        from
            raw.deel_public.hourly_report as hr
        inner join invoices on hr.invoice_id = invoices.id
        where
            hr.type = 'deposit'
            and hr.deleted_at is NULL
            and hr.status in ('approved', 'paid', 'processing')
        group by
            hr.invoice_id
    ),

    fees as (
        select
            hr.invoice_id,
            OBJECT_CONSTRUCT('eorfeereporttype', hr.type, 'amount', hr.total)
                as fees
        from
            raw.deel_public.hourly_report as hr
        inner join invoices on hr.invoice_id = invoices.id
        where
            hr.type::text in (
                'health_and_safety_training_cost',
                'anytime_payroll_fee',
                'eor_anytime_payroll_fee',
                'eor_management_fee',
                'foreign_currency_fee',
                'health_insurance_fee',
                'hofy_equipment',
                'hofy_equipment_monthly_subscription_fee',
                'hofy_equipment_semiannual_subscription_fee',
                'hofy_equipment_termination_fee',
                'legal_fee',
                'life_insurance_fee',
                'local_collection_fee',
                'management_fee',
                'mobility_business_visa_document_preparation',
                'mobility_business_visa_issuance',
                'mobility_business_visa_travel_letter',
                'mobility_documentation_fee',
                'mobility_document_a_one_certificate',
                'mobility_document_collection',
                'mobility_document_issuance',
                'mobility_document_management',
                'mobility_document_preparation',
                'mobility_expense_government_fees',
                'mobility_expense_mail_transportation',
                'mobility_expense_printing',
                'mobility_expense_translation',
                'mobility_government_statutory_legal_fee',
                'mobility_immigration_consultation',
                'mobility_immigration_dependant',
                'mobility_immigration_dependant_renewal',
                'mobility_immigration_employer_transfer',
                'mobility_immigration_fast_track',
                'mobility_immigration_processing_fee',
                'mobility_immigration_renewal_extension',
                'mobility_immigration_visa_cancellation',
                'mobility_immigration_work_permit',
                'mobility_notification_change_of_employer',
                'mobility_notification_general',
                'mobility_notification_prefecture',
                'off_boarding_fee',
                'eor_one_off_management_fee',
                'pension_fee',
                'setup_fee',
                'tax_ruling', 'wet_ink_fee', 'wework_access'
            )
            and hr.deleted_at is NULL
            and hr.status in ('approved', 'paid', 'processing')
        group by
            hr.invoice_id, 2 --2 added
    )


    select i.id::text as externalid
    from
        invoices as i
),

netsuite_eor_invoice_issued_eor_invoice_issued as (
    select
        nt.id,
        custbodydeel_invoice_id as invoice_id,
        COALESCE(
            REGEXP_SUBSTR(
                nt.externalid, '^DEEL_EOR_INTERCOMPANY:(.+)', 1, 1, 'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid, '^DEEL_EOR_INVOICE_ISSUED:(.+)', 1, 1, 'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid, '^AFFILIATE_EOR_INVOICE_ISSUED:(.+)', 1, 1, 'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid, '^INVOICE_ISSUED_AUTOMATION:(.+)', 1, 1, 'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid, '^AFFILIATE_EOR_LOCAL_COLLECTION:(.+)', 1, 1, 'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid, '^DEEL_EOR_INVOICE_ISSUED_LOCAL:(.+)', 1, 1, 'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid, '^DEEL_EOR_LOCAL_COLLECTION:(.+)', 1, 1, 'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^RELATED_PARTY_EOR_INVOICE_ISSUED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid, '^RELATED_PARTY_EOR_INTERCOMPANY:(.+)', 1, 1, 'e'
            )
        ) as check_invoice_id
    from netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversal is NULL
        and check_invoice_id is not NULL
),

eor_invoice_issued_agg as (
    select
        'eor_invoice_issued' as event_type,
        IFF(netsuite_eor_invoice_issued_eor_invoice_issued.id is not NULL, TRUE, FALSE)
            as is_migrated,
        COUNT(*)
    from eor_invoice_issued
    left join
        netsuite_eor_invoice_issued_eor_invoice_issued
        on eor_invoice_issued.externalid = netsuite_eor_invoice_issued_eor_invoice_issued.invoice_id
    group by all
),client_payment as (
    with candidate_transactions as (
        select
            ft.id as "externalId",
            r.id as reconciliation_id
        from
            deel_treasury.financial_transactions as ft
        inner join deel_treasury.reconciliations as r
            on
                ft.reconciliationid = r.id
                and r.deelplatformtype in (
                    'Invoice', 'InvoicePaymentTransaction'
                )
                and r.deelplatformid is not NULL
                and r.deletedat is NULL
        where
            ft.deletedat is NULL

            and ft.id > 0
            AND ft.createdat = :daterange

        order by ft.id asc
    ),

    ranked_transactions as (
        select
            ct.*,
            ft.id as temp_transaction_id,
            ROW_NUMBER()
                over (
                    partition by ct."externalId"
                    order by ft.createdat desc, ft.id desc
                )
                as rnk
        from
            candidate_transactions as ct
        inner join
            deel_treasury.financial_transactions as ft
            on ct.reconciliation_id = ft.reconciliationid
    ),

    target_transactions as (
        select rt.* from
            ranked_transactions as rt
        where rt.temp_transaction_id = rt."externalId"
    ),

    target_transactions_with_data as (
        select
            ft.id as "externalId",
            ft.reconciliationid as "reconciliationId"
        from
            target_transactions as tt
        inner join
            deel_treasury.financial_transactions as ft
            on tt."externalId" = ft.id and ft.deletedat is NULL
        inner join
            deel_treasury.financial_accounts as fa
            on ft.financialaccountid = fa.id and fa.deletedat is NULL
        inner join
            deel_treasury.deel_legal_entities as dle
            on fa.deellegalentityid = dle.id and dle.deletedat is NULL
        left join deel_treasury.reconciliations as senderr
            on
                ft.reconciliationid = senderr.receiverid
                and senderr.deletedat is NULL
                and senderr.isreconciled
        left join deel_treasury.financial_transactions
            as senderft on senderr.id = senderft.reconciliationid
        and senderft.deletedat is NULL
        and senderft.direction = 'INCOMING'
    ),

    target_transactions_with_receipts as (
        select
            ttd.*,
            receipt.id as "receiptId"
        from target_transactions_with_data as ttd
        inner join deel_treasury.reconciliations as r
            on
                ttd."reconciliationId" = r.id
                and r.deelplatformtype = 'Invoice'
                and r.deletedat is NULL
        inner join invoice as receipt
            on
                r.deelplatformid = receipt.id
                and receipt.deleted_at is NULL
                and receipt.root_invoice_id is NULL
        union
        select
            ttd.*,
            receipt.id as "receiptId"
        from target_transactions_with_data as ttd
        inner join deel_treasury.reconciliations as r
            on
                ttd."reconciliationId" = r.id
                and r.deelplatformtype = 'InvoicePaymentTransaction'
                and r.deletedat is NULL
        inner join
            invoice_payments_transactions as ipt
            on r.deelplatformid = ipt.payments_transaction_id
        inner join invoice
            as receipt on ipt.invoice_id = receipt.id
        and receipt.deleted_at is NULL
        and receipt.root_invoice_id is NULL
    )

    select ttd."externalId" as externalid
    from target_transactions_with_data as ttd
),

netsuite_data_client_payment as (
    select
        nt.*,
        custbodytms_fin_tran_id as fin_tran_id,
        COALESCE(
            REGEXP_SUBSTR(nt.externalid, '^CLIENT_PAYMENT:(.+)', 1, 1, 'e'),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_PARENT:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_PARENT_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_SUBSIDIARY:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_SUBSIDIARY_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^LOCAL_CLIENT_PAYMENT:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^LOCAL_CLIENT_PAYMENT_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_COLLECTION_FEE:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_COLLECTION_FEE_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_PARENT_FEE_RECOGNITION:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_PARENT_FEE_RECOGNITION_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_COLLECTOR:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_COLLECTOR_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_ISSUER:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_ISSUER_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^LOCAL_CLIENT_PAYMENT_BY_INVOICE:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^LOCAL_CLIENT_PAYMENT_BY_INVOICE_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_COLLECTION_FEE:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_COLLECTION_FEE_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_PARENT_FEE_RECOGNITION:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_PARENT_FEE_RECOGNITION_FAILED:(.+)',
                1,
                1,
                'e'
            )
        ) as check_fin_tran_id
    from
        netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversal is NULL
        and check_fin_tran_id is not NULL
),

client_payment_agg as (
    select
        'client_payment' as event_type,
        IFF(netsuite_data_client_payment.id is not NULL, TRUE, FALSE)
            as is_migrated,
        COUNT(distinct client_payment.externalid)
    from client_payment
    left join
        netsuite_data_client_payment
        on netsuite_data_client_payment.fin_tran_id = client_payment.externalid::text
    group by all
),eor_deposit_refund as (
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

netsuite_eor_deposit_refund_eor_deposit_refund as (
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

eor_deposit_refund_agg as (
    select
        'eor_deposit_refund' as event_type,
        iff(
            netsuite_eor_deposit_refund_eor_deposit_refund.netsuite_id is not null,
            true,
            false
        ) as is_migrated,
        count(*)
    from
        eor_deposit_refund
    left join
        netsuite_eor_deposit_refund_eor_deposit_refund
        on eor_deposit_refund.externalid = netsuite_eor_deposit_refund_eor_deposit_refund.rec_id
    group by all
),eor_fee_invoice_issued as (
    with eor_fee_data as (
        with fee_invoices as (
            with filtered_invoices as (
                select
                    invoice.id as externalid,
                    invoice.invoice_id as invoiceid,
                    invoice.currency,
                    invoice.amount,
                    invoice.sender_legal_entity_id as billinglegalentityid,
                    invoice.sender_legal_entity_id
                        as invoice_sender_legal_entity_id,
                    invoice.status,
                    invoice.contract_id as invoice_contract_id,
                    --for lateral joins
                    invoice.recipient_legal_entity_id,
                    COALESCE(invoice.issued_at, invoice.created_at)
                        as transactiondate,
                    invoice.rates['rates'] as rates,
                    COALESCE(invoice.due_date, invoice.issued_at) as duedate
                from
                    invoice
                where
                    COALESCE(
                        invoice.issued_at,
                        invoice.created_at
                    ) = :daterange
                    and invoice.status in (
                        'pending',
                        'processing',
                        'paid',
                        'refunded'
                    )
                    and invoice.deleted_at is NULL
                    and invoice.amount > 0
                    and invoice.contract_id in (-234, -235, -230, -243)
                    and COALESCE(
                        invoice.issued_at,
                        invoice.created_at
                    )::DATE >= '2023-08-20'
                    and invoice.id > 0
                    and not invoice._fivetran_deleted
            ),

            contract_data as (
                select
                    i.externalid,
                    COALESCE(fic.contract_id, sr.contractid) as srcontractid,
                    c.oid as contractoid
                from
                    filtered_invoices as i
                left join
                    fees_invoices_contracts as fic
                    on i.externalid = fic.invoice_id
                left join servicereports as sr on i.externalid = sr.invoiceid
                left join contract as c
                    on
                        c.id = COALESCE(fic.contract_id, sr.contractid)
                        and c.contract_type = 'eor'
                group by 1, 2, 3
            )

            select
                i.externalid,
                i.invoiceid,
                i.transactiondate,
                i.currency,
                i.rates,
                i.duedate,
                i.billinglegalentityid,
                i.invoice_sender_legal_entity_id,
                i.invoice_contract_id,
                le.organizationid::TEXT as externalentityid,
                cd.srcontractid as c_id,
                cd.contractoid
            from
                filtered_invoices as i
            inner join contract_data as cd on i.externalid = cd.externalid
            inner join
                raw.deel_public.legalentities as le
                on i.recipient_legal_entity_id = le.id
            inner join servicereports as sr
                on
                    i.externalid = sr.invoiceid
                    and sr.deletedat is NULL
                    and sr.status::TEXT in ('pending', 'processing', 'paid')
            where
                le.organizationid not in (5295, 34305)
        ),

        eor_data as (
            select
                _e.id,
                1 as priority,
                fee_invoices.externalid
            from
                raw.deel_public.eors as _e
            left join
                fee_invoices
                on
                    _e.local_collection_billing_legal_entity_id
                    = fee_invoices.invoice_sender_legal_entity_id
            union
            select
                _e.id,
                2 as priority,
                fee_invoices.externalid
            from
                raw.deel_public.eors as _e
            left join
                fee_invoices
                on
                    _e.billinglegalentityid
                    = fee_invoices.invoice_sender_legal_entity_id
            inner join raw.deel_public.eorcontracts as _ec
                on
                    fee_invoices.c_id = _ec.contractid
                    and _e.id = _ec.eorid
                    and _e.country = _ec.employmentcountry
            union
            select
                _e.id,
                3 as priority,
                fee_invoices.externalid
            from
                raw.deel_public.eors as _e
            left join
                fee_invoices
                on
                    _e.legalentityid
                    = fee_invoices.invoice_sender_legal_entity_id
            inner join raw.deel_public.eorcontracts as _ec
                on
                    fee_invoices.c_id = _ec.contractid
                    and _e.id = _ec.eorid
                    and _e.country = _ec.employmentcountry
            union
            select
                _e.id,
                4 as priority,
                fee_invoices.externalid
            from
                raw.deel_public.eors as _e
            left join deel_public.eorcontracts as _ec
                on
                    _e.id = _ec.eorid
                    and _e.country = _ec.employmentcountry
            inner join
                fee_invoices
                on _ec.contractid = fee_invoices.invoice_contract_id
        ),

        found_eor as (
            select *
            from
                eor_data qualify ROW_NUMBER() over (
                partition by
                    externalid,
                    id
                order by
                    priority
            ) = 1
        ),

        fee_invoices_with_eor as (
            select
                fee_invoices.*,
                e.netsuite_subsidiary_id::TEXT as netsuitesubsidiaryid,
                e.legalentityid::TEXT as eorlegalentityid,
                e.billinglegalentityid::TEXT as eorbillinglegalentityid,
                e.id as eorid,
                case
                    when e.isdeel then 'deel'
                    when e.isaffiliate then 'affiliate'
                    else 'partner'
                end as eortype,
                COALESCE(e.country, 'US') as country
            from
                fee_invoices
            inner join
                found_eor
                on fee_invoices.externalid = found_eor.externalid
            inner join deel_public.eors as e on found_eor.id = e.id
            where
                (
                    e.netsuite_subsidiary_id is NULL
                    or e.netsuite_subsidiary_id::TEXT not in (
                        '155',
                        '213',
                        '156'
                    )
                ) -- such case will be handled manually
                and not (
                    e.isaffiliate
                    and fee_invoices.billinglegalentityid <> 886
                )
        )

        select *
        from
            fee_invoices_with_eor
    )

    select *
    from
        eor_fee_data qualify
        ROW_NUMBER() over (
            partition by eor_fee_data.externalid
            order by
                eor_fee_data.externalid
        ) = 1 -- Snowflake equivalent for DISTINCT ON (externalId)
    order by
        eor_fee_data.externalid
),

netsuite_data_eor_fee_invoice_issued as (
    select
        nt.id as netsuite_id,
        nt.custbodydeel_invoice_id as invoice_id
    from
        netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversaldate is NULL
        and not nt.isreversal
        and (
            nt.externalid like '%EOR_FEE_RECOGNITION%'
            or nt.externalid like 'INVOICE_ISSUED_AUTOMATION%'
        )
),

eor_fee_invoice_issued_agg as (
    select
        'eor_fee_invoice_issued' as event_type,
        IFF(
            netsuite_data_eor_fee_invoice_issued.netsuite_id is not NULL,
            TRUE,
            FALSE
        ) as is_migrated,
        COUNT(eor_fee_invoice_issued.externalid)
    from
        eor_fee_invoice_issued
    left join
        netsuite_data_eor_fee_invoice_issued
        on
            eor_fee_invoice_issued.externalid::TEXT
            = netsuite_data_eor_fee_invoice_issued.invoice_id::TEXT
    group by all
), fee_invoice_issued as (
    select i.id::text as externalid
    from
        invoice as i
    inner join servicereports as sr
        on
            i.id = sr.invoiceid and abs(sr.amount) > 0
            and sr.deletedat is NULL
    inner join
        contract as c
        on
            sr.contractid = c.id
            and c.deleted_at is NULL
            and c.contract_type <> 'eor'
    left join legalentities as le on recipient_legal_entity_id = le.id
    where
        contract_id in (
            -207,
            -208,
            -232,
            -211,
            -214,
            -215,
            -221,
            -224,
            -227,
            -230,
            -225,
            -228,
            -242,
            -246,
            -243
        )
        and i.deleted_at is NULL
        and i.status in ('paid', 'refunded')
        and coalesce(i.issued_at, i.created_at) >= '2023-01-01'
        and i.id > 0
        and coalesce(le.organizationid, i.organization_id) not in (5295, 34305)
        and COALESCE(I.ISSUED_AT, I.CREATED_AT)::date = :daterange
),

netsuite_data_fee_invoice_issued as (
    select
        externalid,
        custbodydeel_invoice_id as invoice_id
    from
        netsuite2.transaction
    where
        not _fivetran_deleted
        and createddate >= '2024-01-01'
        and (
            externalid like 'FEE_INVOICE_ISSUED%'
            or externalid like 'INVOICE_ISSUED_AUTOMATION%'
        )
),

fee_invoice_issued_agg as (
    select
        'fee_invoice_issued' as event_type,
        iff(
            netsuite_data_fee_invoice_issued.externalid is not NULL, TRUE, FALSE
        ) as is_migrated,
        count(fee_invoice_issued.externalid)
    from
        fee_invoice_issued
    left join
        netsuite_data_fee_invoice_issued
        on fee_invoice_issued.externalid = netsuite_data_fee_invoice_issued.invoice_id
    group by all
),
                    unioned as (
                        select 'eor' as event_category, * from client_refund_agg union all select 'eor' as event_category, * from eor_payslip_agg union all select 'eor' as event_category, * from eor_invoice_issued_agg union all select 'eor' as event_category, * from client_payment_agg union all select 'eor' as event_category, * from eor_deposit_refund_agg union all select 'eor' as event_category, * from eor_fee_invoice_issued_agg union all select 'eor' as event_category, * from fee_invoice_issued_agg
                    )
                    select * from unioned
                    order by 1, 2
                