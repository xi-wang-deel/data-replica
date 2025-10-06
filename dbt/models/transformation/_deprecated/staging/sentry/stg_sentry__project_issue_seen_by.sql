-- stg_sentry__project_issue_seen_by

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
        id as project_issue_seen_by_id,
        project_issue_id,
        author_avatar_uuid,

        -- Strings
        author_avatar_type as project_issue_seen_by_author_avatar_type,
        name as project_issue_seen_by_name,
        email as project_issue_seen_by_email,
        avatar_url as project_issue_seen_by_avatar_url,
        username as project_issue_seen_by_username,

        -- Numerics

        -- Booleans
        has_password_auth,
        is_managed,
        _fivetran_deleted,
        is_active,
        is_staff,
        is_superuser,
        has_2_factor_authentication,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        last_login as user_last_login_at,
        last_seen as user_last_seen_at,
        date_joined as user_joined_at,
        last_active as user_last_active_at,

        -- Semi-structured data
        experiments as project_issue_seen_by_experiments

        -- Other

    from {{ source('sentry', 'project_issue_seen_by') }}
    where _fivetran_deleted = false
)

select *
from final
