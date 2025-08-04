-- credit_control_analytics_prediction

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_science',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        legal_entity_id,

        -- Strings

        -- Numbers
        default_predicted_probability,

        -- Booleans
        default_prediction,

        -- dates
        analysed_month,

        -- Timestamps
        credit_predicted_at

        -- Semi-structured
    from {{ ref('stg_data_science_deel__credit_control_analytics_prediction') }}
)

select * from final
