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
    tr.tax_registration_id,
    tr.confirmation_document_id,
    tr.business_id,

    -- Strings
    tr.tax_registration_country,
    -- Numerics

    -- Booleans
    tr.sent_with_sorted,
    tr.started_submission_process,
    tr.is_correction,

    -- Dates
    tr.approval_receive_date,

    -- Timestamps
    tr.reported_date,
    tr.created_at,
    tr.updated_at,

    -- Semi-structured data
    tr.pages_validity,
    tr.data

from {{ ref('stg_sorted_public__tax_registration') }} as tr

