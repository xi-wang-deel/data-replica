-- stg_machine_learning_deel__org_churn_prediction.sql

{{
  config(
    materialized = 'view',
    schema = 'machine_learning_deel',
    tags = ['ml']
  )
}}

with final as (
    select
        -- IDs
        id,
        organization_id,

        -- Strings

        -- Numerics
        round(churn_prediction, 2) as churn_predicted_probability,

        -- Booleans

        -- Dates
        analysed_month,

        -- Timestamps
        saved_at as churn_predicted_at

        -- Semi-structured data

    from {{ source('machine_learning_deel', 'temp_org_churn_prediction') }}
)

select *
from final
