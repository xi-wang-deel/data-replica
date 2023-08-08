-- sorted_tax_registration.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sorted_public',
    tags = ['sorted','hourly']
  )
}}

select

    -- IDs
    tax_registration_id,
    confirmation_document_id,
    business_id,

    -- Strings
    tax_registration_country,
    -- Numerics

    -- Booleans
    sent_with_sorted,
    started_submission_process,
    is_correction,

    -- Dates
    approval_receive_date,

    -- Timestamps
    reported_date,
    created_at,
    updated_at

from {{ ref('stg_sorted_public__tax_registration') }}

