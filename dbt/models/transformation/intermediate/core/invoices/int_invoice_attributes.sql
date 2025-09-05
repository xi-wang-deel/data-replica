-- int_invoice_attributes

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly']
  )
}}

-- Adding logic to get contract type attributes for invoices in this model, to join whenever needed

with base_invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_payment_statements'),
        ref('int_credit_notes'),
        ref('int_refund_statements')
    ]) }} -- noqa
),

invoices as (
    select
        invoice_id,
        invoice_oid,
        organization_id,
        parent_invoice_id,
        organization_payment_terms_id,
        contract_id,
        description,
        type,
        is_parent_invoice,
        contractor_profile_id,
        profile_id,
        amount,
        amount_usd,
        beneficiary_provider,
        payment_method,
        payment_method_type,
        payment_amount,
        fee_credit_applied,
        status,
        due_date,
        paid_at,
        issued_at,
        money_received_at,
        organization_payment_terms_id is not null as is_net_payment_terms,
        automation_rule_id,
        iff(is_parent_invoice, invoice_id, parent_invoice_id) as consolidated_invoice_id,
        shield_shielded_status,
        domain,
        contract_type,
        is_paid_to_contractor,
        processed_at
    from base_invoices
),

shield_contracts as (
    select contract_id
    from {{ ref('stg_deel_public__shield_contracts') }}
),

contracts as (
    select
        c.contract_id,
        c.contract_oid,
        c.contractor_profile_id,
        c.client_profile_id,
        c.team_id,
        c.name,
        c.contract_type,
        c.contract_type_main,
        coalesce(scs.contract_id is not null, false) as is_contract_shielded
    from {{ ref('stg_deel_public__contract') }} as c
        left join shield_contracts as scs
            on c.contract_id = scs.contract_id
),

pro_rata_calculation as (
    select
        invoice_id,
        sum(total) as pro_rata
    from {{ ref('stg_deel_public__hourly_report') }}
    where type in ('pro_rata')
    group by 1
),

eor_invoice_line_item_check as (
    select
        invoice_id,
        max(coalesce(type = 'management_fee', false)) as is_management_fee,
        round(sum(case when type = 'management_fee' then total end), 2) as management_fee_amount
    from {{ ref('stg_deel_public__hourly_report') }}
    group by 1
),

deel_fees_related_contract_id as (
    select distinct
        i.invoice_id,
        case
            when
                i.contract_id in ('-207', '-208')
                then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as saas_fees_contract_oid,
        case
            when
                i.contract_id in ('-214')
                then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as equipment_fees_contract_oid,
        case
            when
                i.contract_id in ('-215')
                then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as dpa_fees_contract_oid,
        case
            when
                i.contract_id in ('-217')
                then substring(i.description, position('from Payment', i.description) + 14, position('from Payment', i.description) + 21)
        end as outstanding_balance_payment_id,
        case
            when
                i.contract_id in ('-221')
                then substring(i.description, position('for contract', i.description) + 13, position('for contract', i.description) + 21)
        end as premium_fees_contract_oid,

        coalesce(saas_fees_contract_oid, equipment_fees_contract_oid, dpa_fees_contract_oid, premium_fees_contract_oid, cs.contract_oid)
            as transformed_contract_oid
    from
        invoices as i
        left join contracts as cs
            on i.contract_id = cs.contract_id
    where i.contract_id in ('-207', '-208', '-214', '-215', '-217', '-221')
),

eor_invoices as (
    select i.invoice_id
    from
        invoices as i
        left join contracts as c
            on i.contract_id = c.contract_id
    where
        c.contract_type in ('eor', 'employee')
        or i.type in ('EOR_DEPOSIT', 'EOR_FIRST_PAYMENT', 'EOR_TAX_RULING', 'EOR_TERMINATION_OFFCYCLE', 'EOR_MANAGEMENT_FEE')
),

early_payout_transaction as (
    select
        i.invoice_id,
        sum(t.amount) as early_payout_fee
    from
        {{ ref('stg_deel_public__transactions') }} as t
        left join invoices as i
            on try_to_number(t.item_id) = i.invoice_id
    where
        t.contract_id = -204 -- early payout
        and t.transaction_type = 'pay_out'
        and t.deleted_at is null
    group by 1
),

