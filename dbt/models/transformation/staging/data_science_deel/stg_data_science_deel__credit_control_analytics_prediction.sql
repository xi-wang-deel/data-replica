-- stg_data_science_deel__credit_control_analytics_prediction.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}


with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['legal_entity_id', 'analysed_month']) }} as unique_key,
        legal_entity_id,

        -- Strings

        -- Numbers
        round(default_predicted_probability, 2) as default_predicted_probability,

        -- Booleans
        default_prediction,

        -- dates
        analysed_month,

        -- Timestamps
        saved_at::date as credit_predicted_at

        -- Semi-structured
    from {{ source('data_science', 'credit_control_analytics_prediction') }}
)

select *
from final
