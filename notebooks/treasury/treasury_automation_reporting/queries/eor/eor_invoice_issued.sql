base as (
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

netsuite_base_eor_invoice_issued as (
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

agg as (
    select
        'eor_invoice_issued' as event_type,
        IFF(netsuite_base_eor_invoice_issued.id is not NULL, TRUE, FALSE)
            as is_migrated,
        COUNT(*)
    from base
    left join
        netsuite_base_eor_invoice_issued
        on base.externalid = netsuite_base_eor_invoice_issued.invoice_id
    group by all
),