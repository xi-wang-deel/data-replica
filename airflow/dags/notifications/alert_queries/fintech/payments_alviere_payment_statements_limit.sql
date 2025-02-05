-- payments_alviere_payment_statements_limit

-- in this alert we want to show the records that have shown up since the query last run
-- and also make sure that the same record does not get sent into the alert twice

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
    from analytics.core.dim_payment_statements as ps
    left join transformation.stg_deel_client_payments.stg_deel_client_payments__payment_statement_transactions as pst
        on ps.invoice_id = pst.payment_statement_id
    left join analytics.core.dim_organization as org
        on ps.organization_id = org.organization_id
    left join analytics.core.dim_legal_entity as le
        on ps.recipient_legal_entity_id = le.legal_entity_id
    left join analytics.core.dim_invoice_attributes as atts
        on ps.invoice_id = atts.invoice_id
    left join transformation.stg_slack_deel.stg_slack_deel__users su
        on org.csm_email = su.profile_email
    where
        atts.is_alviere_transaction
        and ps.type != 'REFUND_STATEMENT'
        and ps.status in ('paid', 'processing')
        and ps.payment_amount_usd >= iff(ps.payment_method_type = 'push', 250000, 2500000)
    group by all
    order by payment_statement_paid_at desc
),

last_dag_run as (
    select
        dag_id,
        sysdate()::timestamp as current_alert_time,
        end_date as last_alert_sent_at
    from raw.airflow.tasks 
    where true
        and dag_id = 'z_alert_payments_alviere_payment_statements_limit'
        and task_id = 'end_task'
        and state = 'success'
    qualify row_number() over(partition by dag_id order by end_date desc) = 1
),

last_model_run as (
    select
        node_id,
        query_completed_at as max_new_record_time,
        lag(query_completed_at, 1) over(partition by node_id order by query_completed_at asc) as min_new_record_time
    from raw.dbt_artifacts.model_executions
    where node_id = 'model.snowflake.dim_child_invoices'
        and status = 'success'
    qualify row_number() over(partition by node_id order by query_completed_at desc) = 1
)

select
    alviere_ps.*
from alviere_ps
full join last_dag_run
full join last_model_run
-- dag runs every hour, while model runs every 2 hours
-- if the last alert was sent before the max record time:
-- we take records between the min record time and the current alert time
-- if the last alert was sent after the max record time:
-- we take records between the last alert time and the current alert time
where iff(dateadd(hour, -1, current_alert_time) < max_new_record_time,
    payment_statement_paid_at > min_new_record_time and payment_statement_paid_at < current_alert_time,
    payment_statement_paid_at > dateadd(hour, -1, current_alert_time) and payment_statement_paid_at < current_alert_time)
