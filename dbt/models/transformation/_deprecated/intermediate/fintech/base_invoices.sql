-- base_invoices.sql

{{ config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly', 'invoices', 'invoice_full_refresh'],
    snowflake_warehouse = 'TRANSFORMING_S',
    enabled = false
    )
}}

-- Just select * here since most, if not all, columns are used in this base model
with invoices as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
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

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

invoice_amt_conversion as (
    select
        i.invoice_id,
        i.contract_id,
        i.root_invoice_id,
        i.amount,
        round(i.exchange_fees[i.payment_currency], 2) as fx_exchange_fee_local_currency,
        iff(i.currency in ('USD', 'USDC'), 1, coalesce(i.currency_rates['rates'][i.currency], c.fx_rate))::numeric(38, 8) as conversion_rate,
        iff(i.payment_currency in ('USD', 'USDC'), 1, coalesce(i.currency_rates['rates'][i.payment_currency], c2.fx_rate))::numeric(38, 8)
            as payment_conversion_rate,
        i.amount / conversion_rate as amount_usd,
        i.payment_amount / payment_conversion_rate as payment_amount_usd,
        round(fx_exchange_fee_local_currency / conversion_rate, 2) as fx_exchange_fee_usd
    from
        invoices as i
        left join conversion as c
            on
                i.currency = c.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = c.conversion_date
        left join conversion as c2
            on
                i.payment_currency = c2.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = c2.conversion_date
),

-- importing CTE for shield contracts
shield_contracts as (
    select contract_id
    from {{ ref('stg_deel_public__shield_contracts') }}
),

-- importing CTE for contract stg file
contracts as (
    select
        c.contract_id,
        c.contract_oid,
        c.contractor_profile_id,
        c.client_profile_id,
        c.team_id,
        c.contract_type,
        c.contract_type_main,
        coalesce(scs.contract_id is not null, false) as is_contract_shielded
    from {{ ref('stg_deel_public__contract') }} as c
        left join shield_contracts as scs
            on c.contract_id = scs.contract_id
),

-- cte gets invoice id's for EOR contracts
eor_invoices as (
    select i.invoice_id
    from
        invoices as i
        left join contracts as c
            on i.contract_id = c.contract_id
    where
        c.contract_type in ('eor', 'employee')
        or i.type in ('EOR_DEPOSIT', 'EOR_FIRST_PAYMENT', 'EOR_TAX_RULING', 'EOR_TERMINATION_OFFCYCLE', 'EOR_MANAGEMENT_FEE')
), -- TODO: Do we need to EOR_MANAGEMENT_FEE to this in statement?

base_team as (
    select
        team_id,
        organization_id
    from {{ ref('base_team') }}
),

base_team_without_team_id as (
    select
        team_id,
        organization_id
    from base_team
    where team_id is null
),

-- These are the so-called NetX terms
-- We need the full history of these terms to know which payment terms were active ever
-- Ultimately, we want the payment term data for when the payment term was most recently ACTIVE (could be currently, or some time in the past)
most_recent_active_organization_payment_terms as (
    select
        id as organization_payment_terms_id,
        organization_id,
        description as netx_description,
        type as netx_type,
        days_until_payment_due as netx_days_until_payment_due
    from {{ ref('deel_public__organization_payment_terms_snapshot') }}
    where
        status = 'ACTIVE'
        and netx_type != 'NA'
    qualify row_number() over (partition by organization_payment_terms_id order by dbt_valid_from desc) = 1
),

