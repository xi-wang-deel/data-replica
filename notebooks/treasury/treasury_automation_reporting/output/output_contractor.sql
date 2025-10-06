
                    with advance_repayment as (
    select
        t.id as externalid,
        t.user_id::text as externalentityid,
        t.currency,
        t.created_at as transactiondate,
        ABS(t.amount) as advancerepaymentamount,
        ABS(fee.amount) as feeamount
    from
        deel_public.transaction as t
    left join deel_public.transaction as fee
        on
            t.repayment_id = fee.repayment_id
            and fee.contract_id = -209
            and fee.deleted_at is NULL
    inner join profile as p on t.user_id = p.id
    where
        t.transaction_type = 'pay_out'
        and t.contract_id = -210
        and t.deleted_at is NULL
        and t.id > 0
        and t.created_at = :daterange
        and not t._fivetran_deleted
        and ABS(t.amount) > 0
    order by
        t.id asc
),

advance_repayment_agg as (
    select
        'advance_repayment' as event_type,
        IFF(je.id is not NULL, TRUE, FALSE) as is_migrated,
        COUNT(*)
    from
        advance_repayment
    left join netsuite2.transaction as je
        on je.externalid = CONCAT(
            'ADVANCE_REPAYMENT:',
            advance_repayment.externalid
        )
        and not je._fivetran_deleted
        and not je.isreversal
        and je.reversaldate is NULL
    group by all
),invoice_issued_client_contractor as (
    with invoices as (
        select
            invoice.id::text as externalid,
            le.organizationid::text as organizationid,
            invoice.type,
            invoice.contract_id,
            contract.contract_type as contracttype,
            p.user_id as userid,
            COALESCE(invoice.due_date, invoice.issued_at) as duedate,
            (
                select COUNT(*)
                from eors as e
                where
                    e.userid = p.id
                    and (e.isdeel or e.isaffiliate)
            ) as deelaffeor_count
        from invoice
        inner join invoice as ri
            on
                invoice.root_invoice_id = ri.id and ri.deleted_at is NULL
                and ri.shield_msa_invoice_id is NULL
        inner join legalentities as le
            on
                invoice.recipient_legal_entity_id = le.id
                and le.organizationid not in (5295, 34305)
        inner join profile as p on invoice.contractor_id = p.id
        inner join contract
            on
                invoice.contract_id = contract.id
                and contract.deleted_at is NULL
                and invoice.deleted_at is NULL
                and invoice.status in ('paid', 'refunded')
                and invoice.contract_id > 0
                and invoice.amount > 0
                and invoice.root_invoice_id is not NULL
                and invoice.PAID_AT = :daterange
                and invoice.type not in ('EOR_FUNDING_STATEMENT')
    ),

    hris_data as (
        select
            con.id,
            case
                when _prof.organization_id = 3536 then 'deel'
                else 'suppliers'
            end as org_type
        from
            hris_profiles as _prof
        inner join (
            select
                prof.id,
                MIN(hos.organization_id) as organization_id
            from
                hris_positions as pos
            inner join
                hris_profiles as prof
                on pos.hris_profile_id = prof.oid and not prof._fivetran_deleted
            inner join
                hris_teams as ht
                on pos.hris_team_id = ht.id and not ht._fivetran_deleted
            inner join
                hris_org_structures as hos
                on
                    ht.hris_org_structure_id = hos.id
                    and not hos._fivetran_deleted
            where
                not pos._fivetran_deleted
                and hos.organization_id in (3536, 72564)
                and hos.name in (
                    'Finance Department', 'Department', 'Org Department'
                )
            group by
                1
        ) as deel_profiles on _prof.id = deel_profiles.id
        inner join contract as con on deel_profiles.id = con.hris_profile_id
    )

    select *
    from invoices
    left join hris_data on invoices.contract_id = hris_data.id
    where
        (
            hris_data.id is NULL
            or invoices.organizationid::int not in (3536, 72564)
        )
        and (invoices.contracttype in (
            'time_invoice_issued_client_contractord',
            'ongoing_time_invoice_issued_client_contractord',
            'pay_as_you_go_time_invoice_issued_client_contractord',
            'payg_tasks',
            'payg_milestones'
        ) or (invoices.contracttype = 'eor' and invoices.deelaffeor_count = 0))
),

netsuite_data_invoice_issued_client_contractor as (
    select externalid
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like '%INVOICE_ISSUED_CLIENT_CONTRACTOR%'
),

