-- alert_treasury_mercury_account_migration

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with alert as (
    select
        p.created_at::date as created_date,
        -- null csm names or those with email success@deel.com are alerted to Tim Strik
        iff(coalesce(o.csm_email, 'success@deel.com') = 'success@deel.com', 'tim.strik@deel.com', o.csm_email) as csm_email_fixed,
        concat(su.profile_first_name, ' ', su.profile_last_name) as csm_name,
        su.slack_user_id as csm_slack_id,
        o.name as company_name,
        'https://admin.deel.network/organizations/' || op.organization_id as admin_dash_link,
        p.payment_transaction_id,
        ipt.invoice_id,
        p.currency,
        abs(p.amount) as amount,
        op.name as payer_client_name,
        op.email as payer_client_email
    from {{ ref('fact_payment_transactions') }} as p
        left join {{ ref('fact_admin_payment_transaction_info') }} as ti
            on p.payment_transaction_id = ti.payments_transaction_id
        left join {{ ref('fact_invoice_payments_transactions') }} as ipt
            on p.payment_transaction_id = ipt.payments_transaction_id
        left join {{ ref('dim_payment_statements') }} as ps
            on ipt.invoice_id = ps.invoice_id
        left join {{ ref('dim_organization') }} as o
            on ti.organization_id = o.organization_id
        left join {{ ref('int_organization_profiles') }} as op
            on ps.profile_id = op.profile_id
        left join {{ ref('stg_slack_deel__users') }} as su
            on csm_email_fixed = su.profile_email
    where
        true
        and p.account = '9800432130'
        and p.created_at::date >= '2025-03-27'
        and p.payment_type = 'client_payment'
),

sent_results as (
    select
        r.*,
        f.value['PAYMENT_TRANSACTION_ID'] as ps_id
    from {{ ref('stg_deel_airflow__slack_alert_results') }} as r,
        lateral flatten(input => r.query_results) as f
    where
        r.dag_name ilike '%mercury%'
        and ps_id is not null
)

select a.* exclude csm_email_fixed
from alert as a
    left join sent_results as sr
        on a.payment_transaction_id = sr.ps_id
where sr.ps_id is null
