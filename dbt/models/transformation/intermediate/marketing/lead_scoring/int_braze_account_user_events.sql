-- int_braze_account_user_events

{{ config(
   materialized = 'table',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

-- Importing and clean CTEs: apply 30min to clean
with emails_opened as (
    select
        *,
        lag(open_time) over (partition by external_user_id order by open_time, campaign_id) as previous_open_time
    from {{ ref('stg_braze__email_open') }}
    where campaign_id is not null
    -- Filter out events that are less than 30 minutes apart
    qualify
        datediff('minutes', previous_open_time, open_time) >= 30
        or previous_open_time is null
),

emails_clicked as (
    select
        *,
        lag(click_time) over (partition by external_user_id order by click_time, campaign_id) as previous_click_time
    from {{ ref('stg_braze__email_click') }}
    where campaign_id is not null
    -- Filter out events that are less than 30 minutes apart
    qualify
        datediff('minutes', previous_click_time, click_time) >= 30
        or previous_click_time is null
),

banners_clicked as (
    select
        *,
        lag(click_time) over (partition by external_user_id order by click_time, campaign_id) as previous_click_time
    from {{ ref('stg_braze__contentcard_click') }}
    where campaign_id is not null
    -- Filter out events that are less than 30 minutes apart
    qualify
        datediff('minutes', previous_click_time, click_time) >= 30
        or previous_click_time is null
),

marketing_campaigns as (
    select * from {{ ref('int_tmp_marketing_campaigns') }}
    where
        utm_source = 'braze'
        and marketing_program = 'customer_braze_communications'
        and campaign_id is not null
),

account_users as (
    select * from {{ ref('int_account_users') }}
),

email_events as (
    select
        external_user_id,
        open_time::timestamp_ntz as event_at,
        'email_opened' as event_action,
        campaign_id
    from emails_opened

    union all

    select
        external_user_id,
        click_time::timestamp_ntz as event_at,
        'email_clicked' as event_action,
        campaign_id
    from emails_clicked
),

-- Currently only Newsletter opens and clicks
email_events_mapped as (
    select
        eu.external_user_id as user_id,
        eu.event_at,
        eu.event_at::date as event_date,
        eu.event_action,
        'newsletter' as event_category,
        mc.campaign_name as event_label,
        null as event_override_attribute,
        null as event_host,
        mc.campaign_name as event_asset,
        nullif(mc.primary_product_code, 'no_primary_product_attributed') as event_products_of_interest
    from email_events as eu
        inner join marketing_campaigns as mc
            on eu.campaign_id = mc.campaign_id
    where mc.campaign_name like '%newsletter%'

),

-- Any banner clicks
banner_events_mapped as (
    select distinct
        bc.external_user_id as user_id,
        bc.click_time::timestamp_ntz as event_at,
        bc.click_time::date as event_date,
        'banner_clicked' as event_action,
        null as event_category,
        mc.campaign_name as event_label,
        null as event_override_attribute,
        null as event_host,
        mc.campaign_name as event_asset,
        nullif(mc.primary_product_code, 'no_primary_product_attributed') as event_products_of_interest
    from banners_clicked as bc
        inner join marketing_campaigns as mc
            on bc.campaign_id = mc.campaign_id
),

events_unioned as (
    select * from email_events_mapped

    union all

    select * from banner_events_mapped
),

with_account_users as (
    select
        eu.*,
        au.account_user_id,
        greatest_ignore_nulls(eu.event_at, au.account_user_created_at) as last_modified_at
    from events_unioned as eu
        inner join account_users as au
            on eu.user_id = au.deel_user_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['account_user_id', 'event_action', 'event_category', 'event_label', 'event_at']
        ) }} as unique_key,
        *
    from with_account_users
)

select * from final