invoice_issued_client_contractor_agg as (
    select
        'invoice_issued_client_contractor' as event_type,
        IFF(nsd.externalid is not NULL, TRUE, FALSE) as is_migrated,
        COUNT(invoice_issued_client_contractor.externalid)
    from invoice_issued_client_contractor
    left join
        netsuite_data_invoice_issued_client_contractor as nsd
        on
            nsd.externalid
            = CONCAT('INVOICE_ISSUED_CLIENT_CONTRACTOR:', invoice_issued_client_contractor.externalid)
    group by all
),card_contractor_withdrawal_request as (
    select w.id as externalid
    from deel_treasury.reconciliations as r
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is null
    inner join withdrawal as w on r.deelplatformid = w.id
    inner join transaction as t
        on
            w.internal_tx_id = t.id
            and t.deleted_at is null
    inner join profile as p on t.user_id = p.id
    where
        r.isreconciled
        and r.deelplatformtype = 'Withdrawal'
        and r.reconciliationengineclass = 'DeelCardReconciliation'
        and r.deletedat is null
        and ft.financialaccountid = 127
        and ft.direction = 'OUTGOING'
        and r.id > 0
        and ft.CREATEDAT = :daterange
    order by r.id asc
),

netsuite_data_card_contractor_withdrawal_request as (
    select externalid
    from netsuite2.transaction
    where
        externalid like '%CARD_CONTRACTOR_WITHDRAWAL_REQUEST%'
        and not _fivetran_deleted
),

card_contractor_withdrawal_request_agg as (
    select
        'card_contractor_withdrawal_request' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(card_contractor_withdrawal_request.externalid) as total
    from card_contractor_withdrawal_request
    left join
        netsuite_data_card_contractor_withdrawal_request as netsuite_data
        on
            netsuite_data.externalid
            = concat('CARD_CONTRACTOR_WITHDRAWAL_REQUEST:', card_contractor_withdrawal_request.externalid)
    group by all
),shield_deposit_refund as (
    select r.id as reconciliationid
    from
        deel_treasury.reconciliations as r
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is NULL
            and not ft._fivetran_deleted
    inner join deel_public.withdrawal as w
        on
            r.deelplatformid = w.id
            and r.deelplatformtype = 'Withdrawal'
            and w.purpose = 'client_refund'
            and not w._fivetran_deleted
    -- refund is a receipt
    inner join deel_public.transaction as t on w.internal_tx_id = t.id
    inner join deel_public.invoice as refund_receipt
        on refund_receipt.id::text = t.item_id::text
        -- using refund receipt get to the refund invoice
        and refund_receipt.deleted_at is NULL
    inner join deel_public.invoice as refund_invoice
        on refund_invoice.root_invoice_id = refund_receipt.id
        -- using refund_for we get to the deposit invoice for CLIENT side.
        and refund_invoice.deleted_at is NULL
    inner join deel_public.invoice as msa_i
        on msa_i.id = refund_invoice.refund_for
        -- using hourly reports we go to the CONTRACTOR side for the client
        and msa_i.deleted_at is NULL
    inner join deel_public.hourly_report as hr on msa_i.id = hr.invoice_id
    inner join deel_public.invoice as contractor_invoice
        on
            hr.shield_source_invoice_id = contractor_invoice.id
            and contractor_invoice.deleted_at is NULL -- We join with shield_deposit_refund on the contract id to check if there is deposit refund for that contract.
    inner join
        deel_public.shield_deposit_refunds as sdr
        on contractor_invoice.contract_id = sdr.contract_id
    inner join
        deel_public.legalentities as le
        on refund_invoice.recipient_legal_entity_id = le.id
    inner join
        deel_treasury.financial_accounts as fa
        on ft.financialaccountid = fa.id
    where
        r.isreconciled
        and contractor_invoice.type = 'SHIELD_DEPOSIT'
        and sdr.refund_status = 'PAID'
        and r.deletedat is NULL
        and not r._fivetran_deleted
        AND FT.createdat = :daterange
),

netsuite_data_shield_deposit_refund as (
    select
        je.id,
        je.externalid,
        je.custbodytms_reconciliation_id as reconciliation_id
    from
        netsuite2.transaction as je
    where
        not je._fivetran_deleted
        and je.externalid like '%SHIELD_DEPOSIT_REFUND%'
        and je.custbodytms_reconciliation_id is not NULL
        and not je.isreversal
        and je.reversaldate is NULL
),

