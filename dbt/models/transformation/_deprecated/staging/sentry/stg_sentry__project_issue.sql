-- stg_sentry__project_issue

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

        -- IDs
        short_id,
        first_release_id,
        id as project_issue_id,
        project_id,
        last_release_id,

        -- Strings
        metadata_title as project_issue_metadata_title,
        status as project_issue_status,
        substatus as project_issue_substatus,
        type as project_issue_type,
        platform as project_issue_platform,
        metadata_in_app_frame_mix as project_issue_metadata_in_app_frame_mix,
        permalink as project_issue_permalink,
        regexp_replace(permalink, '/$', '') as project_issue_sentry_link,
        metadata_filename as project_issue_metadata_filename,
        level as project_issue_level,
        issue_type as project_issue_issue_type,
        title as project_issue_title,
        culprit as project_issue_culprit,
        issue_category as project_issue_issue_category,
        metadata_type as project_issue_metadata_type,
        metadata_value as project_issue_metadata_value,
        priority as project_issue_priority,
        metadata_function as project_issue_metadata_function,
        organization_slug as project_issue_organization_slug,

        -- Numerics
        user_count as project_issue_user_count,
        count as project_issue_count,
        num_comment as project_issue_num_comment,
        metadata_initial_priority as project_issue_metadata_initial_priority,

        -- Booleans
        is_subscribed,
        is_public,
        is_bookmarked,
        _fivetran_deleted,
        is_unhandled,
        has_seen,
        metadata_display_title_with_tree_label,

        -- Dates

        -- Timestamps
        last_seen as last_seen_at,
        first_seen as first_seen_at,
        _fivetran_synced,

        -- Semi-structured data
        status_details,
        plugin_issue,
        assigned_to,
        participants,
        plugin_context,
        metadata_sdk,
        annotations,
        plugin_action,
        subscription_detail,
        metadata_seer_similarity

        -- Other

    from {{ source('sentry', 'project_issue') }}
    where _fivetran_deleted = false
)

select *
from final