service_reports as (
    select
        invoice_id,
        period_id,
        type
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

-- for invoices created using the one off tool, service periods for each line item *should* be the same
-- here we take the maximum service period per invoice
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

-- Parent invoices
invoice_root_ids as (
    -- child invoices
    select
        i.root_invoice_id as parent_invoice_id,
        i.invoice_id
    from invoices as i
    where
        i.is_parent_invoice = false
        and i.root_invoice_id is not null

    union all
    -- get parent id as root_invoice_id incase it has an associated payment_cycle
    select
        i.invoice_id as parent_invoice_id,
        i.invoice_id
    from invoices as i
    where i.is_parent_invoice = true
),

first_child_due_dates as (
    select
        ci.root_invoice_id,
        min(ci.due_date) as first_child_due_date
    from invoices as ci
    where ci.is_parent_invoice = false
    group by 1
),

parent_invoice_due_dates as (
    select
        i.parent_invoice_id,
        min(coalesce(pc.due_at, oc.due)) as first_due_date,
        max(pc.due_at) as last_due_date
    from
        invoice_root_ids as i
        left join {{ ref('stg_deel_public__invoices_payment_cycles') }} as ipc
            on i.invoice_id = ipc.invoice_id
        left join {{ ref('stg_deel_public__payment_cycle') }} as pc
            on ipc.payment_cycle_id = pc.payment_cycle_id
        left join one_off_invoice as oc
            on i.invoice_id = oc.invoice_id
    group by 1
),

-- Child invoices
child_invoice_due_dates as (
    select
        i.invoice_id,
        min(coalesce(pc.due_at, oc.due)) as first_due_date,
        max(pc.due_at) as last_due_date
    from
        invoices as i
        left join {{ ref('stg_deel_public__invoices_payment_cycles') }} as ipc
            on i.invoice_id = ipc.invoice_id
        left join {{ ref('stg_deel_public__payment_cycle') }} as pc
            on ipc.payment_cycle_id = pc.payment_cycle_id
        left join one_off_invoice as oc
            on i.invoice_id = oc.invoice_id
    where i.is_parent_invoice = false
    group by 1
),

-- CTE to for the perfect payment identification
invoice_transactions as (
    select
        invoices.invoice_id,
        invoice_transactions_lookup.payments_transaction_id,
        invoice_transactions.amount,
        count(invoice_transactions_lookup.payments_transaction_id) over (partition by invoices.invoice_id) as transactions_per_invoice_count
    from
        {{ ref('stg_deel_public__invoice_payments_transactions') }} as invoice_transactions_lookup
        left join {{ ref('base_deel_payments__payment_transactions') }} as invoice_transactions
            on invoice_transactions_lookup.payments_transaction_id = invoice_transactions.payment_transaction_id
        left join invoices as invoices
            on invoice_transactions_lookup.invoice_id = invoices.invoice_id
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

client_balance_transactions as (
    select
        balance_transactions.item_id as invoice_id,
        abs(sum(balance_transactions.amount)) as client_balance_transactions_amount
    from
        {{ ref('stg_deel_public__client_balance_transactions') }} as balance_transactions
    where balance_transactions.type = 'PAYMENT'
    group by 1
),

-- Early Payout logic for early payout amount fields
early_payout_transaction as (
    select
        t.transaction_id,
        i.invoice_id,
        t.amount as early_payout_fee
    from
        {{ ref('stg_deel_public__transactions') }} as t
        left join invoices as i
            on try_to_number(t.item_id) = i.invoice_id
    where
        t.contract_id = -204 -- early payout
        and t.transaction_type = 'pay_out'
        and t.deleted_at is null
),

parent_paid_invoice_number_per_client as (
    select
        i.invoice_id,
        count(case when i.status = 'paid' then 1 end) over (partition by i.profile_id) as number_of_paid_parent_invoice_per_client,
        min(i.paid_at) over (partition by i.profile_id order by i.invoice_id) as first_paid_date_per_client
    from invoices as i
    where
        i.is_parent_invoice = true
        and i.status = 'paid'
        and i.type != 'REFUND_STATEMENT' -- don't include parent refund statements
),

-- Deel Internal Fees aggregated by type
child_invoices_deel_fees_aggregated as (
    select
        pi.invoice_id,
        sum(case when ci.contract_id in ('-208', '-207') then ci.amount else 0 end) as total_saas_fee_local_currency,
        sum(case when ci.contract_id = -211 then ci.amount else 0 end) as total_custom_domain_fee_local_currency,
        sum(case when ci.contract_id = -214 then ci.amount else 0 end) as total_equipment_fee_local_currency,
        sum(case when ci.contract_id = -215 then ci.amount else 0 end) as total_dpa_fee_local_currency,
        sum(case when ci.contract_id = -217 then ci.amount else 0 end) as total_outstanding_balance_local_currency,
        sum(case when ci.contract_id = -221 then ci.amount else 0 end) as total_deel_premium_fee_local_currency,
        sum(case when ci.contract_id < 0 then ci.amount else 0 end) as total_deel_fees_local_currency,
        sum(case when ci.contract_id > 0 then ci.amount else 0 end) as total_contractor_services_local_currency,
        sum(case when ci.contract_id in ('-208', '-207') then ci.amount_usd else 0 end) as total_saas_fee_usd,
        sum(case when ci.contract_id = -211 then ci.amount_usd else 0 end) as total_custom_domain_fee_usd,
        sum(case when ci.contract_id = -214 then ci.amount_usd else 0 end) as total_equipment_fee_usd,
        sum(case when ci.contract_id = -215 then ci.amount_usd else 0 end) as total_dpa_fee_usd,
        sum(case when ci.contract_id = -217 then ci.amount_usd else 0 end) as total_outstanding_balance_usd,
        sum(case when ci.contract_id = -221 then ci.amount_usd else 0 end) as total_deel_premium_fee_usd,
        sum(case when ci.contract_id < 0 then ci.amount_usd else 0 end) as total_deel_fees_usd,
        round(sum(case when ci.contract_id > 0 then ci.amount_usd else 0 end), 2) as total_contractor_services_usd
    from
        invoices as pi
        left join invoice_amt_conversion as ci
            on pi.invoice_id = ci.root_invoice_id
    where pi.is_parent_invoice = true
    group by 1
),

-- Extracting the related contract oid from invoices for Deel Fees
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

-- This CTE is needed to have the correct contract_id on SaaS invoices (they have contract_id of -207, -208)
work_related_deel_fee as (
    select
        i.invoice_id,
        i.contract_id,
        i.issued_at,
        date_trunc('month', i.issued_at) as issued_month,
        cs.contract_id as saas_fees_contract_id,
        cs.contract_type as saas_fees_contract_type
    from
        invoices as i
        inner join deel_fees_related_contract_id as dfrci
            on i.invoice_id = dfrci.invoice_id
        inner join contracts as cs
            on dfrci.transformed_contract_oid = cs.contract_oid
    where dfrci.saas_fees_contract_oid is not null
),

pro_rata_calculation as (
    select
        invoice_id,
        sum(total) as pro_rata
    from {{ ref('stg_deel_public__hourly_report') }}
    where type in ('pro_rata')
    group by 1
),

eor_contracts_to_eors_legal_entity_ids as (
    select
        c.contract_id,
        e.legal_entity_id
    from {{ ref('stg_deel_public__eor_contracts') }} as c
        left join {{ ref('stg_deel_public_eor__eors') }} as e on c.eor_id = e.eor_id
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

-- cte to check if an invoice has a management fee or severance accrual line item
eor_invoice_line_item_check as (
    select
        invoice_id,
        max(coalesce(trim(description) ilike '%severance accrual%', false)) as is_severance_accrual,
        max(coalesce(type = 'management_fee', false)) as is_management_fee,
        round(sum(case when trim(description) ilike '%severance accrual%' then total end), 2) as severance_accrual_amount,
        round(sum(case when type = 'management_fee' then total end), 2) as management_fee_amount
    from {{ ref('stg_deel_public__hourly_report') }}
    group by all
),

credit_note_matching as (
    select
        i.invoice_id,
        i.amount,
        elic.severance_accrual_amount,
        elic.management_fee_amount,
        coalesce(round(abs(i.amount), 0) = round(elic.severance_accrual_amount, 0), false) as does_credit_note_amount_match_severance_accrual,
        coalesce(round(abs(i.amount), 0) = round(elic.management_fee_amount, 0), false) as does_credit_note_amount_match_mgmt_fee
    from invoices as i
        left join eor_invoice_line_item_check as elic
            on i.refund_for = elic.invoice_id
    where i.type = 'CREDIT_NOTE'
),

-- sequencing books data for constructing document label id string
most_recent_sequencing_books as (
    select
        invoice_id,
        max(sequencing_book_index) as sequencing_book_index,
        max_by(year, sequencing_book_index) as year,
        max_by(output_prefix, sequencing_book_index) as output_prefix
    from {{ ref('stg_deel_public__sequencing_books') }}
    where prefix = 'INV'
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

final as (
    select
        i.invoice_id,
        'https://admin.deel.network/invoices/single/' || i.invoice_id as admin_dash_link,
        i.contract_id,
        i.root_invoice_id as parent_invoice_id,
        i.is_parent_invoice,
        i.contractor_profile_id,
        i.profile_id as client_profile_id,
        i.transaction_id,
        i.contractor_tx_id,
        coalesce(i.team_id, root.team_id) as team_id, -- use the team id from the root invoice when null
        cs.team_id as contract_team_id,
        coalesce(i.organization_id, root.organization_id, t1.organization_id, t2.organization_id) as organization_id, -- use the root invoice team to get org when null, use org id field when team when null
        i.eor_team_id,
        i.payment_method_id,
        i.organization_payment_terms_id,
        i.reactivated_invoice_id,
        i.automation_rule_id,
        i.autopay_rule_id,
        i.invoice_oid,
        i.autopilot_root_invoice_id,
        i.recipient_legal_entity_id,
        i.moved_to_processing_by_user_id,
        coalesce(i.sender_legal_entity_id, eorsleids.legal_entity_id) as sender_legal_entity_id,
        i.proof_of_payment_file_id,
        i.shield_msa_invoice_id,

        i.user_rates,
        i.preserve,
        i.source_of_revenue,
        i.is_auto,
        i.skip_releasing_balance,
        i.is_sealed,
        i.shield_is_prepared,
        i.sharing_enabled,
        i.shield_exchange_fee,
        i.can_release_funds,
        i.skipped_reason,
        i.credit_reason,
        i.is_organization_payment,
        i.sub_total,
        i.total_tax,
        i.type,
        iff((i.contract_id > 0 or i.contract_id in (
            -226, -227, -228, -229, -232,
            -233, -235, -236, -241, -234,
            -242, -243, -250, -244, -246
        -- The list of contract_ids that supports current version of credit control dashboard in admin
        ))
        and (cs.is_contract_shielded or cs.contract_type not in (
        -- We don not cover ICs, because technically we do not pay to ICs in advance if client didn't make a payment to us
        -- So, for now, we assume that there is no debt
            'milestones',
            'time_based',
            'ongoing_time_based',
            'pay_as_you_go_time_based',
            'commission',
            'payg_milestones',
            'payg_tasks',
            'shield_msa'
        )), true, false) as is_covered_by_credit_control,
        iff(
            is_covered_by_credit_control = true, -- Applying logic only for covered by credit control invoices
            case
                when cs.is_contract_shielded = true then 'Shield' else coalesce(pc.product_category, pc2.product_category, 'Deel Fee')
            end, 'Unknown'
        ) as product_category,
        iff(
            is_covered_by_credit_control = true,
            coalesce(ic.invoice_category, 'Deel Fee'), 'Unknown'
        ) as invoice_category,
        i.status,
        i.domain,
        i.reconciliation_status,
        i.shield_shielded_status,
        gp_one_off_invoice.reason as gp_one_off_invoice_reason,
        i.amount,
        iac.conversion_rate as fx_rate,
        iac.payment_conversion_rate as fx_rate_payment,
        iac.amount_usd,
        iac.payment_amount_usd,
        i.payment_amount,
        i.actual_amount_paid,
        i.reconciled_amount,
        iac.fx_exchange_fee_local_currency,
        iac.fx_exchange_fee_usd,
        i.currency,
        i.payment_currency,
        i.exchange_fee,
        i.fee,
        i.deel_fee,
        i.payment_method_fees,
        i.payment_method,
        i.payment_method_type,
        i.external_transaction_id,
        i.approval_required_reason,
        coalesce(invoice_po_number.po_number, contract_po_number.po_number) as po_number,
        i.issued_at,
        i.paid_at,
        i.is_paid,
        case
            when one_off_invoice.type = 'NORMAL' then 'one_off'
            when one_off_invoice.type = 'NO_INVOICE' then 'internal_data'
            else 'cycle'
        end as admin_invoice_cycle_type,
        one_off_invoice.invoice_id is not null as is_one_off_invoice,
        gp_one_off_invoice.invoice_id is not null as is_gp_one_off_invoice,
        i.released_by_date,
        i.beneficiary_details,
        i.processed_at,
        i.money_received_at,
        i.payment_processed_at,
        i.period_end,
        i.period_start,
        i.is_early_paid,
        i.is_paid_to_contractor,
        i.is_written_off,
        i.adjustment,
        i.filename,
        i.ref,
        i.fee_credit_applied,
        sum(i.payment_amount) over (partition by transactions_totals.payments_transaction_id) as total_payment_amount,
        transactions_totals.invoice_transactions_amount * i.payment_amount / total_payment_amount as invoice_transactions_amount,
        balance_transactions.client_balance_transactions_amount,
        i.charge_back,
        i.terminate_contract_after_payment,
        i.is_payable_off_platform,
        i.description,
        i.cancellation_reason,
        i.cancelled_at,
        i.payment_fees,
        i.exchange_fees,
        i.currency_rates,
        i.fx_fees_params,
        i.created_at,
        i.updated_at,
        ootisp.one_off_tool_invoice_service_period_date,

        -- Billing service fields
        billing_service.billing_type,
        billing_service.cycle_identifier as billing_service_cycle_identifier,
        billing_service.scope as billing_service_scope,
        billing_service.invoice_oid is not null as is_issued_via_billing_service,

        -- Flags for Line Items on Invoice
        lic.is_severance_accrual,
        lic.is_management_fee,
        lic.severance_accrual_amount,
        lic.management_fee_amount,

        -- Booleans for matching line items to credit notes
        cnm.does_credit_note_amount_match_severance_accrual,
        cnm.does_credit_note_amount_match_mgmt_fee,

        -- Refund Fields
        i.refund_for,
        'https://admin.deel.network/invoices/single/' || i.refund_for as refunded_invoice_admin_dash_link,
        case
            when i.amount = abs(refund.amount) then true
        end as is_full_refund,
        refund.type as refunded_invoice_type,

        -- Pro Rata Fields
        prc.pro_rata,
        (i.amount / nullif((i.amount + abs(prc.pro_rata)), 0)) as pro_rata_percentage,
        books.output_prefix || '-' || books.year || '-' || books.sequencing_book_index as invoice_pdf_document_label,

        -- Deel Fees Contract Oid Fields
        rci.transformed_contract_oid,
        rci.outstanding_balance_payment_id,

        -- Contract Type for Invoice
        cs.contract_type_main,
        cs.is_contract_shielded,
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
                then 'shd'
            when
                final_invoice_contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks')
                and coalesce(cs.is_contract_shielded, false) = false and coalesce(cs_internal.is_contract_shielded, false) = false
                then 'ic'
            when final_invoice_contract_type = 'global_payroll' and i.type in ('US_PAYROLL_FUNDING_STATEMENT', 'US_PAYROLL_FEE', 'US_PAYROLL')
                then 'usp'
            when final_invoice_contract_type = 'global_payroll' and i.type not in ('US_PAYROLL_FUNDING_STATEMENT', 'US_PAYROLL_FEE', 'US_PAYROLL')
                then 'gp'
            when i.type = 'HRIS_SERVICE_AGREEMENT' then 'dhr'
            when i.type in ('PEO', 'PEO_FUNDING_STATEMENT') then 'peo'
            else final_invoice_contract_type
        end as primary_product_code,

        -- Transformed Profile IDs
        coalesce(cs_internal.contractor_profile_id, i.contractor_profile_id) as transformed_contractor_profile_id,
        coalesce(cs_internal.client_profile_id, i.profile_id) as transformed_client_profile_id,

        -- Fields related to NetX payment terms
        mraopt.netx_description,
        mraopt.netx_type,
        mraopt.netx_days_until_payment_due,
        case when i.organization_payment_terms_id is not null then i.due_date end as netx_due_date,

        -- Early Payout Fields
        t.early_payout_fee,
        t.early_payout_fee / iac.conversion_rate as early_payout_fee_usd,

        -- First Time Parent Invoice Flag Fields
        iff(
            pinpc.number_of_paid_parent_invoice_per_client = 0
            or (
                pinpc.number_of_paid_parent_invoice_per_client = 1
                and i.status = 'paid'
            ),
            true, false)
            as is_first_time_parent_invoice_per_client,
        iff(
            pinpc.number_of_paid_parent_invoice_per_client = 0
            or (
                pinpc.number_of_paid_parent_invoice_per_client = 1
                and i.status = 'paid'
            )
            or i.paid_at = pinpc.first_paid_date_per_client
            or i.cancelled_at < pinpc.first_paid_date_per_client
            or i.updated_at < pinpc.first_paid_date_per_client,
            true, false
        ) as was_ever_first_time_parent_invoice_per_client,

        -- EOR Invoice Flag
        coalesce(eori.invoice_id is not null, false) as is_eor_invoice,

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
        iff(receivable_status = 'overdue', true, false) as is_overdue,

        -- Deel Internal Fees aggregated by type
        coalesce(dfa.total_saas_fee_local_currency, 0) as total_saas_fee_local_currency,
        coalesce(dfa.total_custom_domain_fee_local_currency, 0) as total_custom_domain_fee_local_currency,
        coalesce(dfa.total_equipment_fee_local_currency, 0) as total_equipment_fee_local_currency,
        coalesce(dfa.total_dpa_fee_local_currency, 0) as total_dpa_fee_local_currency,
        coalesce(dfa.total_outstanding_balance_local_currency, 0) as total_outstanding_balance_local_currency,
        coalesce(dfa.total_deel_premium_fee_local_currency, 0) as total_deel_premium_fee_local_currency,
        coalesce(dfa.total_contractor_services_local_currency, 0) as total_contractor_services_local_currency,
        coalesce(dfa.total_deel_fees_local_currency, 0) as total_deel_fees_local_currency,
        coalesce(dfa.total_saas_fee_usd, 0) as total_saas_fee_usd,
        coalesce(dfa.total_custom_domain_fee_usd, 0) as total_custom_domain_fee_usd,
        coalesce(dfa.total_equipment_fee_usd, 0) as total_equipment_fee_usd,
        coalesce(dfa.total_dpa_fee_usd, 0) as total_dpa_fee_usd,
        coalesce(dfa.total_outstanding_balance_usd, 0) as total_outstanding_balance_usd,
        coalesce(dfa.total_deel_premium_fee_usd, 0) as total_deel_premium_fee_usd,
        coalesce(dfa.total_deel_fees_usd, 0) as total_deel_fees_usd,
        round(coalesce(dfa.total_contractor_services_usd, 0), 2) as total_contractor_services_usd,

        -- Saas Fees Contract ID + Type
        wrdf.saas_fees_contract_id,
        wrdf.saas_fees_contract_type,

        -- invoice can have multiple payment cycles
        -- when payment cycle goes overdue we get the same invoice, and generate a new payment cycle
        coalesce(pidd.first_due_date, cidd.first_due_date) as first_due_date,
        coalesce(pidd.last_due_date, cidd.last_due_date) as last_due_date,
        i.due_date,
        fcdd.first_child_due_date,
        iff(i.is_parent_invoice = false, dateadd('day', coalesce(mraopt.netx_days_until_payment_due, 0), i.due_date)::date, null) as child_due_date,
        eps.updated_at as first_processing_at_status, -- Todo: remove _status suffix
        efps.updated_at as first_frontend_pending_at,
        to_date(sfsr.period_id, 'yyyy-mm') as saas_fee_service_report_period,
        iff(i._fivetran_deleted = true, i._fivetran_synced, i.deleted_at) as deleted_at,
        i._fivetran_synced

    from
        invoices as i
        left join invoices as root
            on i.root_invoice_id = root.invoice_id
        left join one_off_invoice as one_off_invoice
            on i.invoice_id = one_off_invoice.invoice_id
        left join gp_one_off_invoice as gp_one_off_invoice
            on i.invoice_id = gp_one_off_invoice.invoice_id
        left join base_team as t1
            on i.team_id = t1.team_id
        left join base_team_without_team_id as t2
            on i.team_id = root.team_id
        left join invoice_amt_conversion as iac
            on i.invoice_id = iac.invoice_id
        left join most_recent_sequencing_books as books
            on i.invoice_id = books.invoice_id
        left join first_child_due_dates as fcdd
            on i.invoice_id = fcdd.root_invoice_id

        -- Due dates
        left join parent_invoice_due_dates as pidd
            on i.invoice_id = pidd.parent_invoice_id
        left join child_invoice_due_dates as cidd
            on i.invoice_id = cidd.invoice_id

        -- Earliest Processing Invoice Status
        left join {{ ref('int_invoice_status_history') }} as eps
            on
                i.invoice_id = eps.invoice_id
                and eps.status = 'processing'

        -- Earliest Frontend Pending Invoice Status - this is for CS use and attempts to mimic frontend platform behavior
        left join {{ ref('int_invoice_status_history') }} as efps
            on
                i.invoice_id = efps.invoice_id
                and efps.status = 'frontend_pending'

        -- Saas Fees from Service report table
        left join saas_fee_service_report as sfsr
            on i.invoice_id = sfsr.invoice_id

        -- Refunded invoice flag
        left join invoices as refund
            on i.refund_for = refund.invoice_id

        -- Line Item Check
        left join eor_invoice_line_item_check as lic
            on i.invoice_id = lic.invoice_id

        -- Matching line items to credit notes
        left join credit_note_matching as cnm
            on i.invoice_id = cnm.invoice_id

        -- NetX terms
        left join most_recent_active_organization_payment_terms as mraopt
            on i.organization_payment_terms_id = mraopt.organization_payment_terms_id

        -- Early Payout Join
        left join early_payout_transaction as t
            on i.invoice_id = t.invoice_id

        -- First Time Parent Invoice Flag
        left join parent_paid_invoice_number_per_client as pinpc
            on i.invoice_id = pinpc.invoice_id

        -- EOR Invoice Flag
        left join eor_invoices as eori
            on i.invoice_id = eori.invoice_id

        -- Deel Internal Fees by Type
        left join child_invoices_deel_fees_aggregated as dfa
            on i.invoice_id = dfa.invoice_id

        -- Saas Contract Id + Type for Work Related Deel Fees
        left join work_related_deel_fee as wrdf
            on i.invoice_id = wrdf.invoice_id

        -- Deel Fees Transformed OIDs
        left join deel_fees_related_contract_id as rci
            on i.invoice_id = rci.invoice_id

        -- Transformed Profile Ids
        left join contracts as cs_internal
            on rci.transformed_contract_oid = cs_internal.contract_oid

        -- Contract Join
        left join contracts as cs
            on
                i.contract_id = cs.contract_id
                --and cs.contract_id > 0

        -- Pro Rata
        left join pro_rata_calculation as prc
            on i.invoice_id = prc.invoice_id

        -- EOR Type
        left join {{ ref('stg_deel_public__eor_contracts') }} as eorc
            on cs.contract_id = eorc.contract_id
        left join {{ ref('int_eors') }} as ieors
            on eorc.eor_id = ieors.eor_id

        -- Eor legal entity id
        left join eor_contracts_to_eors_legal_entity_ids as eorsleids
            on i.contract_id = eorsleids.contract_id

        -- invoice PO number
        left join contract_po_number
            on i.contract_id = contract_po_number.contract_id
        left join {{ ref('stg_deel_public__invoice_data_dumps') }} as invoice_po_number
            on i.invoice_id = invoice_po_number.invoice_id

        -- one off tool invoice service periods
        left join one_off_tool_invoices_service_period as ootisp
            on i.invoice_id = ootisp.invoice_id

        -- Invoice transactions
        left join invoice_transactions_totals as transactions_totals
            on i.invoice_id = transactions_totals.invoice_id
        left join client_balance_transactions as balance_transactions
            on i.invoice_id = balance_transactions.invoice_id

        -- Credit control categories
        left join {{ ref('invoice_category') }} as ic
            on
                i.type = ic.invoice_type
                and i.is_parent_invoice = false
        left join {{ ref('product_category') }} as pc
            on
                cs.contract_type = pc.contract_type
                and i.is_parent_invoice = false
        -- Fall back to the invoice's type if its contract type is not conclusive
        left join {{ ref('product_category') }} as pc2
            on
                i.type = pc2.contract_type
                and i.is_parent_invoice = false

        -- Billing service data to identify which invoices were issued via billing service
        left join billing_service
            on i.invoice_oid = billing_service.invoice_oid
)

select
    -- IDs
    invoice_id,
    contract_id,
    contractor_profile_id,
    client_profile_id,
    parent_invoice_id,
    transaction_id,
    contractor_tx_id,
    eor_team_id,
    payment_method_id,
    organization_payment_terms_id,
    reactivated_invoice_id,
    automation_rule_id,
    autopay_rule_id,
    invoice_oid,
    autopilot_root_invoice_id,
    recipient_legal_entity_id,
    moved_to_processing_by_user_id,
    proof_of_payment_file_id,
    shield_msa_invoice_id,
    external_transaction_id,
    refund_for,
    team_id,
    contract_team_id,
    organization_id,
    sender_legal_entity_id,
    transformed_contract_oid,
    outstanding_balance_payment_id,
    transformed_contractor_profile_id,
    transformed_client_profile_id,
    saas_fees_contract_id,

    -- Strings
    source_of_revenue,
    skipped_reason,
    credit_reason,
    type,
    product_category,
    invoice_category,
    status,
    domain,
    shield_shielded_status,
    currency,
    payment_currency,
    payment_method,
    approval_required_reason,
    filename,
    ref,
    description,
    payment_method_type,
    cancellation_reason,
    admin_dash_link,
    gp_one_off_invoice_reason,
    po_number,
    admin_invoice_cycle_type,
    refunded_invoice_admin_dash_link,
    refunded_invoice_type,
    invoice_pdf_document_label,
    contract_type_main,
    invoice_contract_type,
    internal_invoice_contract_type,
    final_invoice_contract_type,
    primary_product_code,
    netx_description,
    netx_type,
    initial_receivable_status,
    receivable_status,
    reconciliation_status,
    saas_fees_contract_type,
    billing_type,
    billing_service_cycle_identifier,
    billing_service_scope,

    -- Numerics
    shield_exchange_fee,
    sub_total,
    total_tax,
    amount,
    payment_amount,
    actual_amount_paid,
    reconciled_amount,
    exchange_fee,
    fee,
    deel_fee,
    fee_credit_applied,
    invoice_transactions_amount,
    client_balance_transactions_amount,
    adjustment,
    fx_rate,
    fx_rate_payment,
    amount_usd,
    payment_amount_usd,
    severance_accrual_amount,
    management_fee_amount,
    pro_rata,
    pro_rata_percentage,
    total_saas_fee_local_currency,
    total_custom_domain_fee_local_currency,
    total_equipment_fee_local_currency,
    total_dpa_fee_local_currency,
    total_outstanding_balance_local_currency,
    total_deel_premium_fee_local_currency,
    total_contractor_services_local_currency,
    total_deel_fees_local_currency,
    total_saas_fee_usd,
    total_custom_domain_fee_usd,
    total_equipment_fee_usd,
    total_dpa_fee_usd,
    total_outstanding_balance_usd,
    total_deel_premium_fee_usd,
    total_deel_fees_usd,
    total_contractor_services_usd,
    netx_days_until_payment_due,
    early_payout_fee,
    early_payout_fee_usd,
    fx_exchange_fee_local_currency,
    fx_exchange_fee_usd,

    -- Booleans
    is_parent_invoice,
    preserve,
    is_auto,
    skip_releasing_balance,
    is_sealed,
    shield_is_prepared,
    sharing_enabled,
    can_release_funds,
    is_organization_payment,
    is_paid,
    is_early_paid,
    is_paid_to_contractor,
    is_written_off,
    is_contract_shielded,
    terminate_contract_after_payment,
    is_payable_off_platform,
    is_one_off_invoice,
    is_gp_one_off_invoice,
    is_severance_accrual,
    is_management_fee,
    is_full_refund,
    is_first_time_parent_invoice_per_client,
    was_ever_first_time_parent_invoice_per_client,
    is_eor_invoice,
    is_overdue,
    does_credit_note_amount_match_severance_accrual,
    does_credit_note_amount_match_mgmt_fee,
    is_issued_via_billing_service,

    -- Dates
    released_by_date,
    period_end,
    period_start,
    saas_fee_service_report_period,
    one_off_tool_invoice_service_period_date,

    -- Timestamps
    due_date,
    child_due_date,
    issued_at,
    paid_at,
    money_received_at,
    payment_processed_at,
    processed_at,
    charge_back,
    cancelled_at,
    created_at,
    updated_at,
    deleted_at,
    netx_due_date,
    first_due_date,
    last_due_date,
    first_child_due_date,
    first_processing_at_status,
    first_frontend_pending_at,
    _fivetran_synced,

    -- Semi-structured data
    user_rates,
    payment_method_fees,
    beneficiary_details,
    currency_rates,
    payment_fees,
    exchange_fees,
    fx_fees_params
from final