shield_deposit_refund_agg as (
    select
        'shield_deposit_refund' as event_type,
        iff(netsuite_data_shield_deposit_refund.id is not NULL, TRUE, FALSE)
            as is_migrated,
        count(distinct shield_deposit_refund.reconciliationid)
    from
        shield_deposit_refund
    left join
        netsuite_data_shield_deposit_refund
        on
            netsuite_data_shield_deposit_refund.reconciliation_id::text
            = reconciliationid::text
    group by all
),contractor_withdrawal_request as (
    with reconciliations as (
        select
            r.deelplatformid::text as externalid,
            r.id as reconid
        from deel_treasury.reconciliations as r
        inner join deel_treasury.financial_transactions as ft
            on
                r.id = ft.reconciliationid
                and ft.deletedat is null
                and ft.financialaccountid not in (127, 3108, 6192, 2285)
        inner join deel_treasury.financial_accounts as fa
            on
                ft.financialaccountid = fa.id
                and fa.deletedat is null
                and fa.netsuiteaccountid not in
                (
                    3272, 2718, 1533, 1528, 1489, 1505, 2446, 3273, 3872,
                    1502, 1503, 1513, 1515, 1540, 2679, 2872, 3171, 2459,
                    2873, 1493, 2677, 3449, 1496
                )
        inner join deel_treasury.deel_legal_entities as dle
            on fa.deellegalentityid = dle.id
        inner join withdrawal as w1
            on
                r.deelplatformid = w1.id
                and w1.purpose = 'contractor_payment'
        inner join transaction as t on w1.internal_tx_id = t.id
        inner join profile as pr on t.user_id = pr.id
        left join deel_payments.payment as p
            on
                p.client_ref = t.id::text
                and p.deleted_at is null
        where
            r.isreconciled
            and r.deletedat is null
            and (
                r.deelplatformtype = 'Withdrawal'
                and ft.direction = 'OUTGOING'
            )
            and ft.createdat = :daterange
            and r.id > 0
            and not r._fivetran_deleted
            and not ft._fivetran_deleted
    )

    select *
    from reconciliations
),

netsuite_data_contractor_withdrawal_request as (
    select
        custbodytms_reconciliation_id as reconciliation_id,
        REGEXP_SUBSTR(
            nt.externalid,
            '^CONTRACTOR_WITHDRAWAL_REQUEST:(.+)',
            1,
            1,
            'e'
        ) as check_fin_tran_id
    from netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversal is null
        and check_fin_tran_id is not null
),

contractor_withdrawal_request_agg as (
    select
        'contractor_withdrawal_request' as event_type,
        IFF(
            nsd1.check_fin_tran_id is null and nsd2.check_fin_tran_id is null,
            false,
            true
        ) as is_migrated,
        COUNT(rd.externalid)

    from contractor_withdrawal_request as rd
    left join
        netsuite_data_contractor_withdrawal_request as nsd1
        on rd.externalid = nsd1.check_fin_tran_id
    left join
        netsuite_data_contractor_withdrawal_request as nsd2
        on rd.reconid = nsd2.check_fin_tran_id
    where rd.externalid is not null
    group by all
),invoice_issued_internal_contractor as (
    with invoices as (
        select
            invoice.id::TEXT as "externalId",
            invoice.contractor_id::TEXT as "externalEntityId",
            invoice.currency as "currency",
            invoice.paid_at as "transactionDate",
            p.user_id as "userId",
            hp.organization_id as "organizationId",
            COALESCE(invoice.due_date, invoice.issued_at) as "dueDate",
            COALESCE(invoice.amount, 0)
            + COALESCE(invoice.adjustment, 0) as total
        from invoice
        inner join legalentities as le
            on
                invoice.recipient_legal_entity_id = le.id
                and le.organizationid = 3536
        inner join contract
            on
                invoice.contract_id = contract.id
                and contract.deleted_at is NULL
                and contract.contract_type in
                (
                    'time_invoice_issued_internal_contractord',
                    'ongoing_time_invoice_issued_internal_contractord',
                    'pay_as_you_go_time_invoice_issued_internal_contractord',
                    'payg_tasks', 'payg_milestones'
                )
        inner join profile as p on invoice.contractor_id = p.id
        inner join
            hris_profiles as hp
            on
                contract.hris_profile_id = hp.id
                and hp.organization_id = 3536
                and not hp._fivetran_deleted
        inner join invoice as ri
            on
                invoice.root_invoice_id = ri.id and ri.deleted_at is NULL
                and ri.shield_msa_invoice_id is NULL
        where
            invoice.deleted_at is NULL
            and invoice.status = 'paid'
            and invoice.contract_id > 0
            and invoice.amount > 0
            and invoice.root_invoice_id is not NULL
            AND invoice.PAID_AT = :daterange
    )

    select *
    from invoices
),

netsuite_invoice_issued_internal_contractor_invoice_issued_internal_contractor as (
    select externalid
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like '%INVOICE_ISSUED_INTERNAL_CONTRACTOR%'
),

