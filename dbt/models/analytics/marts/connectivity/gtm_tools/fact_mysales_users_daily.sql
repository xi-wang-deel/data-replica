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

users_combined as (
    select
        user_id,
        partition_date
    from {{ ref('int_salesforce_users_daily') }}
    where
        sales_role in ('AE', 'GWC', 'Solutions Consultant')
        and is_active = true
        and partition_date >= '{{ start_date }}'

    union distinct

    -- Managers of users with sales roles
    select
        manager_id as user_id,
        partition_date
    from {{ ref('int_salesforce_users_daily') }}
    where
        sales_role in ('AE', 'GWC', 'Solutions Consultant')
        and is_active = true
        and partition_date >= '{{ start_date }}'

),

active_sales_users as (

    select
        sales_users.partition_date as reporting_date,
        sales_users.user_id as salesforce_user_id,
        sales_users.email,
        sales_users.sales_role,
        sales_users.region,
        sales_users.segment,
        sales_users.products,
        sales_users.is_manager
    from {{ ref('int_salesforce_users_daily') }} as sales_users
        inner join users_combined
            on
                sales_users.user_id = users_combined.user_id
                and sales_users.partition_date = users_combined.partition_date

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['active_sales_users.reporting_date', 'active_sales_users.salesforce_user_id']) }} as unique_key,
        active_sales_users.reporting_date,
        active_sales_users.salesforce_user_id,
        last_value(mysales_profiles.profile_id ignore nulls)
            over (partition by active_sales_users.salesforce_user_id order by active_sales_users.reporting_date)
            as profile_id,

        mysales_profiles.email is not null as is_active_mysales_user,  -- Mark AEs active if they viewed a MySales page that day
        coalesce(mysales_profiles.is_viewed_quota_credits, false) as is_viewed_quota_credits,
        coalesce(mysales_profiles.is_viewed_accounts, false) as is_viewed_accounts,
        coalesce(mysales_profiles.is_viewed_book_of_business, false) as is_viewed_book_of_business,
        coalesce(mysales_profiles.is_viewed_client_intel_hub, false) as is_viewed_client_intel_hub,
        active_sales_users.is_manager,

        active_sales_users.email,
        active_sales_users.sales_role,
        active_sales_users.region,
        active_sales_users.segment,
        active_sales_users.products
    from active_sales_users
        left join mysales_profiles
            on
                active_sales_users.email = mysales_profiles.email
                and active_sales_users.reporting_date = mysales_profiles.event_date

)

select *
from final
