-- alert_payroll_event_payment_package_contracts

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

-- request detail here: https://letsdeel.slack.com/archives/C08EM12B68G/p1743543722679139?thread_ts=1743087313.260079&cid=C08EM12B68G
-- PEO payroll event payout package payment requests has to be linked to contracts that exist on the event g2n and event employments

with sent_results as (
    select
        r.*,
        f.value['PAYROLL_EVENT_ID'] as sent_payroll_event_id
    from {{ ref('stg_deel_airflow__slack_alert_results') }} as r,
        lateral flatten(input => r.query_results) as f
    where
        r.dag_name ilike '%alert_payroll_event_payment_package_contracts%'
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

payment_requests as (
    select *
    from {{ ref('stg_deel_payments__payment_requests') }}
    where
        status = 'SUCCEEDED'
        and payout_type in ('PEO_SALARY', 'PEO_LIABILITIES')
),

beneficiaries as (
    select *
    from {{ ref('stg_deel_payments__beneficiaries') }}
),

g2n_report as (
    select *
    from {{ ref('stg_deel_public__g2n_report') }}
),

g2n_report_items as (
    select *
    from {{ ref('stg_deel_public__g2n_report_items') }}
),

contracts as (
    select *
    from {{ ref('int_contracts') }}
),

final as (
    select
        pe.payroll_event_id,
        b.client_ref as contract_oid,
        g2nri.contract_id,
        bc.contract_oid as contract_beneficiary_check,
        g2nc.contract_id as contract_g2n_check
    from payroll_events as pe
        -- this inner join will filter only PEO events, since they are the only events available in events to payments
        inner join events_to_payments as etp
            on pe.payroll_event_id = etp.payroll_event_id
        left join payment_packages as pp
            on etp.payment_package_client_ref = pp.client_ref
        left join payment_requests as pr
            on pp.payment_package_id = pr.payment_package_id
        left join beneficiaries as b
            on pr.beneficiary_id = b.beneficiary_id
        left join g2n_report as g2n
            on pe.payroll_event_id = g2n.payroll_event_external_id
        left join g2n_report_items as g2nri
            on g2n.g2n_report_id = g2nri.g2n_report_id
        left join contracts as bc
            on b.client_ref = bc.contract_oid
        left join contracts as g2nc
            on g2nri.contract_id = g2nc.contract_id
)

select final.*
from final
    left join sent_results as sr
        on final.payroll_event_id = sr.sent_payroll_event_id
where
    -- beneficiary exists, contract id in g2n report items does not
    (final.contract_id is null and final.contract_oid is not null)
    -- contract does not exist in contract table
    or final.contract_beneficiary_check is null
    -- contract in g2n report items does not exist in g2n report
    or final.contract_g2n_check is null
    and sr.sent_payroll_event_id is null
