-- eor_tax_reduction.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly']
  )
}}

select
    -- primary key
    tr.tax_reduction_id,

    -- IDs
    tr.tax_reduction_rule_id,
    tr.eor_contract_id,
    tr.invoice_id,

    -- Strings
    tr.application_status,
    tr.client_confirmed_data,
    trr.country,

    -- Booleans
    tr.has_client_confirmed,
    tr.has_employee_confirmed,

    -- Timestamps
    tr.slack_sent_at,
    tr.email_sent_at,
    tr.employee_confirmed_at,
    tr.created_at,
    tr.deleted_at,
    tr.application_status_updated_at,
    tr.client_confirmed_at,
    tr.updated_at,
    tr.slack_in_progress_sent_at,

    -- Custom
    tr.client_status,
    tr.employee_status

from {{ ref('stg_deel_eor_experience__tax_reduction') }} as tr
    left join {{ ref('stg_deel_eor_experience__tax_reduction_rules') }} as trr
        on tr.tax_reduction_rule_id = trr.tax_reduction_rule_id
