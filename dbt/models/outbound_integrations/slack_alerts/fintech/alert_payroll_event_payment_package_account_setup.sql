-- alert_payroll_event_payment_package_account_setup
{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

-- request detail here: https://letsdeel.slack.com/archives/C08EM12B68G/p1743543722679139?thread_ts=1743087313.260079&cid=C08EM12B68G
-- PEO payroll event payout package payment request of an employee has to be check if the employee has any bank account setup as check payment

with payment_requests as (
    select
        payment_request_id,
        beneficiary_id
    from {{ ref('stg_deel_payments__payment_requests') }}
    where
        clearing_file_s3_key is not null
        and payout_type in ('PEO_SALARY', 'PEO_OFFCYCLE')
),

beneficiaries as (
    select
        beneficiary_id,
        profile_id
    from {{ ref('stg_deel_payments__beneficiaries') }}
),

methods as (
    select
        client_ref as profile_id,
        data['isPaymentInChecks']::boolean as is_payment_in_checks
    from {{ ref('stg_deel_payments__method') }}
),

final as (
    select pr.payment_request_id
    from payment_requests as pr
        left join beneficiaries as b
            on pr.beneficiary_id::varchar = b.beneficiary_id::varchar
        left join methods as m
            on b.profile_id::varchar = m.profile_id::varchar
    where m.is_payment_in_checks = true
)

select final.*
from final
