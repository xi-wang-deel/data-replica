-- alert_payroll_event_payment_package

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

-- request detail here: https://letsdeel.slack.com/archives/C08EM12B68G/p1743543722679139?thread_ts=1743087313.260079&cid=C08EM12B68G
-- Any approved PEO payroll event has to have only one approved payout package

with sent_results as (
    select
        r.*,
        f.value['PAYROLL_EVENT_ID'] as sent_payroll_event_id
    from {{ ref('stg_deel_airflow__slack_alert_results') }} as r,
        lateral flatten(input => r.query_results) as f
    where
        r.dag_name ilike '%alert_payroll_event_payment_package%'
        and sent_payroll_event_id is not null
),

payroll_events as (
    select *
    from {{ ref('stg_deel_employment__payroll_events') }}
    where action_state = 'COMPLETE'
),

events_to_payments as (
    select *
    from {{ ref('stg_deel_employment__payroll_events_to_payment_packages') }}
    -- adding this in case more types get added in the future
    where payout_type in ('PEO_SALARY', 'PEO_OFFCYCLE')
),

payment_packages as (
    select *
    from {{ ref('stg_deel_payments__payment_packages') }}
    where status = 'SUCCEEDED'
),

final as (
    select
        pe.payroll_event_id,
        count(distinct pp.payment_package_id) as n_requests
    from payroll_events as pe
        -- this inner join will filter only PEO events, since they are the only events available in events to payments
        inner join events_to_payments as etp
            on pe.payroll_event_id = etp.payroll_event_id
        left join payment_packages as pp
            on etp.payment_package_client_ref = pp.client_ref
    group by 1
)

select final.*
from final
    left join sent_results as sr
        on final.payroll_event_id = sr.sent_payroll_event_id
where
    final.n_requests > 1
    and sr.sent_payroll_event_id is null