-- in this cte we want to understand if a ps has alviere transactions related to it
-- since it might be possible that one ps has multiple alviere and non alviere transactions (latter excluded here),
-- we just take the method with the highest payment
alviere_transactions as (
    select
        ps.invoice_id,
        max_by(
            iff(
                ps.payment_method ilike '%alviere%',
                lower(ps.payment_method),
                coalesce(ps.beneficiary_provider, '')
                || coalesce(lower(pst.payment_method_vendor), '')
                || '_'
                || coalesce(lower(ps.payment_method), '')
            ),
            pst.payment_amount)
            as payment_method_custom,
        iff(payment_method_custom ilike '%alviere%', true, false) as is_alviere_transaction
    from invoices as ps
        left join {{ ref('stg_deel_client_payments__payment_statement_transactions') }} as pst
            on ps.consolidated_invoice_id = pst.payment_statement_id
    where
        ps.status in ('paid', 'processing')
        and pst.payment_amount > 0
        -- bringing in only alviere transactions, we can identify them in any of the three fields used below
        and (
            ps.payment_method ilike '%alviere%'
            or pst.payment_method_vendor ilike '%alviere%'
            or ps.beneficiary_provider ilike '%alviere%'
        )
    group by all
),

estimated_settlement_date as (
    select
        payment_statement_id,
        estimated_settlement_at
    from
        {{ ref('stg_deel_client_payments__payment_statement_transactions') }}
    where estimated_settlement_at is not null
),

client_balance_transactions as (
    select
        balance_transactions.item_id as invoice_id,
        abs(sum(balance_transactions.amount)) as client_balance_transactions_amount
    from
        {{ ref('stg_deel_public__client_balance_transactions') }} as balance_transactions
    where balance_transactions.type = 'PAYMENT'
    group by 1
),

-- CTE to for the perfect payment identification
invoice_transactions as (
    select
        invoices.invoice_id,
        itl.payments_transaction_id,
        invoice_transactions.amount,
        count(itl.payments_transaction_id) over (partition by invoices.invoice_id) as transactions_per_invoice_count
    from
        {{ ref('stg_deel_public__invoice_payments_transactions') }} as itl
        left join {{ ref('base_deel_payments__payment_transactions') }} as invoice_transactions
            on itl.payments_transaction_id = invoice_transactions.payment_transaction_id
        left join invoices
            on itl.invoice_id = invoices.invoice_id
    where invoice_transactions.type = 'INCOMING'
    group by 1, 2, 3
),

invoice_transactions_totals as (
    select
        invoice_id,
        payments_transaction_id,
        abs(amount) as invoice_transactions_amount --incoming transactions are negative, for the further calculations we need them positive
    from invoice_transactions
    where transactions_per_invoice_count = 1
    group by 1, 2, 3

    union all

    select
        invoice_id,
        invoice_id as payments_transaction_id,
        sum(abs(amount)) as invoice_transactions_amount --incoming transactions are negative, for the further calculations we need them positive
    from invoice_transactions
    where transactions_per_invoice_count > 1
    group by 1, 2
),

prepaid_billing_client_contracts as (
    select *
    from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
),

prepaid_billing_periods as (
    select *
    from {{ ref('stg_deel_public__prepaid_billing_periods') }}
),

prepaid_billing_names as (-- this logic is from Juliano and this model ANALYTICS.rpt_commissions.rpt_sales_crediting_bookings_original
    select
        bp.invoice_id,
        cc.prepaid_billing_client_contract_id,
        cc.billing_frequency,
        cc.created_at as contract_created_at,
        cc.start_date::date as contract_start_date,
        cc.end_date::date as contract_end_date,
        bp.start_date::date as installment_start_date,
        bp.end_date::date as installment_end_date,
        datediff('year', cc.start_date, cc.end_date) as contract_length_years,
        floor(datediff('month', cc.start_date::date, bp.start_date::date) / 12 + 1) as installment_year,
        dense_rank() over (partition by cc.prepaid_billing_client_contract_id order by bp.start_date) as installment_period
    from prepaid_billing_client_contracts as cc
        inner join prepaid_billing_periods as bp
            on cc.prepaid_billing_client_contract_id = bp.prepaid_billing_client_contract_id
    where bp.invoice_id is not null
),

