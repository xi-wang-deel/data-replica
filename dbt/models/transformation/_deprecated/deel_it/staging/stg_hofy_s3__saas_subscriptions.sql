-- stg_hofy_s3__saas_subscriptions.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_saas_subscriptions') }}

),

renamed as (

    select
        "date_month" as date_month,
        "has_activated" as has_activated,
        "has_churned" as has_churned,
        "is_currently_churned" as is_currently_churned,
        "is_latest_date_month" as is_latest_date_month,
        "latest_activation_date" as latest_activation_date,
        "latest_churn_date" as latest_churn_date,
        "organization_id" as organization_id,
        "organization_size" as organization_size,
        "was_subscribed" as was_subscribed,
        "was_subscribed_prior_month" as was_subscribed_prior_month

    from source

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(
            [
                'organization_id',
                'date_month'
            ]
        ) }} as unique_key,
        *
    from renamed

)

select * from final
