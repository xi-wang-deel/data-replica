-- fact_mysales_users_daily

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

{% set start_date = '2025-01-01' %}

with mysales_events as (  -- Page views by profile and day

    select
        event_at::date as event_date,
        profile_id,
        max(coalesce(lower(page_path) = '/sales/quota-credits', false)) as is_viewed_quota_credits,
        max(coalesce(lower(page_path) = '/sales/accounts', false)) as is_viewed_accounts,
        max(coalesce(lower(page_path) = '/sales/book-of-business', false)) as is_viewed_book_of_business,
        max(coalesce(lower(page_path) = '/client-intelligence-hub', false)) as is_viewed_client_intel_hub
    from {{ ref('int_amplitude_events_internal') }}
    where
        event_type = 'Page View'
        and event_area = 'Admin'
        and lower(page_path) in (
            '/sales/quota-credits',
            '/sales/accounts',
            '/sales/book-of-business',
            '/client-intelligence-hub'
        )
        and profile_id is not null
    group by 1, 2

),

mysales_profiles as (  -- Enrich with email from profile table

    select
        mysales_events.event_date,
        mysales_events.profile_id,
        profiles.email,
        mysales_events.is_viewed_quota_credits,
        mysales_events.is_viewed_accounts,
        mysales_events.is_viewed_book_of_business,
        mysales_events.is_viewed_client_intel_hub
    from mysales_events
        inner join {{ ref('int_profile') }} as profiles
            on mysales_events.profile_id = profiles.profile_id

),

active_aes as (  -- Get the active AE users from Salesforce

    select
        partition_date as reporting_date,
        user_id as salesforce_user_id,
        email,
        sales_role,
        region,
        segment,
        products
    from {{ ref('int_salesforce_users_daily') }}
    where
        sales_role in ('AE', 'GWC')
        and is_active = true
        and partition_date >= '{{ start_date }}'

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['active_aes.reporting_date', 'active_aes.salesforce_user_id']) }} as unique_key,
        active_aes.reporting_date,
        active_aes.salesforce_user_id,
        last_value(mysales_profiles.profile_id ignore nulls)
            over (partition by active_aes.salesforce_user_id order by active_aes.reporting_date)
            as profile_id,

        mysales_profiles.email is not null as is_active_mysales_user,  -- Mark AEs active if they viewed a MySales page that day
        coalesce(mysales_profiles.is_viewed_quota_credits, false) as is_viewed_quota_credits,
        coalesce(mysales_profiles.is_viewed_accounts, false) as is_viewed_accounts,
        coalesce(mysales_profiles.is_viewed_book_of_business, false) as is_viewed_book_of_business,
        coalesce(mysales_profiles.is_viewed_client_intel_hub, false) as is_viewed_client_intel_hub,

        active_aes.email,
        active_aes.sales_role,
        active_aes.region,
        active_aes.segment,
        active_aes.products
    from active_aes
        left join mysales_profiles
            on
                active_aes.email = mysales_profiles.email
                and active_aes.reporting_date = mysales_profiles.event_date

)

select *
from final
