
{{
  config(
    materialized = 'view',
    schema = 'machine_learning_deel',
    tags = ['hourly']
  )
}}

select
    -- IDs
    organization_id,

    -- Strings
    -- Numerics
    predicted_churn_probability,

    -- Booleans
    -- Dates
    -- Timestamps
    predicted_at

    -- Semi-structured data

from {{ ref('machine_learning_deel__org_churn_prediction_snapshot') }}
where dbt_valid_to is null -- use this filter as there is no fivetran columns for active macro snapshot
