-- int_payment_requests.sql

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with payment_request_parts as (
    select
        payment_request_id,
        external_id,
        method_uuid,
        method_chain_id,
        manual_psp,
        automation_status,
        automation_result_message,
        automation_result_name,
        automation_result_reason,
        automation_result,
        is_automation_triggered,
        execution_date,
        initiated_at,
        is_debit_confirmed,
        debit_confirmation_data['treasuryId'] as treasury_id,
        debit_confirmation_data['debitConfirmedAt'] as debit_confirmed_at,
        debtor_details,
        debtor_details['provider'] as debtor_provider
    from {{ ref('stg_deel_payments_admin__payment_request_parts') }}
    -- This filter insures that we only have the most up-to-date row / payment_request_id
    qualify row_number() over (partition by payment_request_id order by updated_at desc) = 1
),

retried_payment_requests as (
    select distinct payment_request_id
    from {{ ref('stg_deel_payments_admin__payment_request_parts') }}
    where status = 'RETRIED'
),

payment_request_retries as (
    select
        prp.payment_request_id,
        count(distinct case when prp.status = 'RETRIED' then prp.payment_request_part_id end) as number_of_retries,
        -- *_retried_at assumes request_id to consistently have an "<id>-retry-<date>" structure
        min(split(prp.request_id, '-retry-')[1]::timestamp_tz) as request_first_retried_at,
        max(split(prp.request_id, '-retry-')[1]::timestamp_tz) as request_last_retried_at
    from {{ ref('stg_deel_payments_admin__payment_request_parts') }} as prp
        inner join retried_payment_requests as rpr
            on prp.payment_request_id = rpr.payment_request_id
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
    select
        payout_package_id,
        created_at,
        package_name,
        reference,
        is_ocp
    from {{ ref('stg_deel_payments_admin__payout_packages') }}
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
        max_by(assignee_user_id, created_at) as assignee_per_country_user_id
    from {{ ref('stg_deel_payments_admin__assignment_rules') }}
    group by all
),

earned_wage_access_withdrawals as (
    select payment_request_id
    from {{ ref('stg_deel_earned_wage_access__withdrawals') }}
)

select
    -- IDs
    prs.request_id,
    -- This data has been migrated to a different table and this logic handles that transition
    coalesce(prs.external_id, prp.external_id) as external_id,
    le.organization_id,
    prs.legal_entity_id,
    prs.payroll_id,
    prs.beneficiary_id,
    prs.beneficiary_profile_id,
    prs.payout_package_id,
    prp.method_uuid,
    prp.method_chain_id,
    epp.payroll_event_id,
    prp.treasury_id,
    apc.assignee_per_country_user_id,

    -- Strings
    prp.manual_psp,
    prs.legal_entity_name,
    prs.beneficiary_name,
    prs.beneficiary_type,
    prs.purpose_code,
    prs.product,
    prs.status,
    prs.employment_country,
    prs.initiated_via,
    prs.beneficiary_bank_name,
    prs.beneficiary_account_number,
    coalesce(prs.debtor_provider, prp.debtor_provider) as debtor_provider,
    prs.payment_reference,
    prs.currency,
    prs.payout_type,
    prs.payer,
    pp.package_name,
    prp.automation_status,
    prp.automation_result_message,
    prp.automation_result_name,
    prp.automation_result_reason,
    prp.automation_result::text as automation_result,

    -- Numerics
    prs.amount,
    prs.amount / c.fx_rate as amount_usd,
    prr.number_of_retries,

    -- Booleans
    prs.payroll_is_offcycle,
    pp.is_ocp,
    (prr.payment_request_id is not null) as is_payment_retried,
    (coalesce(prs.external_id, prp.external_id) is not null) as is_payment_executed_via_api,
    (prp.external_id is not null) as is_package_executed_via_api,
    prp.is_debit_confirmed,
    prp.is_automation_triggered,
    (ewa.payment_request_id is not null) as is_earned_wage_access,

    -- Dates
    prs.payroll_cycle_start,
    prs.payroll_cycle_end,
    epp.due_date as payout_package_due_date,

    -- Timestamps
    prs.max_arrival_time,
    coalesce(prs.request_initiated_at, prp.initiated_at) as request_initiated_at,
    prs.request_created_at,
    prs.request_updated_at,
    prs.request_deleted_at,
    prs.request_canceled_at,
    prs.request_failed_at,
    prs.request_approved_at,
    prs.request_completed_at,
    prr.request_first_retried_at,
    prr.request_last_retried_at,
    prp.execution_date,
    prp.debit_confirmed_at,

    -- JSON
    prs.psp_request_payload,
    prs.psp_response_payload,
    prs.payment_request_payload,
    prs.beneficiary_details,
    coalesce(prs.debtor_details, prp.debtor_details) as debtor_details
from {{ ref('base_deel_payments_admin__payment_requests') }} as prs
    left join payment_request_parts as prp
        on prs.request_id = prp.payment_request_id
    left join conversion as c
        on
            prs.currency = c.to_currency
            and prs.request_created_at::date = c.conversion_date
    left join payout_packages as pp
        on prs.payout_package_id = pp.payout_package_id
    left join payment_request_retries as prr
        on prs.request_id = prr.payment_request_id
    left join deel_employment_payout_package as epp
        on pp.reference = epp.payout_package_id
    left join most_recent_assignee_per_country_from_assignment_rules as apc
        on prs.employment_country = apc.country
    left join earned_wage_access_withdrawals as ewa
        on prs.payment_request_id = ewa.payment_request_id
    left join {{ ref('stg_deel_public__legal_entities') }} as le
        on prs.legal_entity_id = le.legal_entity_id
