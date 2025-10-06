-- dim_deel_engage_company_users

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        company_users.company_user_id,
        company_users.company_id,
        company_users.user_id,
        company_users.invited_by_user_id,
        company_users.slack_user_id,
        company_users.ms_teams_user_id,
        company_users.ms_bot_teams_channel_acc_id,
        company_users.latest_analytics_company_user_snapshot_id,
        company_users.sendinblue_contact_id,
        company_users.email,
        company_users.invite_code,
        company_users.mailchimp_subscriber_hash,
        company_users.job_title,
        company_users.work_email,
        company_users.private_email,
        company_users.timezone_name,
        company_users.auto_generated_tz_name,
        company_users.is_ms_teams_guest,
        company_users.should_send_invitation,
        company_users.is_active_on_deel_engage,
        company_users.date_of_birth,
        company_users.hire_date,
        company_users.delete_requested_at,
        company_users.invite_expires_at,
        company_users.created_at,
        company_users.updated_at,
        company_users.hired_at,
        company_users.termination_at,
        company_users.last_invite_scheduled_at,
        company_users.active_on_deel_engage_at,
        company_users.soft_deleted_at,
        company_users._fivetran_synced,
        users.first_name,
        users.last_name
    from {{ ref('stg_deel_engage__company_users') }} as company_users
        inner join {{ ref('stg_deel_engage__users') }} as users
            on company_users.user_id = users.user_id
)

select * from final