contract_po_number as (
    select
        ccf.contract_id,
        max_by(ccf.value, ccf.created_at) as po_number
    from {{ ref('stg_deel_public__contract_custom_fields') }} as ccf
        left join {{ ref('stg_deel_public__custom_fields') }} as cf on ccf.custom_field_id = cf.custom_field_id
    where cf.name = 'Purchase Order Number'
    group by 1
),

one_off_invoice as (
    select
        invoice_id,
        due,
        type
    from {{ ref('stg_deel_public__off_cycles') }}
),

gp_one_off_invoice as (
    select
        invoice_id,
        reason
    from {{ ref('stg_deel_public__gp_one_off_invoices') }}
),

service_reports as (
    select
        invoice_id,
        period_id,
        type,
        amount
    from {{ ref('stg_deel_public__service_reports') }}
),

saas_fee_service_report as (
    select
        invoice_id,
        period_id
    from service_reports
    where type = 'saas_per_contract'
    qualify row_number() over (partition by invoice_id order by period_id desc) = 1
),

one_off_tool_invoices_service_period as (
    select
        i.invoice_id,
        max(to_date(sr.period_id, 'YYYY-MM')) as one_off_tool_invoice_service_period_date
    from invoices as i
        left join service_reports as sr
            on i.invoice_id = sr.invoice_id
    where
        -- contract id for invoices created using the one off tool
        i.contract_id = -233
    group by 1
),

-- this cte introduces billing service data to track Pricing&Billing OKRs
billing_service as (
    select
        invoices.invoice_oid,
        invoices.billing_type,
        invoices.cycle_identifier,
        settings.scope
    from {{ ref('stg_deel_billing__fee_billing_invoices') }} as invoices
        left join {{ ref('stg_deel_billing__fee_billing_settings') }} as settings
            on invoices.fee_billing_setting_id = settings.billing_setting_id
),

payment_statement_failure_reason as (
    select
        invoice_oid,
        payload_type,
        payload_action,
        failure_code,
        failure_description,
        payload
    from {{ ref('stg_deel_public__payment_provider_webhooks') }}
    where (
        payload['type'] in ('charge.failed', 'charge.dispute.created')
        or payload['action'] in ('failed', 'cancelled', 'charged_back', 'customer_approval_denied')
        or payload['status'] in ('FAILED')
    )
    qualify row_number() over (partition by invoice_oid order by updated_at desc) = 1
),

eor_gp_payout_status as (
    select
        i.invoice_id,
        max(pr.status) as eor_payout_status,
        max(gp_pr.status) as gp_payout_status
    from invoices as i
        left join {{ ref('int_invoice_payroll_mapping') }} as im
            on i.invoice_id = im.invoice_id
        left join {{ ref('int_payment_requests') }} as pr
            on
                im.payroll_event_id = pr.payroll_event_id
                and pr.status in ('SUCCEEDED', 'PENDING')
        left join {{ ref('stg_deel_public__payroll_funding') }} as pf
            on i.invoice_id = pf.funding_invoice_id
        left join {{ ref('int_payment_requests') }} as gp_pr
            on
                pf.payroll_event_external_id = gp_pr.payroll_event_id
                and pr.status in ('SUCCEEDED', 'PENDING')
    where i.amount > 0
    group by all
),

peo_payment_request_status as (
    select
        i.invoice_id,
        pp.status as peo_payout_status
    from {{ ref('stg_deel_payments__payment_packages') }} as pp
        left join {{ ref('stg_deel_employment__payroll_events_to_payment_packages') }} as petpp
            on pp.client_ref = petpp.payment_package_client_ref
        left join {{ ref('stg_deel_public__payroll_funding') }} as pf
            on petpp.payroll_event_id = pf.payroll_event_external_id
        left join invoices as i
            on pf.funding_invoice_id = i.invoice_id
    where
        i.amount > 0
        and i.type ilike '%peo%'
        and pp.status in ('PENDING', 'SUCCEEDED')
),

