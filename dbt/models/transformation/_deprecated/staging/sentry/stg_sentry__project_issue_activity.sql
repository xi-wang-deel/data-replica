-- stg_sentry__project_issue_activity

{{
  config(
    materialized = 'view',
    schema = 'sentry',
    tags = ['daily'],
    enabled = false
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['project_issue_id', 'id']) }} as pk,

        -- IDs
        project_issue_id,
        id as project_issue_activity_id,

        -- Strings
        type as project_issue_activity_type,
        user_username as project_issue_activity_user_username,
        user_avatar_url as project_issue_activity_user_avatar_url,
        user_name as project_issue_activity_user_name,
        user_email as project_issue_activity_user_email,

        -- Numerics

        -- Booleans
        user_is_active,
        user_is_superuser,
        user_is_managed,
        user_has_2_factor_authentication,
        user_is_staff,
        _fivetran_deleted,
        user_has_password_auth,

        -- Dates

        -- Timestamps
        user_last_active as user_last_active_at,
        user_last_login as user_last_login_at,
        _fivetran_synced,
        date_created as created_at,
        user_date_joined as user_joined_at,

        -- Semi-structured data
        data as project_issue_activity_data,
        user_experiments as project_issue_activity_user_experiments

        -- Other

    from {{ source('sentry', 'project_issue_activity') }}
    where _fivetran_deleted = false
)

select *
from final
