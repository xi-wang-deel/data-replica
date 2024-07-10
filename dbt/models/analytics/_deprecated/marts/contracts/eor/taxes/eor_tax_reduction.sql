-- eor_tax_reduction.sql
{{
  config(
    materialized = 'table',
    unique_key = 'tax_reduction_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_eor_experience',
    tags = ['hourly'],
    enabled = False
  )
}}

select
    -- primary key
    tax_reduction_id,

    -- IDs
    tax_reduction_rule_id,
    eor_contract_id,
    invoice_id,

    -- Strings
    application_status,
    client_confirmed_data,

    -- Numerics
    -- Booleans
    has_client_confirmed,
    has_employee_confirmed,

    -- Dates
    -- Timestamps
    slack_sent_at,
    email_sent_at,
    employee_confirmed_at,
    created_at,
    deleted_at,
    application_status_updated_at,
    client_confirmed_at,
    updated_at,
    slack_in_progress_sent_at,

    -- Custom
    client_status,
    employee_status

from {{ ref('stg_deel_eor_experience__tax_reduction') }}