invoice_issued_internal_contractor_agg as (
    select
        'invoice_issued_internal_contractor' as event_type,
        IFF(
            netsuite_invoice_issued_internal_contractor_invoice_issued_internal_contractor.externalid is not NULL,
            TRUE,
            FALSE
        ) as is_migrated,
        COUNT(*)
    from invoice_issued_internal_contractor
    left join
        netsuite_invoice_issued_internal_contractor_invoice_issued_internal_contractor
        on
            netsuite_invoice_issued_internal_contractor_invoice_issued_internal_contractor.externalid
            = CONCAT('INVOICE_ISSUED_INTERNAL_CONTRACTOR:', invoice_issued_internal_contractor."externalId")
    group by all
),nium_card_contractor_reversal as (
    select r.id::text as externalid
    from deel_treasury.reconciliations as r
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is null
    inner join transaction as t on r.deelplatformid = t.id
    inner join deel_cards.transactions as ct on t.deel_card_tx_id = ct.id
    inner join
        deel_cards.users as u
        on ct.userid = u.id and u.serviceid = 4 and u.deletedat is null
    inner join profile as p on p.id = u.reference::int
    where
        r.isreconciled
        and r.deelplatformtype = 'Transaction'
        and r.reconciliationengineclass = 'DeelCardRefundReconciliation'
        and r.deletedat is null
        and ft.direction = 'INCOMING'
        and ft.financialaccountid in (127, 3108, 6192, 2285)
        and ft.CREATEDAT = :daterange
        and r.id > 0

    order by r.id asc
),

netsuite_nium_card_contractor_reversal as (
    select externalid
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like '%NIUM_CARD_CONTRACTOR_REVERSAL%'
),

nium_card_contractor_reversal_agg as (
    select
        'nium_card_contractor_reversal' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(nium_card_contractor_reversal.externalid)
    from nium_card_contractor_reversal
    left join
        netsuite_nium_card_contractor_reversal as netsuite_data
        on
            netsuite_data.externalid
            = concat('NIUM_CARD_CONTRACTOR_REVERSAL:', nium_card_contractor_reversal.externalid)
    group by all
),early_payout_fee as (
    select tx.id::text as externalid
    from transaction as tx
    inner join profile as p on tx.user_id = p.id
    where
        tx.deleted_at is null
        and tx.transaction_type = 'pay_out'
        and tx.contract_id = -204
        and p.profile_type = 'contractor'
        and tx.id > 0
        and tx.created_at = :daterange
    order by tx.id asc
),

netsuite_early_payout_fee as (
    select externalid
    from netsuite2.transaction
    where not _fivetran_deleted and externalid like '%EARLY_PAYOUT_FEE%'
),

early_payout_fee_agg as (
    select
        'early_payout_fee' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(*)

    from early_payout_fee
    left join
        netsuite_early_payout_fee as netsuite_data
        on
            netsuite_data.externalid = concat('EARLY_PAYOUT_FEE:', early_payout_fee.externalid)
    group by all
),
card_contractor_withdrawal as (
    select r.id as externalid
    from deel_treasury.reconciliations as r
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is null
    inner join withdrawal as w on r.deelplatformid = w.id
    inner join transaction as t
        on
            w.internal_tx_id = t.id
            and t.deleted_at is null
    inner join profile as p on t.user_id = p.id
    where
        r.isreconciled
        and r.deelplatformtype = 'Withdrawal'
        and r.reconciliationengineclass = 'DeelCardReconciliation'
        and r.deletedat is null
        and ft.financialaccountid = 127
        and ft.direction = 'OUTGOING'
        and r.id > 0
        and ft.CREATEDAT = :daterange
    order by r.id asc
),

netsuite_data_card_contractor_withdrawal as (
    select externalid
    from netsuite2.transaction
    where
        externalid like '%CARD_CONTRACTOR_WITHDRAWAL_PAYMENT%'
        and not _fivetran_deleted
),

