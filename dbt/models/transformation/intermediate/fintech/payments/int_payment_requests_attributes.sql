-- int_payment_requests_attributes.sql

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
        p.manual_provider is null as is_payment_executed_via_api,
        p.manual_provider as manual_psp
    from {{ ref('stg_deel_payments__payment') }} as p
        left join automations as pa
            on p.payment_id = pa.payment_id

    -- -- This filter insures that we only have the most up-to-date row / payment_request_id
    qualify row_number() over (partition by p.payment_request_id order by p.updated_at desc) = 1
),

payment_requests as (
    select
        payment_request_id,
        source_country,
        client_ref
    from {{ ref('stg_deel_payments__payment_requests') }}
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

final as (
    select
        -- IDs
        prs.payment_request_id,
        prp.external_id,
        dc.treasury_id,
        apc.assignee_per_country_user_id,
        -- Strings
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
        -- Numerics
        prr.number_of_retries,
        -- Booleans
        (prr.payment_request_id is not null) as is_payment_retried,
        dc.is_debit_confirmed,
        (ewa.payment_request_id is not null) as is_earned_wage_access,
        -- Dates
        -- Timestamps
        prp.request_initiated_at,
        cf.request_completed_at,
        prr.request_first_retried_at,
        prr.request_last_retried_at,
        prp.first_execution_date,
        prp.last_execution_date,
        dc.debit_confirmed_at
        -- JSON
    from payment_requests as prs
        left join payment_request_parts as prp
            on prs.payment_request_id = prp.payment_request_id
        left join payment_request_retries as prr
            on prs.payment_request_id = prr.payment_request_id
        left join debit_confirmations as dc
            on prp.payment_id = dc.payment_id
        left join most_recent_assignee_per_country_from_assignment_rules as apc
            on prs.source_country = apc.country
        left join earned_wage_access_withdrawals as ewa
            on prs.client_ref = ewa.payment_request_id
        left join assignments as assg
            on prs.payment_request_id = assg.entity_id
        left join confirmed_at as cf
            on prs.payment_request_id = cf.payment_request_id

)

select *
from final
