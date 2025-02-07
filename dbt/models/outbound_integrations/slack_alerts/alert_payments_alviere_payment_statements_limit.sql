-- alert_payments_alviere_payment_statements_limit

-- in this alert we want to show the records that have shown up since the query last run
-- and also make sure that the same record does not get sent into the alert twice

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with alviere_ps as (
    select distinct
        ps.paid_at as payment_statement_paid_at,
        ps.invoice_id as payment_statement_id,
        ps.admin_dash_link as payment_statement_admin_link,
        ps.recipient_legal_entity_id,
        le.legal_entity_name as recipient_legal_entity_name,
        org.csm,
        ps.status as payment_statement_status,
        ps.payment_method,
        ps.payment_amount_usd,
        concat(su.profile_first_name, ' ', su.profile_last_name) as csm_name,
        su.slack_user_id as csm_slack_id
    from {{ ref('dim_payment_statements') }} as ps
        left join transformation.stg_deel_client_payments.stg_deel_client_payments__payment_statement_transactions as pst
            on ps.invoice_id = pst.payment_statement_id
        left join {{ ref('dim_organization') }} as org
            on ps.organization_id = org.organization_id
        left join {{ ref('dim_legal_entity') }} as le
            on ps.recipient_legal_entity_id = le.legal_entity_id
        left join {{ ref('dim_invoice_attributes') }} as atts
            on ps.invoice_id = atts.invoice_id
        left join {{ ref('stg_slack_deel__users') }} as su
            on org.csm_email = su.profile_email
    where
        atts.is_alviere_transaction
        and ps.type != 'REFUND_STATEMENT'
        and ps.status in ('paid', 'processing')
        and ps.payment_amount_usd >= iff(ps.payment_method_type = 'push', 250000, 2500000)
        and payment_statement_paid_at > '2025-02-05 23:03:53.139' -- last record sent before switching to this method
    group by all
),

sent_results as (
    select
        query_results['PAYMENT_STATEMENT_ID'] as ps_id,
        query_results['PAYMENT_STATEMENT_PAID_AT'] as ps_paid_at
    from {{ ref('stg_deel_airflow__slack_alert_results') }}
    where
        dag_name = 'z_alert_payments_alviere_payment_statements_limit'
        and ps_id is not null
        and ps_paid_at is not null
)

select ps.*
from alviere_ps as ps
    left join sent_results as sr
        on ps.payment_statement_id = sr.ps_id
where ps_id is null