-- this way allows us to calculate DBC for invoices post april 2025
dbc_used_hourly_report as (
    select
        invoice_id,
        abs(sum(total_usd)) as prepaid_billing_credits_amount_usd
    from {{ ref('int_hourly_report') }}
    where type = 'prepaid_billing'
    group by all
),

dbc_used_service_report as (
    select
        invoice_id,
        abs(sum(amount)) as prepaid_billing_credits_amount_usd
    from service_reports
    where
        type = 'prepaid_billing'
        and amount < 0 -- debit and credit reports have the same type, filtering only debit
    group by all
),

ic_hourly_report_details as (
    select
        i.invoice_id,
        coalesce(max(ic.is_auto_approved), false) as is_ic_auto_approved
    from invoices as i
        left join {{ ref('stg_deel_public__hourly_report') }} as hr
            on i.invoice_id = hr.invoice_id
        left join {{ ref('stg_deel_public__ic_hourly_report_details') }} as ic
            on hr.hourly_report_id = ic.hourly_report_id
    group by all
),

credit_attribution as (
    select
        invoice_id,
        listagg(credit_type) as credit_type,
        listagg(source) as source,
        sum(amount) as credits_amount_lc,
        sum(amount_usd) as credits_amount_usd,
        sum(coalesce(invoice_amount_lc, 0)) as invoice_amount_lc,
        sum(coalesce(invoice_amount_usd, 0)) as invoice_amount_usd
    from {{ ref('int_billing_credits_attribution') }}
    where invoice_id is not null
    group by all
),

credit_attribution_flags as (
    select
        ca.invoice_id,
        ca.credit_type,
        ca.source,
        ca.credits_amount_usd,
        ca.invoice_amount_usd,
        round(
            coalesce(coalesce(dbchr.prepaid_billing_credits_amount_usd, 0), coalesce(dbcsr.prepaid_billing_credits_amount_usd, 0)),
            0)
            as prepaid_billing_coalesced,
        abs(ca.invoice_amount_usd) - abs(ca.credits_amount_usd) as invoice_credit_amount_dif,
        iff((invoice_credit_amount_dif != 0 and ca.invoice_amount_usd != 0), true, false) as is_partially_paid_with_credits,
        -- in child invoices, amount can be 0 when an invoice is fully paid with credits
        iff((ca.credits_amount_usd != 0 and ca.invoice_amount_usd = 0) or invoice_credit_amount_dif = 0, true, false) as is_fully_paid_with_credits,
        iff(
            round(invoice_credit_amount_dif, 0) = 0 or prepaid_billing_coalesced = 0,
            ca.invoice_amount_usd,
            coalesce(ca.invoice_amount_usd + abs(ca.credits_amount_usd), 0))
            as original_invoice_amount_usd,
        iff(
            round(invoice_credit_amount_dif, 0) = 0 or prepaid_billing_coalesced = 0,
            ca.invoice_amount_lc,
            coalesce(ca.invoice_amount_lc + abs(ca.credits_amount_lc), 0))
            as original_invoice_amount_lc
    from credit_attribution as ca
        left join dbc_used_hourly_report as dbchr
            on ca.invoice_id = dbchr.invoice_id
        left join dbc_used_service_report as dbcsr
            on ca.invoice_id = dbcsr.invoice_id
),

