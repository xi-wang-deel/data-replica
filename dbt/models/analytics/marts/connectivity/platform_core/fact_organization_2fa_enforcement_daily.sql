-- fact_organization_2fa_enforcement_daily.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'platform',
    tags = ['daily']
) }}

with dates as (

    select date
    from {{ ref('dim_date') }}
    where
        date between '2024-08-19'  -- minumum available date
        and current_date

),

enforcements as (

    select *
    from {{ ref('int_2fa_enforcements') }}
    where is_2fa_enforced = true

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['dates.date', 'enforcements.role_setting_id']) }} as unique_key,
        dates.date,
        enforcements.role_setting_id,
        enforcements.role_id,
        enforcements.organization_id,

        enforcements.role_name,
        enforcements.role_scope,

        enforcements.role_setting_created_at,
        enforcements.role_setting_updated_at,
        enforcements.valid_from,
        enforcements.valid_to

    from dates
        inner join enforcements
            on
                dates.date >= enforcements.valid_from::date
                and dates.date <= coalesce(enforcements.valid_to::date, current_date)

)

select *
from final
