-- fact_webhook_subscriptions_daily.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['daily']
) }}

with dates as (

    select date
    from {{ ref('dim_date') }}
    where date between '2022-11-04' and current_date

),

enabled_webhooks as (

    select *
    from {{ ref('stg_deel_oauth2__webhooks') }}
    where webhook_status = 'enabled'

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['dates.date', 'webhooks.webhook_id']) }} as pk,
        dates.date,
        webhooks.webhook_id,
        webhooks.organization_id,

        webhooks.webhook_name,
        webhooks.api_version,
        webhooks.webhook_type,
        webhooks.webhook_url,
        webhooks.webhook_events,
        webhooks.webhook_description,

        webhooks.is_internal,
        webhooks.is_hidden,

        webhooks.created_at,
        webhooks.updated_at,
        webhooks.valid_from,
        webhooks.valid_to

    from dates
        inner join enabled_webhooks as webhooks
            on
                dates.date >= webhooks.valid_from::date
                and dates.date < webhooks.valid_to::date

)

select * from final
