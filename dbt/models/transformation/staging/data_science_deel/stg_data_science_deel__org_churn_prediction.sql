-- stg_data_science_deel__org_churn_prediction.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs
        id,
        organization_id,

        -- Strings

        -- Numbers
        round(churn_prediction, 2) as churn_predicted_probability,

        -- Booleans

        -- dates
        analysed_month,

        -- Timestamps
        saved_at::date as churn_predicted_at

        -- Semi-structured
    from {{ source('data_science', 'org_churn_prediction') }}
)

select *
from final
