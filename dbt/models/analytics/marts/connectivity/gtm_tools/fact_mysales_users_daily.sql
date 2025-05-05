-- fact_mysales_users_daily

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with mysales_events as (  -- Get the mysales events from Amplitude

    select
        event_at::date as event_date,
        profile_id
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

mysales_profiles as (  -- Get the email of the profile_id

    select
        mysales_events.event_date,
        mysales_events.profile_id,
        profiles.email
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
        segment
    from {{ ref('int_salesforce_users_daily') }}
    where
        sales_role in ('AE', 'GWC')
        and is_active = true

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

        active_aes.email,
        active_aes.sales_role,
        active_aes.region,
        active_aes.segment
    from active_aes
        left join mysales_profiles
            on
                active_aes.email = mysales_profiles.email
                and active_aes.reporting_date = mysales_profiles.event_date

)

select *
from final