invoice_contract_type_attributes as (
    select
        i.invoice_id,
        i.invoice_oid,
        i.organization_id,
        i.is_parent_invoice,
        i.contract_id,
        dfrci.transformed_contract_oid,
        iff(dfrci.saas_fees_contract_oid is not null, cs.contract_id, null) as saas_fees_contract_id,
        coalesce(cs_internal.contractor_profile_id, i.contractor_profile_id) as transformed_contractor_profile_id,
        coalesce(cs_internal.client_profile_id, i.profile_id) as transformed_client_profile_id,
        i.is_net_payment_terms,
        case
            when cs.contract_type in ('eor', 'eor_management_fee', 'eor_one_off_management_fee') then 'eor'
            when cs.contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks') then cs.contract_type
            when cs.contract_type in ('gp_client_agreement', 'global_payroll') then 'global_payroll'

            when cs.contract_type in ('peo') then cs.contract_type
            else 'others'
        end as invoice_contract_type,
        case
            when cs_internal.contract_type in ('eor', 'eor_management_fee', 'eor_one_off_management_fee') then 'eor'
            when
                cs_internal.contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks')
                then cs_internal.contract_type
            when cs_internal.contract_type in ('gp_client_agreement', 'global_payroll') then 'global_payroll'
            when cs_internal.contract_type in ('peo') then 'peo'
            else 'others'
        end as internal_invoice_contract_type,
        case
            when invoice_contract_type = 'others' and internal_invoice_contract_type != 'others' then internal_invoice_contract_type
            when internal_invoice_contract_type = 'others' and invoice_contract_type != 'others' then invoice_contract_type
            else 'others'
        end as final_invoice_contract_type,
        case
            when final_invoice_contract_type = 'eor' then 'eor'
            when final_invoice_contract_type = 'peo' then 'peo'
            when
                final_invoice_contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks')
                and cs.is_contract_shielded = true or cs_internal.is_contract_shielded = true
                then 'cor'
            when
                final_invoice_contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks')
                and coalesce(cs.is_contract_shielded, false) = false and coalesce(cs_internal.is_contract_shielded, false) = false
                then 'ic'
            when final_invoice_contract_type = 'global_payroll' and i.type in ('US_PAYROLL_FUNDING_STATEMENT', 'US_PAYROLL_FEE', 'US_PAYROLL')
                then 'usp'
            when final_invoice_contract_type = 'global_payroll' and i.type not in ('US_PAYROLL_FUNDING_STATEMENT', 'US_PAYROLL_FEE', 'US_PAYROLL')
                then 'gp'
            when i.type in ('PEO', 'PEO_FUNDING_STATEMENT') then 'peo'
            else final_invoice_contract_type
        end as primary_product_code,
        iff((i.contract_id > 0 or i.contract_id in (
            -226, -227, -228, -229, -232,
            -233, -235, -236, -241, -234,
            -242, -243, -250, -244, -246
        -- The list of contract_ids that supports current version of credit control dashboard in admin
        ))
        and (cs.is_contract_shielded or cs.contract_type not in (
        -- We do not cover ICs, because technically we do not pay to ICs in advance if client didn't make a payment to us
        -- So, for now, we assume that there is no debt
            'milestones',
            'time_based',
            'commission',
            'shield_msa'
        )), true, false) as is_covered_by_credit_control,
        iff(
            is_covered_by_credit_control = true, -- Applying logic only for covered by credit control invoices
            case
                when cs.is_contract_shielded = true then 'Shield' else coalesce(pc.product_category, pc2.product_category, 'Deel Fee')
            end, 'Unknown'
        ) as product_category_custom,
        iff(
            is_covered_by_credit_control = true,
            coalesce(ic.invoice_category, 'Deel Fee'), 'Unknown'
        ) as invoice_category,
        prc.pro_rata,
        (i.amount / nullif((i.amount + abs(prc.pro_rata)), 0)) as pro_rata_percentage,
        coalesce(eori.invoice_id is not null, false) as is_eor_invoice,
        lic.is_management_fee,
        lic.management_fee_amount,
        early_payout.early_payout_fee,
        coalesce(alv.is_alviere_transaction, false) as is_alviere_transaction,
        alv.payment_method_custom,
        case
            when i.payment_method_type = 'pull'
                then
                    datediff(
                        'day',
                        i.due_date,
                        coalesce(i.paid_at, current_timestamp)
                    )
            when i.payment_method_type = 'push' and i.is_net_payment_terms = false
                then
                    datediff(
                        'day',
                        i.due_date,
                        coalesce(i.money_received_at, current_timestamp)
                    )
            when i.payment_method_type = 'push' and i.is_net_payment_terms = true
                then
                    datediff(
                        'day',
                        coalesce(i.money_received_at, current_timestamp),
                        i.due_date
                    )
            else
                datediff(
                    'day',
                    i.due_date,
                    coalesce(i.money_received_at, current_timestamp)
                )
        end as days_since_due_date,
        case
            when i.payment_method_type = 'pull'
                then
                    datediff('day', i.paid_at, i.due_date)
            when i.payment_method_type = 'push'
                then
                    datediff('day', coalesce(i.money_received_at, i.paid_at), i.due_date)
        end as days_paid_before_due,
        -- coalescing because null means -> no paid at / money received at
        iff(coalesce(days_paid_before_due, -100) > 0, true, false) as is_paid_on_time,
        cbt.client_balance_transactions_amount,
        sum(i.payment_amount) over (partition by transactions_totals.payments_transaction_id) as total_payment_amount,
        transactions_totals.invoice_transactions_amount * i.payment_amount / total_payment_amount as invoice_transactions_amount,
        (
            round(i.payment_amount - coalesce(i.fee_credit_applied, 0) - coalesce(cbt.client_balance_transactions_amount, 0), 2)
            = round(invoice_transactions_amount, 2)
        )
        or invoice_transactions_amount is null as is_paid_with_correct_amount,
        coalesce(
            (i.automation_rule_id > 0 or i.automation_rule_id = -202)  -- automated  
            and days_paid_before_due >= 0  -- on-time  
            and is_paid_with_correct_amount = true, false
        ) as is_perfectly_paid_parent_invoice,
        pbn.prepaid_billing_client_contract_id,
        pbn.billing_frequency,
        pbn.contract_created_at,
        pbn.contract_start_date,
        pbn.contract_end_date,
        pbn.installment_start_date,
        pbn.installment_end_date,
        pbn.contract_length_years,
        pbn.installment_year,
        pbn.installment_period,
        -- Receivable Statuses - mirrors Client front-end, fields used by CSMs
        case
            when (
                i.status = 'processing'
                or (
                    i.status = 'pending'
                    and i.shield_shielded_status = 'processing'
                )
            )
            and i.contract_id > 0
            and i.amount > 0
                then 'processing'
            when
                i.status = 'pending'
                and i.shield_shielded_status = 'pending'
                and i.contract_id > 0
                and i.amount > 0
                and (
                    current_timestamp() <= i.due_date
                    or i.due_date is null
                )
                then 'pending'
            -- overdue if pending and past due date
            when
                i.status = 'pending'
                and i.shield_shielded_status = 'pending'
                and i.contract_id > 0
                and i.amount > 0
                and current_timestamp() > i.due_date then 'overdue'
        end as initial_receivable_status,
        case
            when cs.contract_type in ('shield_msa', 'gp_client_agreement') and initial_receivable_status in ('pending', 'overdue') then null
            when cs.contract_type = 'gp_client_agreement' and initial_receivable_status = 'processing' then null
            else initial_receivable_status
        end as receivable_status,
        iff(i.contract_id < 0, cs.name, i.contract_type) as custom_contract_type,
        case
            when invoice_category = 'Unknown' and i.contract_id > 0 then 'Work'
            when i.contract_id < 0 then 'Fee'
            when custom_contract_type = 'eor' and i.type = 'PAYMENT' then 'Work'
            when product_category_custom = 'EOR' and i.type != 'PAYMENT' and invoice_category != 'Deposit' then 'Fee'
            when custom_contract_type = 'Background Check standalone payment contract' then 'Fee'
            when i.domain = 'HOFY_EQUIPMENT' then 'Fee'
            when invoice_category = 'Deel Fee' then 'Fee' else invoice_category
        end as invoice_categories,
        case
            when product_category_custom = 'Unknown' and i.domain = 'IC' then 'Contractor Payout'
            when i.type = 'PAYGROUP' then 'Paygroup'
            when i.type in ('PREPAID_BILLING', 'PREPAID_BILLING_FUNDING_STATEMENT') then 'Prepaid Billing'
            when i.type in ('PREPAID_BILLING_FUNDING_STATEMENT', 'PREPAID_FUNDING_STATEMENT') then 'Prepaid Funding'
            when i.type in ('IMPLEMENTATION_DELAY') then 'Implementation Delay'
            when i.domain in ('HOFY_EQUIPMENT') then 'Hofy'
            when i.domain in ('SHIELD') then 'Shield'
            when product_category_custom = 'Unknown' then 'Other'
            else product_category_custom
        end as product_categories,
        case
            when invoice_categories = 'Work' then 'Payroll'
            when invoice_categories = 'Fee' then 'Fees'
            when invoice_categories = 'Deposit' then 'Deposit'
        end as pay_in_type,
        case
            when product_category_custom = 'EOR' and ps1.eor_payout_status is not null then 'Paid Out to Worker'
            when i.is_paid_to_contractor and pay_in_type = 'Payroll' then 'Paid Out to Worker'
            when product_category_custom = 'PEO' and ps2.peo_payout_status is not null then 'Paid Out to Worker'
            when product_category_custom = 'Global Payroll' and ps1.gp_payout_status is not null
                then 'Paid Out to Worker'
            when pay_in_type = 'Payroll' then 'Not Paid Out to Worker'
        end as payout_status,
        coalesce(invoice_po_number.po_number, contract_po_number.po_number) as po_number,
        gp_one_off_invoice.reason as gp_one_off_invoice_reason,
        one_off_invoice.invoice_id is not null as is_one_off_invoice,
        gp_one_off_invoice.invoice_id is not null as is_gp_one_off_invoice,
        to_date(sfsr.period_id, 'yyyy-mm') as saas_fees_service_report_period,
        ootisp.one_off_tool_invoice_service_period_date,
        billing_service.billing_type,
        billing_service.cycle_identifier as billing_service_cycle_identifier,
        billing_service.scope as billing_service_scope,
        billing_service.invoice_oid is not null as is_issued_via_billing_service,
        pa.settlement_invoice_id is not null as has_payment_adjustment,
        psfr.payload_type,
        psfr.payload_action,
        psfr.failure_code,
        psfr.failure_description,
        psfr.payload,
        coalesce(dbchr.prepaid_billing_credits_amount_usd, 0)
        + coalesce(dbcsr.prepaid_billing_credits_amount_usd, 0) as prepaid_billing_credits_amount_usd,
        ic_hr.is_ic_auto_approved,
        esd.estimated_settlement_at,
        datediff('day', esd.estimated_settlement_at, i.money_received_at) as days_received_before_estimated,
        ca.credit_type as credit_balance_type,
        ca.source as credit_source,
        coalesce(ca.credits_amount_usd, 0) as credits_amount_usd,
        coalesce(ca.invoice_credit_amount_dif, 0) as invoice_credit_amount_dif,
        coalesce(ca.is_fully_paid_with_credits, false) as is_fully_paid_with_credits,
        coalesce(ca.is_partially_paid_with_credits, false) as is_partially_paid_with_credits,
        coalesce(ca.original_invoice_amount_usd, i.amount_usd) as original_invoice_amount_usd,
        coalesce(ca.original_invoice_amount_lc, i.amount) as original_invoice_amount_lc

    from invoices as i
        left join deel_fees_related_contract_id as dfrci
            on i.invoice_id = dfrci.invoice_id
        left join contracts as cs_internal
            on dfrci.transformed_contract_oid = cs_internal.contract_oid
        left join contracts as cs
            on i.contract_id = cs.contract_id
        left join {{ ref('stg_deel_payments__product_category') }} as pc
            on
                cs.contract_type = pc.contract_type
                and i.is_parent_invoice = false
        -- Fall back to the invoice's type if its contract type is not conclusive
        left join {{ ref('stg_deel_payments__product_category') }} as pc2
            on
                i.type = pc2.contract_type
                and i.is_parent_invoice = false
        left join {{ ref('stg_deel_payments__invoice_category') }} as ic
            on
                i.type = ic.invoice_type
                and i.is_parent_invoice = false
        left join pro_rata_calculation as prc
            on i.invoice_id = prc.invoice_id
        left join eor_invoices as eori
            on i.invoice_id = eori.invoice_id
        left join eor_invoice_line_item_check as lic
            on i.invoice_id = lic.invoice_id
        left join early_payout_transaction as early_payout
            on i.invoice_id = early_payout.invoice_id
        left join alviere_transactions as alv
            on i.invoice_id = alv.invoice_id
        left join client_balance_transactions as cbt
            on i.invoice_id = cbt.invoice_id
        left join invoice_transactions_totals as transactions_totals
            on i.invoice_id = transactions_totals.invoice_id
        left join prepaid_billing_names as pbn
            on i.invoice_id = pbn.invoice_id
        left join contract_po_number
            on i.contract_id = contract_po_number.contract_id
        left join {{ ref('stg_deel_public__invoice_data_dumps') }} as invoice_po_number
            on i.invoice_id = invoice_po_number.invoice_id
        left join one_off_invoice as one_off_invoice
            on i.invoice_id = one_off_invoice.invoice_id
        left join gp_one_off_invoice as gp_one_off_invoice
            on i.invoice_id = gp_one_off_invoice.invoice_id
        left join saas_fee_service_report as sfsr
            on i.invoice_id = sfsr.invoice_id
        -- one off tool invoice service periods
        left join one_off_tool_invoices_service_period as ootisp
            on i.invoice_id = ootisp.invoice_id
        left join billing_service
            on i.invoice_oid = billing_service.invoice_oid
        left join {{ ref('stg_deel_public__payment_adjustment') }} as pa
            on i.invoice_id = pa.settlement_invoice_id
        left join payment_statement_failure_reason as psfr
            on i.invoice_oid = psfr.invoice_oid
        left join eor_gp_payout_status as ps1
            on i.invoice_id = ps1.invoice_id
        left join peo_payment_request_status as ps2
            on i.invoice_id = ps2.invoice_id
        left join dbc_used_hourly_report as dbchr
            on i.invoice_id = dbchr.invoice_id
        left join dbc_used_service_report as dbcsr
            on i.invoice_id = dbcsr.invoice_id
        left join ic_hourly_report_details as ic_hr
            on i.invoice_id = ic_hr.invoice_id
        left join estimated_settlement_date as esd
            on i.consolidated_invoice_id = esd.payment_statement_id
        left join credit_attribution_flags as ca
            on i.invoice_id = ca.invoice_id
),

