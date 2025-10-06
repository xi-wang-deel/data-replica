-- slack_deelers_timezones.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with dim_deelers_information as (

    select *
    from {{ ref('dim_deelers_information') }}

),

stg_slack_deel__users as (

    select *
    from {{ ref('stg_slack_deel__users') }}

),

base as (

    select
        slack_user_id,
        work_email,
        parent_department,
        department_head,
        residence_country_code,
        manager_work_email
    from dim_deelers_information
    where worker_status = 'active'

),

final as (

    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key([
            'base.slack_user_id',
            'base.work_email'
        ]) }} as slack_deelers_timezones_id,

        -- IDs
        base.slack_user_id,

        -- Strings
        base.work_email,
        base.parent_department,
        base.department_head,
        base.residence_country_code,
        base.manager_work_email,
        slack_users.time_zone as slack_time_zone,
        slack_users.time_zone_label as slack_time_zone_label,
        case
            when slack_users.utc_offset_hours >= -12 and slack_users.utc_offset_hours <= -2 then 'Americas SLA'
            when slack_users.utc_offset_hours > -2 and slack_users.utc_offset_hours <= 6 then 'EMEA SLA'
            when slack_users.utc_offset_hours > 6 and slack_users.utc_offset_hours <= 12 then 'APAC SLA'
            else 'Unknown/Other'
        end as slack_sla_timezone,

        -- Numerics
        round(slack_users.utc_offset_hours, 1) as slack_utc_offset_hours,

        -- Booleans


        -- Dates


        -- Timestamps


        -- Semi-structured data


        -- Other


    from stg_slack_deel__users as slack_users
        inner join base
            on slack_users.slack_user_id = base.slack_user_id
    group by all

)

select *
from final