card_contractor_withdrawal_agg as (
    select
        'nium_card_contractor_withdrawal' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(card_contractor_withdrawal.externalid)
    from card_contractor_withdrawal
    left join
        netsuite_data_card_contractor_withdrawal as netsuite_data
        on
            netsuite_data.externalid
            = concat('CARD_CONTRACTOR_WITHDRAWAL_PAYMENT:', card_contractor_withdrawal.externalid)
    where netsuite_data.externalid is null
    group by all
),invoice_issued_vendor as (
    with invoices as (
        select
            invoice.id::text as externalid,
            invoice.contract_id,
            p.user_id as userid
        from
            invoice
        inner join profile as p on invoice.contractor_id = p.id
        inner join legalentities as le
            on
                invoice.recipient_legal_entity_id = le.id
                and le.organizationid = 72564
        where
            invoice.deleted_at is null
            and invoice.status = 'paid'
            and invoice.contract_id > 0
            and invoice.amount > 0
            and invoice.root_invoice_id is not null
            and invoice.PAID_AT = :daterange
            and invoice.recipient_legal_entity_id = 58878
            and invoice.id > 0
    ),

    hris_data as (
        select
            con.id,
            case
                when _prof.organization_id = 3536 then 'deel'
                else 'suppliers'
            end as org_type
        from
            hris_profiles as _prof
        inner join (
            select
                prof.id,
                min(hos.organization_id) as organization_id
            from
                hris_positions as pos
            inner join
                hris_profiles as prof
                on pos.hris_profile_id = prof.oid and not prof._fivetran_deleted
            inner join
                hris_teams as ht
                on pos.hris_team_id = ht.id and not ht._fivetran_deleted
            inner join
                hris_org_structures as hos
                on
                    ht.hris_org_structure_id = hos.id
                    and not hos._fivetran_deleted
            where
                not pos._fivetran_deleted
                and hos.organization_id in (3536, 72564)
                and hos.name in (
                    'Finance Department', 'Department', 'Org Department'
                )
            group by
                1
        ) as deel_profiles on _prof.id = deel_profiles.id
        inner join contract as con on deel_profiles.id = con.hris_profile_id
    )

    select invoices.externalid
    from
        invoices
    left join hris_data on invoices.contract_id = hris_data.id
    where
        hris_data.org_type = 'suppliers'
),

netsuite_data_invoice_issued_vendor as (
    select externalid
    from
        netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like 'INVOICE_ISSUED_VENDOR:%'
),

invoice_issued_vendor_agg as (
    select
        'invoice_issued_vendor' as event_type,
        iff(
            netsuite_data_invoice_issued_vendor.externalid is not null,
            true,
            false
        ) as is_migrated,
        count(invoice_issued_vendor.externalid)
    from
        invoice_issued_vendor
    left join netsuite_data_invoice_issued_vendor
        on netsuite_data_invoice_issued_vendor.externalid = concat(
            'INVOICE_ISSUED_VENDOR:',
            invoice_issued_vendor.externalid
        )
    group by all
),nium_prefund as (
    select sender_recon.id as externalid
    from deel_treasury.reconciliations as sender_recon
    inner join deel_treasury.reconciliations as receiver_recon
        on
            sender_recon.receiverid = receiver_recon.id
            and receiver_recon.deletedat is null
    inner join deel_treasury.financial_transactions as sender_tx
        on
            sender_recon.id = sender_tx.reconciliationid
            and sender_tx.deletedat is null
    inner join deel_treasury.financial_transactions as receiver_tx
        on
            receiver_recon.id = receiver_tx.reconciliationid
            and receiver_tx.deletedat is null
    inner join deel_treasury.financial_accounts as sender_account
        on
            sender_tx.financialaccountid = sender_account.id
            and sender_account.deletedat is null
    where
        receiver_tx.financialaccountid = 127
        and sender_recon.isreconciled
        and sender_recon.deletedat is null
        and receiver_recon.isreconciled
        and receiver_tx.description = 'Prefund'
        and sender_tx.CREATEDAT = :daterange
        and sender_recon.id > 0

    order by sender_recon.id asc
),

netsuite_data_nium_prefund as (
    select externalid
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like '%NIUM_PREFUND%'
),

nium_prefund_agg as (
    select
        'nium_prefund' as event_type,
        iff(nium_prefund.externalid is not null, true, false) as is_migrated,
        count(nium_prefund.externalid)

    from nium_prefund
    left join
        netsuite_data_nium_prefund as netsuite_data
        on netsuite_data.externalid = concat('NIUM_PREFUND:', nium_prefund.externalid)
    group by all
),
invoice_issued_shield_msa as (
    with old_query as (
        select invoice.id::text as externalid
        from
            invoice
        inner join invoice as ri
            on
                invoice.root_invoice_id = ri.id
                and ri.deleted_at is NULL
                and ri.shield_msa_invoice_id is not NULL
        inner join contract
            on
                invoice.contract_id = contract.id
                and contract.deleted_at is NULL
                and contract.contract_type in (
                    'time_invoice_issued_shield_msad',
                    'ongoing_time_invoice_issued_shield_msad',
                    'pay_as_you_go_time_invoice_issued_shield_msad',
                    'payg_tasks',
                    'payg_milestones'
                )
        where
            invoice.deleted_at is NULL
            and invoice.status = 'paid'
            and invoice.contract_id > 0
            and invoice.amount > 0
            and invoice.root_invoice_id is not NULL
            and invoice.id > 0
            AND coalesce(invoice.issued_at, invoice.created_at) = :daterange
            and invoice.type <> 'SHIELD_DEPOSIT'
        order by
            invoice.id asc
    ),

    new_query as (
        select invoice.id::text as externalid
        from
            invoice
        inner join hourly_report as hr
            on
                invoice.id = hr.shield_source_invoice_id
                and hr.deleted_at is NULL
                and hr.type in ('deposit', 'management_fee', 'shield_service')
        inner join contract
            on
                invoice.contract_id = contract.id
                and contract.deleted_at is NULL
                and contract.contract_type in (
                    'time_invoice_issued_shield_msad',
                    'ongoing_time_invoice_issued_shield_msad',
                    'pay_as_you_go_time_invoice_issued_shield_msad',
                    'payg_tasks',
                    'payg_milestones'
                )
        where
            invoice.deleted_at is NULL
            and invoice.status in ('paid', 'refunded')
            and invoice.contract_id > 0
            and invoice.amount > 0
            and invoice.id > 0
            AND coalesce(invoice.issued_at, invoice.created_at) = :daterange
            and invoice.type <> 'SHIELD_DEPOSIT'
        order by
            invoice.id asc
    )

    select *
    from
        old_query
    union all
    select *
    from
        new_query
),