final as (
    select
        -- IDs
        invoice_id,
        invoice_oid,
        organization_id,
        is_parent_invoice,
        contract_id,
        transformed_contract_oid,
        transformed_contractor_profile_id,
        transformed_client_profile_id,
        saas_fees_contract_id,
        prepaid_billing_client_contract_id,

        -- Strings
        invoice_contract_type,
        internal_invoice_contract_type,
        final_invoice_contract_type,
        primary_product_code,
        product_category_custom as product_category,
        invoice_category,
        payment_method_custom,
        billing_frequency,
        installment_year,
        installment_period,
        receivable_status,
        initial_receivable_status,
        po_number,
        gp_one_off_invoice_reason,
        billing_type,
        billing_service_cycle_identifier,
        billing_service_scope,
        payload_type,
        payload_action,
        failure_code,
        failure_description,
        product_categories,
        payout_status,
        invoice_categories,
        credit_balance_type,
        credit_source,

        -- Numerics
        pro_rata,
        pro_rata_percentage,
        early_payout_fee,
        client_balance_transactions_amount,
        contract_length_years,
        management_fee_amount,
        prepaid_billing_credits_amount_usd,
        credits_amount_usd,
        invoice_credit_amount_dif,
        original_invoice_amount_usd,
        original_invoice_amount_lc,

        -- Booleans
        is_eor_invoice,
        is_management_fee,
        is_alviere_transaction,
        is_net_payment_terms,
        is_paid_with_correct_amount,
        is_perfectly_paid_parent_invoice,
        is_one_off_invoice,
        is_gp_one_off_invoice,
        is_issued_via_billing_service,
        has_payment_adjustment,
        is_paid_on_time,
        is_ic_auto_approved,
        is_fully_paid_with_credits,
        is_partially_paid_with_credits,

        -- Dates
        days_since_due_date,
        days_paid_before_due,
        contract_start_date,
        contract_end_date,
        installment_start_date,
        installment_end_date,
        saas_fees_service_report_period,
        one_off_tool_invoice_service_period_date,
        days_received_before_estimated,

        -- Timestamps
        contract_created_at,
        estimated_settlement_at,

        -- Semi-structured data
        payload
    from invoice_contract_type_attributes
)

select *
from final
