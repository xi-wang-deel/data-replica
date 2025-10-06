-- int_mobile_app__daily_metrics

{{
  config(
    materialized = 'table',
    schema = 'mobile_app',
    tags = ['hourly']
  )
}}

with date_base as (
-- import date values for date spine, only from August 2024, when the mobile app was launched
    select distinct date_trunc(day, date) as date
    from {{ ref('int_date') }}
    where
        date <= current_date()
        and date > '2024-08-01'
),

stores as (
    select distinct store
    from
        {{ ref('int_mobile_app__ratings') }}
),

active_store_spine as (
    select
        date_base.date,
        stores.store
    from
        date_base
        full join stores
),

downloads as (
    select
        'app_store' as store,
        report_date,
        sum(total_downloads) as number_downloads
    from
        {{ ref('stg_itunes_connect__downloads_source_type_report') }}
    group by
        1, 2

    union all

    select
        'google_play' as store,
        report_date,
        install_events
    from
        {{ ref('stg_google_play__stats_installs_overview') }}
),

crashes as (
    select
        'app_store' as store,
        report_date,
        sum(crashes) as number_crashes
    from
        {{ ref('stg_itunes_connect__crashes_app_version_device_report') }}
    group by
        1, 2

    union all

    select
        'google_play' as store,
        report_date,
        daily_crashes
    from
        {{ ref('stg_google_play__stats_crashes_overview') }}
),

uninstalls as (
    select
        'app_store' as store,
        report_date,
        sum(deletions) as number_uninstalls
    from
        {{ ref('stg_itunes_connect__usage_app_version_source_type_report') }}
    group by
        1, 2

    union all

    select
        'google_play' as store,
        report_date,
        uninstall_events
    from
        {{ ref('stg_google_play__stats_installs_overview') }}
),

ratings as (
    select
        store,
        last_modified_at::date as date,
        sum(rating) as total_rating,
        count(distinct review_id) as number_reviews
    from
        {{ ref('int_mobile_app__ratings') }}
    group by
        1, 2
),

logins as (
    select
        iff(operating_system = 'android', 'google_play', 'app_store') as store,
        created_at::date as date,
        count(distinct profile_event_id) as number_logins,
        count(distinct iff(otp_provider = 'deel_app' and grant_type = 'mobileapp2FA', profile_event_id, null)) as number_mobile_2fa_logins,
        count(distinct iff(otp_provider = 'deel_app' and grant_type = 'qr', profile_event_id, null)) as number_mobile_qr_logins
    from
        {{ ref('stg_deel_public__profile_events') }}
    where
        type = 'login'
        and platform = 'mobile'
    group by
        all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['cross_join.date', 'cross_join.store']) }} as unique_key,
        cross_join.date,
        cross_join.store,
        logins.number_logins,
        logins.number_mobile_2fa_logins,
        logins.number_mobile_qr_logins,
        ratings.number_reviews,
        ratings.total_rating,
        downloads.number_downloads,
        uninstalls.number_uninstalls,
        crashes.number_crashes
    from
        active_store_spine as cross_join
        left join logins
            on
                cross_join.date = logins.date
                and cross_join.store = logins.store
        left join ratings
            on
                cross_join.date = ratings.date
                and cross_join.store = ratings.store
        left join downloads
            on
                cross_join.date = downloads.report_date
                and cross_join.store = downloads.store
        left join uninstalls
            on
                cross_join.date = uninstalls.report_date
                and cross_join.store = uninstalls.store
        left join crashes
            on
                cross_join.date = crashes.report_date
                and cross_join.store = crashes.store
)

select *
from final
