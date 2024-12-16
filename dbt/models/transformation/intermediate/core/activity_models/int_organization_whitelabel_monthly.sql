-- int_organization_whitelabel_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['bi_daily']
  )
}}

with date_base as ( -- import month values for date spine

    select distinct first_day_of_month as reporting_month
    from {{ ref('int_date') }}
    where
        date between '2024-06-28'  -- first available date
        and current_date()

),

whitelabel_orgs as (

    select *
    from {{ ref('stg_deel_public__whitelabel_settings') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['date_base.reporting_month', 'whitelabel_orgs.whitelabel_setting_id']) }} as unique_key,
        date_base.reporting_month,
        whitelabel_orgs.organization_id,
        whitelabel_orgs.whitelabel_setting_id,
        whitelabel_orgs.organization_name,
        min(date_base.reporting_month) over (partition by whitelabel_orgs.organization_id) as first_active_month,
        max(date_base.reporting_month) over (partition by whitelabel_orgs.organization_id) as last_active_month,
        whitelabel_orgs.whitelabel_enabled_at,
        whitelabel_orgs.whitelabel_disabled_at

    from date_base
        inner join whitelabel_orgs
            on  -- from enabled to disabled month or current month if still active
                date_base.reporting_month >= date_trunc('month', whitelabel_orgs.whitelabel_enabled_at)
                and date_base.reporting_month <= coalesce(
                    date_trunc('month', whitelabel_orgs.whitelabel_disabled_at),
                    date_trunc('month', current_date())
                )

)

select *
from final
