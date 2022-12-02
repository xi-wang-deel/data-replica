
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
    round(predicted_churn_probability, 2) as churn_predicted_probability,

    -- Booleans
    -- Dates
    -- Timestamps
    predicted_at as churn_predicted_at

    -- Semi-structured data

from {{ ref('machine_learning_deel__org_churn_prediction_snapshot') }}
where dbt_valid_to is null -- use this filter as there is no fivetran columns for active macro snapshot
