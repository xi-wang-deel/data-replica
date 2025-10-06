-- int_payment_requests.sql

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with automations as (
    select distinct
        pa.payment_id,
        pa.payment_id is not null as is_automation_triggered,

        first_value(pa.status) over (partition by pa.payment_id order by pa.initiation_date asc) as first_automation_status,
        last_value(pa.status) over (partition by pa.payment_id order by pa.initiation_date asc) as last_automation_status,

        first_value(pa.automation_result_message)
            over (partition by pa.payment_id order by pa.initiation_date asc)
            as first_automation_result_message,
        last_value(pa.automation_result_message) over (partition by pa.payment_id order by pa.initiation_date asc) as last_automation_result_message,

        first_value(pa.automation_result_name) over (partition by pa.payment_id order by pa.initiation_date asc) as first_automation_result_name,
        last_value(pa.automation_result_name) over (partition by pa.payment_id order by pa.initiation_date asc) as last_automation_result_name,

        first_value(pa.automation_result_reason) over (partition by pa.payment_id order by pa.initiation_date asc) as first_automation_result_reason,
        last_value(pa.automation_result_reason) over (partition by pa.payment_id order by pa.initiation_date asc) as last_automation_result_reason,

        first_value(pa.automation_result_error_code)
            over (partition by pa.payment_id order by pa.initiation_date asc)
            as first_automation_result_error_code,
        last_value(pa.automation_result_error_code)
            over (partition by pa.payment_id order by pa.initiation_date asc)
            as last_automation_result_error_code,

        first_value(pa.result) over (partition by pa.payment_id order by pa.initiation_date asc) as first_automation_result,
        last_value(pa.result) over (partition by pa.payment_id order by pa.initiation_date asc) as last_automation_result,

        min(pa.initiation_date) over (partition by pa.payment_id) as first_execution_date,
        max(pa.initiation_date) over (partition by pa.payment_id) as last_execution_date
    from {{ ref('stg_deel_payments__payment_automations') }} as pa
    where pa.is_dry_run = false
),

payment_request_parts as (
    select
        p.payment_request_id,
        p.payment_id,
        p.currency,
        p.result as psp_response_payload,
        pa.first_automation_status,
        pa.last_automation_status,
        pa.first_automation_result_message,
        pa.last_automation_result_message,
        pa.first_automation_result_name,
        pa.last_automation_result_name,
        pa.first_automation_result_reason,
        pa.last_automation_result_reason,
        pa.first_automation_result_error_code,
        pa.last_automation_result_error_code,
        pa.first_automation_result,
        pa.last_automation_result,
        p.method_uuid,
        pa.is_automation_triggered,
        pa.first_execution_date,
        pa.last_execution_date,
        p.debtor_details as debtor_details,
        p.initiated_at as request_initiated_at,
        p.provider,
        p.provider_ref as external_id,
        p.manual_provider as manual_psp
    from {{ ref('stg_deel_payments__payment') }} as p
        left join automations as pa
            on p.payment_id = pa.payment_id

    -- -- This filter insures that we only have the most up-to-date row / payment_request_id
    qualify row_number() over (partition by p.payment_request_id order by p.updated_at desc) = 1
),

payment_requests as (
    select
        pr.*,
        pp.name as payout_package_name,
        case
            when pr.payout_type in ('EOR_LIABILITIES', 'EOR_BENEFITS', 'GP_BENEFITS', 'GP_LIABILITIES', 'CORPORATE_LIABILITIES')
                then 'THIRD_PARTY_V1'
            when pr.payout_type in ('FUNDING', 'VENDOR')
                then null
            else split_part(pr.payout_type, '_', 1)
        end as product
    from {{ ref('stg_deel_payments__payment_requests') }} as pr
        left join {{ ref('stg_deel_payments__payment_packages') }} as pp
            on pr.payment_package_id = pp.payment_package_id
),

