-- alert_payments_alviere_weekly_clients_usp

-- in this alert we want to show the usp orgs that showed up last week in the alviere alert
-- we will trigger it on mondays

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with usp_clients as (
    select payroll_legal_entity_id
    from {{ ref('dim_gp_entities') }}
    where has_embedded_payroll_enabled
),

weekly_results as (
    select
        f.value['RECIPIENT_LEGAL_ENTITY_ID']::varchar as legal_entity_id,
        f.value['RECIPIENT_LEGAL_ENTITY_NAME']::varchar as legal_entity_name,
        f.value['PAYMENT_METHOD']::varchar as payment_method,
        sum(f.value['PAYMENT_AMOUNT_USD']) as sum_amount_usd
    from {{ ref('stg_deel_airflow__slack_alert_results') }} as r,
        lateral flatten(input => r.query_results) as f
    where
        r.dag_name ilike '%alviere_payment_statements%'
        and date_trunc('week', r.created_at) = date_trunc('week', dateadd('week', -1, current_date))
    group by all
),

results_in_usp_client as (
    select
        wr.legal_entity_id,
        wr.legal_entity_name,
        wr.payment_method,
        wr.sum_amount_usd
    from weekly_results as wr
        inner join usp_clients as usp
            on wr.legal_entity_id = usp.payroll_legal_entity_id
)

select *
from results_in_usp_client
