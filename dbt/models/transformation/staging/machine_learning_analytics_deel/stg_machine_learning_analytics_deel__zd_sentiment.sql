
{{
  config(
    materialized = 'view',
    schema = 'machine_learning_analytics_deel',
    tags = ['ml']
  )
}}

select
    -- IDs
    ticket_id,

    -- Strings

    -- Numerics
    sentiment as ticket_sentiment,

    -- Booleans

    -- Dates

    -- Timestamps
    saved_at

    -- Semi-structured data

from {{ source('machine_learning_analytics_deel', 'zd_sentiment') }}
