-- fact_payment_requests.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

with base_payment_request_timestamps as (
    select
        request_id,
        request_canceled_at,
        request_failed_at,
        request_approved_at,
        request_completed_at
    from {{ ref('base_deel_payments_admin__payment_requests') }}
),

payment_request_parts as (
    select
        payment_request_id,
        external_id,
        method_uuid,
        method_chain_id,
        automation_status,
        automation_result_message,
        automation_result_name,
        automation_result_reason,
        automation_result,
        execution_date,
        initiated_at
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
        is_ocp
    from {{ ref('int_payout_packages') }}
)

select
    -- IDs
    prs.request_id,
    -- This data has been migrated to a different table and this logic handles that transition
    coalesce(prs.external_id, prp.external_id) as external_id,
    prs.legal_entity_id,
    prs.payroll_id,
    prs.beneficiary_id,
    prs.beneficiary_profile_id,
    prs.payout_package_id,
    prp.method_uuid,
    prp.method_chain_id,

    -- Strings
    prs.manual_psp,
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
    prs.debtor_provider,
    prs.payment_reference,
    prs.currency,
    prs.payout_type,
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

    -- Dates
    prs.payroll_cycle_start,
    prs.payroll_cycle_end,

    -- Timestamps
    prs.max_arrival_time,
    coalesce(prs.request_initiated_at, prp.initiated_at) as request_initiated_at,
    prs.request_created_at,
    prs.request_updated_at,
    prs.request_deleted_at,
    bprt.request_canceled_at,
    bprt.request_failed_at,
    bprt.request_approved_at,
    bprt.request_completed_at,
    prr.request_first_retried_at,
    prr.request_last_retried_at,
    prp.execution_date,

    -- JSON
    prs.psp_request_payload,
    prs.psp_response_payload,
    prs.payment_request_payload,
    prs.beneficiary_details,
    prs.debtor_details
from {{ ref('stg_deel_payments_admin__payment_requests') }} as prs
    left join base_payment_request_timestamps as bprt
        on prs.request_id = bprt.request_id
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
