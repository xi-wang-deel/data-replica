-- fact_compliance_newsletter_subscriptions

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product_growth',
    tags = ['bi_daily']
) }}

with client_subscriptions as (

    select
        {{ dbt_utils.generate_surrogate_key(['profile_id', 'created_at']) }} as unique_key,
        null as compliance_newsletter_user_id,
        profile_id,
        organization_id,

        'client' as user_type,
        'deel_app' as subscription_source,
        frequency,
        countries,
        compliance_categories,

        created_at as subscribed_at,
        updated_at

    from {{ ref('stg_deel_public__compliance_email_notification_preferences') }}
    where is_subscribed = true

),

prospect_subscriptions as (

    select
        {{ dbt_utils.generate_surrogate_key(['compliance_newsletter_user_id', 'created_at']) }} as unique_key,
        compliance_newsletter_user_id,
        null as profile_id,
        null as organization_id,

        'prospect' as user_type,
        subscription_source,
        frequency,
        countries,
        compliance_categories,

        email_verified_at as subscribed_at,
        updated_at

    from {{ ref('int_compliance_newsletter_prospect_subscriptions') }}
    where is_subscribed = true

),

final as (

    select * from client_subscriptions
    union all
    select * from prospect_subscriptions

)

select *
from final
