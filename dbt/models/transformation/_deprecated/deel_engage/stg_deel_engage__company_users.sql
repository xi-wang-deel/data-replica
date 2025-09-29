--- stg_deel_engage__company_users

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'company_user_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id::varchar as company_user_id,
        company_id,
        user_id,
        invited_by_user_id,
        slack_user_id,
        ms_teams_user_id,
        ms_bot_teams_channel_acc_id,
        latest_analytics_company_user_snapshot_id,
        sendinblue_contact_id,

        -- Strings
        email,
        invite_code,
        mailchimp_subscriber_hash,
        job_title,
        work_email,
        private_email,
        timezone_name,
        auto_generated_tz_name,

        -- Numerics

        -- Booleans
        ms_teams_is_guest as is_ms_teams_guest,
        should_send_invitation,
        is_active_on_zavvy as is_active_on_deel_engage,

        -- Dates
        date_of_birth,
        hire_date,

        -- Timestamps
        delete_requested_at,
        invite_expires_at,
        created_at,
        updated_at,
        hired_at,
        termination_at,
        last_invite_scheduled_at,
        active_on_zavvy_at as active_on_deel_engage_at,
        soft_deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('zavvy_public', 'company_users') }} as company_users
    where
        _fivetran_deleted = false
        -- filtering out test users
        and not exists (
            select 1
            from {{ ref('stg_deel_engage__company_sample_objects') }} as objects
            where
                objects.objectable_id = company_users.id
                and objects.objectable_type = 'CompanyUser'
        )
        and not email ilike any ('%zage.life%', '%zavvy.io%', '%thelifecompany.com%')
)

select *
from final
