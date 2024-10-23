-- fact_deel_it_saas_subscriptions.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        organization_id,

        -- strings

        -- numerics
        organization_size,

        -- booleans
        has_activated,
        has_churned,
        is_currently_churned,
        is_latest_date_month,
        was_subscribed,
        was_subscribed_prior_month,

        -- dates
        date_month,
        latest_activation_date,
        latest_churn_date

    from {{ ref('stg_hofy_s3__saas_subscriptions') }}

)

select * from final