blocked_by_cc_checks as (
    with expanded as (
        select
            pr.payment_request_id,
            pr.last_credit_control_criteria_check,
            checks.value,
            checks.value['code'] as check_done,
            checks.value['value'] as check_result
        from {{ ref('stg_deel_payments__payment_requests') }} as pr, -- noqa
            lateral flatten(input => pr.last_credit_control_criteria_check) as checks
    )

    select
        payment_request_id,
        last_credit_control_criteria_check,
        array_agg(iff(check_result = true, check_done, null)) as checks_passed,
        array_agg(iff(check_result = false, check_done, null)) as checks_failed
    from expanded
    group by all
),

payment_request_retries as (
    select
        payment_request_id,
        count(*) as number_of_retries,
        min(created_at) as request_first_retried_at,
        max(created_at) as request_last_retried_at
    from {{ ref('stg_deel_payments__payment') }}
    where status = 'RETRIED'
    group by 1
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

payout_packages as (
    select *
    from {{ ref('stg_deel_payments__payment_packages') }}
),

payment_method as (
    select *
    from {{ ref('stg_deel_payments__method') }}
),

payment_beneficiaries as (
    select *
    from {{ ref('stg_deel_payments__beneficiaries') }}
),

debit_confirmations as (
    select
        payment_id,
        payment_id is not null as is_debit_confirmed,
        treasury_transaction_id as treasury_id,
        confirmed_at as debit_confirmed_at
    from {{ ref('stg_deel_payments__debit_confirmations') }}
),

confirmed_at as (
    select
        p.payment_request_id,
        dc.debit_confirmed_at as request_completed_at
    from {{ ref('stg_deel_payments__payment') }} as p
        left join debit_confirmations as dc
            on p.payment_id = dc.payment_id
    where dc.debit_confirmed_at is not null
    qualify row_number() over (partition by p.payment_request_id order by dc.debit_confirmed_at desc) = 1
),

deel_employment_payout_package as (
    select
        payout_package_id,
        payroll_event_id,
        due_date
    from {{ ref('stg_deel_employment__payout_packages') }}
),

most_recent_assignee_per_country_from_assignment_rules as (
    select
        country,
        max_by(assignee_id, created_at) as assignee_per_country_user_id
    from {{ ref('stg_deel_payments__assignment_rules') }}
    group by all
),

earned_wage_access_withdrawals as (
    select payment_request_id
    from {{ ref('stg_deel_earned_wage_access__withdrawals') }}
),

assignments as (
    select
        assignee_id,
        entity_id
    from {{ ref('stg_deel_admin__assignments') }}
    where entity_type = 'PAYMENT_REQUEST'
),

-- we bring the payment request id from payout requests, so that we can join on it and bring the invoice id of the payout request
payout_to_payment_request as (
    select
        por.payout_request_id,
        pmr.payment_request_id,
        por.invoice_id,
        por.invoice_due_date
    from {{ ref('int_payout_requests_enriched') }} as por
        left join payout_packages as pp
            on por.payout_package_id = pp.client_ref
        left join payment_beneficiaries as pb
            on por.contract_oid = pb.client_ref
        left join payment_requests as pmr
            on
                pb.beneficiary_id = pmr.beneficiary_id
                and pp.payment_package_id = pmr.payment_package_id
),

final as (
    select
        -- IDs
        prs.payment_request_id as request_id,
        prp.external_id,
        coalesce(pp.legal_entity_id, prs.client_legal_entity_id) as legal_entity_id,
        b.client_ref as beneficiary_id,
        b.profile_id as beneficiary_profile_id,
        prs.payment_package_id as payout_package_id, --check that this has similar outputs
        prp.method_uuid,
        m.payment_method_chain_id as method_chain_id,

        /*
            PEO packages has payroll event ID in two data sources:
            1.employment.payroll_events_to_payment_packages
            2.payments.payment_packages
            Talking with dev, the 1) is the most reliable
        */
        coalesce(epp.payroll_event_id, pepp.payroll_event_id, pp.payroll_event_id) as payroll_event_id,

        ptpr.invoice_id,
        dc.treasury_id,
        apc.assignee_per_country_user_id,
        prs.method_client_ref,
        -- Strings
        prs.payout_package_name,
        prp.manual_psp,
        pp.legal_entity_name,
        b.beneficiary_name,
        prs.purpose_code,
        prs.product,
        prs.status,
        prs.source_country as employment_country,
        m.beneficiary_bank_name,
        m.beneficiary_account_number,
        prp.provider,
        prs.payment_reference,
        prs.currency,
        prs.payout_type,
        prs.payer,
        pp.name as package_name,
        prp.first_automation_status,
        prp.last_automation_status,
        prp.first_automation_result_message,
        prp.last_automation_result_message,
        prp.first_automation_result_name,
        prp.last_automation_result_name,
        prp.first_automation_result_reason,
        prp.last_automation_result_reason,
        prp.first_automation_result_error_code,
        prp.last_automation_result_error_code,
        prp.first_automation_result,
        prp.last_automation_result,
        assg.assignee_id,
        prs.cc_status,

        -- Numerics
        prs.amount,
        prs.amount / c.fx_rate as amount_usd,
        prr.number_of_retries,

        -- Booleans
        prs.is_payroll_offcycle as payroll_is_offcycle,
        pp.automated_flow as is_ocp,
        (prr.payment_request_id is not null) as is_payment_retried,
        prp.manual_psp is null and not (dc.payment_id is not null and dc.treasury_id is null) as is_payment_executed_via_api,
        dc.is_debit_confirmed,
        prp.is_automation_triggered,
        (ewa.payment_request_id is not null) as is_earned_wage_access,
        prs.is_payment_request_blocked,

        -- Dates
        pp.payroll_cycle_start,
        pp.payroll_cycle_end,

        /*
            The PEO package due date comes from data source employment.payroll_events_to_payment_packages.
            Some records don't have it so I am getting the value from the payments.payment_requests data source
        */
        coalesce(epp.due_date, pepp.due_date, prs.due_date) as payout_package_due_date,

        -- Timestamps
        prs.due_date as max_arrival_time,
        prp.request_initiated_at,
        prs.created_at as request_created_at,
        prs.updated_at as request_updated_at,
        prs.deleted_at as request_deleted_at,
        ptpr.invoice_due_date,
        cf.request_completed_at,
        prr.request_first_retried_at,
        prr.request_last_retried_at,
        prp.first_execution_date,
        prp.last_execution_date,
        dc.debit_confirmed_at,

        -- JSON
        prp.psp_response_payload,
        m.data as beneficiary_details,
        prp.debtor_details,
        cc.checks_passed,
        cc.checks_failed,
        cc.last_credit_control_criteria_check
    from payment_requests as prs
        left join payment_request_parts as prp
            on prs.payment_request_id = prp.payment_request_id
        left join payout_packages as pp
            on prs.payment_package_id = pp.payment_package_id
        left join payment_method as m
            on prs.method_uuid = m.payment_method_uuid
        left join payment_beneficiaries as b
            on prs.beneficiary_id = b.beneficiary_id
        left join payment_request_retries as prr
            on prs.payment_request_id = prr.payment_request_id
        left join debit_confirmations as dc
            on prp.payment_id = dc.payment_id
        left join deel_employment_payout_package as epp
            on pp.client_ref = epp.payout_package_id
        left join most_recent_assignee_per_country_from_assignment_rules as apc
            on prs.source_country = apc.country
        left join earned_wage_access_withdrawals as ewa
            on prs.client_ref = ewa.payment_request_id
        left join assignments as assg
            on prs.payment_request_id = assg.entity_id
        left join conversion as c
            on
                prs.currency = c.to_currency
                and prs.created_at::date = c.conversion_date
        left join confirmed_at as cf
            on prs.payment_request_id = cf.payment_request_id
        left join payout_to_payment_request as ptpr
            on prs.payment_request_id = ptpr.payment_request_id
            -- excluding nulls from this cte, even though they won't join, should make the join lighter
            and ptpr.payment_request_id is not null
            -- excluding from the join those rows that they don't have an invoice id
            and ptpr.invoice_id is not null
        left join blocked_by_cc_checks as cc
            on prs.payment_request_id = cc.payment_request_id
        left join {{ ref('stg_deel_employment__payroll_events_to_payment_packages') }} as pepp
            on pp.client_ref = pepp.payment_package_client_ref
)

select *
from final
