-- int_webhook_subscriptions_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['daily']
  )
}}

with all_months as (

    select distinct first_day_of_month as activity_month
    from {{ ref('int_date') }}
    where
        date between '2022-11-04' -- minimum created_at of webhooks
        and current_date()

),

enabled_webhooks_monthly as (

    select *
    from {{ ref('stg_deel_oauth2__webhooks') }}
    where webhook_status = 'enabled'

),

-- orgs subscribed to a webhook per month
final as (

    select
        {{ dbt_utils.generate_surrogate_key(['all_months.activity_month', 'webhooks.webhook_id']) }} as unique_key,
        all_months.activity_month,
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
        webhooks.is_deleted,

        webhooks.created_at,
        webhooks.updated_at,
        webhooks.valid_from,
        webhooks.valid_to

    from all_months
        inner join enabled_webhooks_monthly as webhooks
            on
                all_months.activity_month >= date_trunc('month', webhooks.valid_from)
                and all_months.activity_month <= date_trunc('month', webhooks.valid_to)
    qualify  /* keep the most recent version of each webhook per activity month */
        row_number() over (partition by webhooks.webhook_id, all_months.activity_month order by webhooks.valid_from desc) = 1

)

select *
from final