invoice_issued_shield_msa_netsuite_data as (
    select
        externalid,
        journaltype
    from
        netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like '%INVOICE_ISSUED_SHIELD_MSA%'
),

invoice_issued_shield_msa_agg as (
    select
        'invoice_issued_shield_msa' as event_type,
        iff(netsuite_data.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(invoice_issued_shield_msa.externalid)
    from
        invoice_issued_shield_msa
    left join invoice_issued_shield_msa_netsuite_data as netsuite_data
        on netsuite_data.externalid = concat(
            'INVOICE_ISSUED_SHIELD_MSA:',
            invoice_issued_shield_msa.externalid
        )
    group by all
),card_ordered as (
    with reconciliations as (
        select r.id::text as externalid
        from deel_treasury.reconciliations as r
        inner join
            deel_treasury.financial_transactions as ft
            on r.id = ft.reconciliationid
        inner join deel_cards.cards as c on r.deelplatformid = c.id
        inner join
            deel_cards.users as u
            on c.userid = u.id and u.serviceid = 4 and u.deletedat is null
        inner join profile as p on p.id = u.reference::int
        where
            r.isreconciled
            and r.explanation in
            (
                'Deel Corporate Card delivery fee',
                'Deel Corporate New Card issuance fee'
            )
            and r.reconciliationengineclass = 'DeelCardFeeReconciliation'
            and r.deelplatformtype = 'Deel Card'
            and r.deletedat is null
            and ft.deletedat is null
            and ft.createdat = :daterange
            and r.id > 0
        order by r.id asc
    )

    select r.externalid
    from reconciliations as r
),

card_ordered_netsuite_data as (
    select externalid
    from netsuite2.transaction
    where not _fivetran_deleted and externalid like '%CARD_ORDERED%'
),

card_ordered_agg as (
    select
        'card_ordered' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(*)

    from card_ordered
    left join card_ordered_netsuite_data as netsuite_data
        on netsuite_data.externalid = concat('CARD_ORDERED:', card_ordered.externalid)
    group by all
),advance as (
    select
        t.id::text as externalid,
        t.amount as advanceamount,
        t.user_id::text as externalentityid,
        t.currency,
        t.created_at as transactiondate
    from transaction as t
    inner join profile as p on t.user_id = p.id
    where
        t.transaction_type = 'pay_in'
        and t.contract_id = -210
        and t.deleted_at is NULL
        and t.created_at = :daterange
),

netsuite_data_advance as (
    select externalid
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like 'ADVANCE:%'
),

advance_agg as (
    select
        'advance' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(advance.externalid)
    from advance
    left join
        netsuite_data_advance as netsuite_data
        on netsuite_data.externalid = concat('ADVANCE:', advance.externalid)
    group by all
),invoice_issued_client_shield as (
    with invoices as (
        select
            invoice.id as externalid,
            invoice.currency,
            invoice.paid_at as transactiondate,
            le.organizationid::text as externalentityid,
            PARSE_JSON(invoice.rates['rates']) as rates,
            COALESCE(invoice.amount, 0)
            + COALESCE(invoice.adjustment, 0) as total,
            COALESCE(invoice.due_date, invoice.issued_at) as duedate
        from invoice
        inner join contract
            on
                invoice.contract_id = contract.id
                and contract.deleted_at is null
                and contract.contract_type = 'shield_msa'
        inner join legalentities as le
            on
                invoice.recipient_legal_entity_id = le.id
                and le.organizationid not in (5295, 34305)
                and le.deletedat is null
        where
            invoice.deleted_at is null
            and invoice.status in ('paid', 'refunded')
            and invoice.contract_id > 0
            and invoice.amount > 0
            and invoice.root_invoice_id is not null
            AND invoice.paid_at = :daterange
            and invoice.id > 0
        order by invoice.id asc
    )

    select externalid::text as externalid
    from invoices
    group by 1
),

invoice_issued_client_shield_netsuite_data as (
    select *
    from netsuite2.transaction
    where not _fivetran_deleted
),

invoice_issued_client_shield_agg as (
    select
        'invoice_issued_client_shield' as event_type,
        IFF(netsuite_data.externalid is not null, true, false) as is_migrated,
        COUNT(invoice_issued_client_shield.externalid)
    from invoice_issued_client_shield
    left join invoice_issued_client_shield_netsuite_data as netsuite_data
        on
            netsuite_data.externalid
            = CONCAT('INVOICE_ISSUED_CLIENT_SHIELD:', invoice_issued_client_shield.externalid)
    group by all
),contractor_withdrawal as (
    with reconciliations as (
        select
            r.id as externalid
        from
            deel_treasury.reconciliations r
            join deel_treasury.financial_transactions ft on ft.reconciliationid = r.id
            and ft.deletedat is null
            and ft.financialaccountid not in (127, 3108, 6192, 2285)
            join deel_treasury.financial_accounts fa on ft.financialaccountid = fa.id
            and fa.deletedat is null
            and fa.netsuiteaccountid not in (
                3272,
                2718,
                1533,
                1528,
                1489,
                1505,
                2446,
                3273,
                3872,
                1502,
                1503,
                1513,
                1515,
                1540,
                2679,
                2872,
                3171,
                2459,
                2873,
                1493,
                2677,
                3449,
                1496
            )
            join DEEL_TREASURY.DEEL_LEGAL_ENTITIES dle on fa.DEELLEGALENTITYID = dle.id
            join withdrawal w1 on r.deelplatformid = w1.id
            and w1.purpose = 'contractor_payment'
            join transaction t on w1.internal_tx_id = t.id
            join profile pr on pr.id = t.user_id
            left join deel_payments.PAYMENT p on p.client_ref = t.id::text
            and p.deleted_at is null
        where
            r.isreconciled
            and r.DELETEDAT is null
            and (
                r.deelplatformtype = 'Withdrawal'
                and ft.direction = 'OUTGOING'
            )
            and ft.createdat = :daterange
            and r.id > 0
            and not r._FIVETRAN_DELETED
            and not ft._FIVETRAN_DELETED
        UNION
        select
            r.id as externalid
        from
            deel_treasury.reconciliations r
            join deel_treasury.reconciliations outgoing_r on outgoing_r.receiverid = r.id
            and outgoing_r.isreconciled
            and outgoing_r.deletedat is null
            and outgoing_r.deelplatformtype = 'Withdrawal'
            and outgoing_r.deelplatformid is not null
            join deel_treasury.financial_transactions outgoing_ft on outgoing_ft.reconciliationid = outgoing_r.id
            and outgoing_ft.deletedat is null
            and outgoing_ft.financialaccountid <> 127
            and outgoing_ft.createdat = :daterange
            and outgoing_ft.direction = 'OUTGOING'
            join deel_treasury.financial_transactions ft on ft.reconciliationid = r.id
            and ft.deletedat is null
            and ft.financialaccountid <> 127
            join deel_treasury.financial_accounts fa on ft.financialaccountid = fa.id
            and fa.deletedat is null
            and fa.netsuiteaccountid not in (
                3272,
                2718,
                1533,
                1528,
                1489,
                1505,
                2446,
                3273,
                3872,
                1502,
                1503,
                1513,
                1515,
                1540,
                2679,
                2872,
                3171,
                2459,
                2873,
                1493,
                2677,
                3449,
                1496
            )
            join DEEL_TREASURY.DEEL_LEGAL_ENTITIES dle on fa.DEELLEGALENTITYID = dle.id
            join withdrawal w2 on outgoing_r.deelplatformid = w2.id
            and w2.purpose = 'contractor_payment'
            join transaction t on w2.internal_tx_id = t.id
            join profile pr on pr.id = t.user_id
            left join deel_payments.PAYMENT p on p.client_ref = t.id::text
            and p.deleted_at is null
        where
            r.isreconciled
            and r.DELETEDAT is null
            and (
                ft.direction = 'INCOMING'
                and r.type = 'Returned'
                and outgoing_r.id is not null
                and outgoing_ft.id is not null
            )
            and ft.createdat >= '2024-04-01'
            AND ft.createdat < '2024-07-01'
            and r.id > 0
            and not r._FIVETRAN_DELETED
            and not ft._FIVETRAN_DELETED
        order by
            externalid asc
    )
    SELECT
        *
    FROM
        reconciliations r
),
netsuite_data_contractor_withdrawal as (
    SELECT
        coalesce(
            REGEXP_SUBSTR(
                nt.externalid,
                '^CONTRACTOR_WITHDRAWAL_FAILED_PAYMENT:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^INTERNAL_CONTRACTOR_WITHDRAWAL:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^INTERNAL_VENDOR_WITHDRAWAL:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CONTRACTOR_WITHDRAWAL:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CONTRACTOR_WITHDRAWAL_PAYMENT:(.+)',
                1,
                1,
                'e'
            )
        ) AS check_fin_tran_id,
        custbodytms_reconciliation_id as reconciliation_id
    FROM
        NETSUITE2.TRANSACTION nt
    where
        not nt._fivetran_deleted
        and nt.reversal is null
        and check_fin_tran_id is not null
),
contractor_withdrawal_agg as (
    SELECT
    'contractor_withdrawal' as event_type,
    iff(nsd.reconciliation_id is not null, true, false) as is_migrated,
    COUNT(rd.externalid)
    FROM
        contractor_withdrawal rd
        LEFT JOIN netsuite_data_contractor_withdrawal nsd ON nsd.reconciliation_id::text = rd.externalid::text
    group by all
),invoice_paid_to_contractor as (
    select
        tx.id as externalid,
        tx.currency,
        tx.amount,
        tx.created_at as transactiondate,
        p.id as externalentityid,
        tx.item_id,
        (
            select COUNT(*)
            from eors as e
            where e.userid = p.id and (e.isdeel or e.isaffiliate)
        ) as deelaffeor_count
    from transaction as tx
    inner join profile as p on tx.user_id = p.id
    where
        tx.deleted_at is null
        and tx.transaction_type = 'pay_in'
        and tx.contract_id > 0
        and tx.created_at > '2023-01-01'
        and p.profile_type = 'contractor'
        and tx.id > 0
        and tx.CREATED_AT = :daterange
        and deelaffeor_count = 0
        and not tx._fivetran_deleted
    order by tx.id asc
),

netsuite_data_invoice_paid_to_contractor as (
    select
        nt.id,
        nt.externalid,
        COALESCE(
            REGEXP_SUBSTR(
                nt.externalid, '^INVOICE_PAID_TO_CONTRACTOR:(.+)', 1, 1, 'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^INVOICE_PAID_TO_INTERNAL_CONTRACTOR:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid, '^INVOICE_PAID_TO_VENDOR:(.+)', 1, 1, 'e'
            )
        ) as transaction_id
    from netsuite2.transaction as nt
    inner join netsuite2.customlist93 as jt on nt.custbody_deel_je_type = jt.id
    where
        not nt._fivetran_deleted
        and nt.createddate >= '2024-01-01'
        and jt.name in (
            'INVOICE_PAID_TO_INTERNAL_CONTRACTOR',
            'Invoice Paid to Contractor',
            'INVOICE_PAID_TO_VENDOR'
        )
),

invoice_paid_to_contractor_agg as (
    select
        'invoice_paid_to_contractor' as event_type,
        iff(netsuite_data.id is null, true, false) as is_migrated,
        count(*)

    from invoice_paid_to_contractor
    left join
        netsuite_data_invoice_paid_to_contractor as netsuite_data
        on invoice_paid_to_contractor.externalid = netsuite_data.transaction_id
    group by all
),

                    unioned as (
                        select 'contractor' as event_category, * from advance_repayment_agg union all select 'contractor' as event_category, * from invoice_issued_client_contractor_agg union all select 'contractor' as event_category, * from card_contractor_withdrawal_request_agg union all select 'contractor' as event_category, * from shield_deposit_refund_agg union all select 'contractor' as event_category, * from contractor_withdrawal_request_agg union all select 'contractor' as event_category, * from invoice_issued_internal_contractor_agg union all select 'contractor' as event_category, * from nium_card_contractor_reversal_agg union all select 'contractor' as event_category, * from early_payout_fee_agg union all select 'contractor' as event_category, * from card_contractor_withdrawal_agg union all select 'contractor' as event_category, * from invoice_issued_vendor_agg union all select 'contractor' as event_category, * from nium_prefund_agg union all select 'contractor' as event_category, * from invoice_issued_shield_msa_agg union all select 'contractor' as event_category, * from card_ordered_agg union all select 'contractor' as event_category, * from advance_agg union all select 'contractor' as event_category, * from invoice_issued_client_shield_agg union all select 'contractor' as event_category, * from contractor_withdrawal_agg union all select 'contractor' as event_category, * from invoice_paid_to_contractor_agg
                    )
                    select * from unioned
                    order by 1, 2
                