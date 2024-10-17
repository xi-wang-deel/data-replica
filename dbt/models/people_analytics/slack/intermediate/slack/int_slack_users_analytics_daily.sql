{{ config(
    schema = 'slack_deel',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    tags = ['people'],
    materialized = 'view',
) }}

with slack_data as (
    select
        *,
        max(user_claimed_at) over (partition by work_email)::date as user_claimed_date
    from {{ ref('stg_slack_deel__analytics_members') }}
),

deelers_information as (
    select
        preferred_name,
        work_email,
        job_title,
        residence_country as location,
        manager_preferred_name,
        department
    from {{ ref('dim_deelers_categorization') }}
),

final as (
    select
        sd.unique_key,
        sd.slack_user_id,
        sd.user_claimed_date,
        sd.date,
        sd.work_email,
        di.preferred_name,
        di.job_title,
        di.location,
        di.manager_preferred_name,
        di.department,
        sd.channel_messages_posted_count,
        sd.files_added_count,
        sd.messages_posted_count,
        sd.reactions_added_count,
        sd.search_count,
        sd.slack_calls_count,
        sd.slack_huddles_count,
        sd.total_calls_count,
        sd.is_active,
        sd.is_active_android,
        sd.is_active_apps,
        sd.is_active_desktop,
        sd.is_active_ios,
        sd.is_active_slack_connect,
        sd.is_active_workflows,
        sd.is_billable_seat,
        sd.is_guest,
        sd.user_claimed_date = '1970-01-01' as was_never_claimed

    from slack_data as sd
        left join deelers_information as di
            on sd.work_email = di.work_email

)

select * from final
