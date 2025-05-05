-- mobile_app_metrics_daily.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobile_app',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}


with final as (
    select
        unique_key,
        date,
        store,
        number_logins,
        number_mobile_2fa_logins,
        number_mobile_qr_logins,
        number_reviews,
        total_rating,
        number_downloads,
        number_uninstalls,
        number_crashes
    from
        {{ ref('int_mobile_app__daily_metrics') }}
)

select *
from final
