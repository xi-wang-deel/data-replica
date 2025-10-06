-- stg_sentry__project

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
        organization_id,
        id as project_id,

        -- Strings
        name as project_name,
        platform as project_platform,
        grouping_config as project_grouping_config,
        slug as project_slug,
        organization_slug as project_organization_slug,
        status as project_status,
        avatar_type as project_avatar_type,
        security_token as project_security_token,
        secondary_grouping_config as project_secondary_grouping_config,
        latest_release_version as project_latest_release_version,
        subject_template as project_subject_template,
        options_filters_releases as project_options_filters_releases,
        color as project_color,

        -- Numerics
        digests_max_delay as project_digests_max_delay,
        processing_issue as project_processing_issue,
        resolve_age as project_resolve_age,
        digests_min_delay as project_digests_min_delay,
        secondary_grouping_expiry as project_secondary_grouping_expiry,

        -- Booleans
        has_session,
        is_bookmarked,
        scrub_ip_address,
        has_profile,
        options_sentry_replay_hydration_error_issues,
        options_sentry_csp_ignored_sources_defaults,
        is_internal,
        verify_ssl,
        has_minified_stack_trace,
        options_filters_react_hydration_errors,
        has_feedback,
        first_transaction_event,
        has_access,
        options_filters_chunk_load_error,
        data_scrubber_default,
        is_public,
        scrape_javascript,
        options_sentry_feedback_user_report_notifications,
        options_sentry_feedback_ai_spam_detection,
        is_member,
        options_feedback_branding,
        options_sentry_replay_rage_click_issues,
        has_replay,
        symbolication_degraded,
        has_new_feedback,
        has_monitor,
        _fivetran_deleted,
        options_quotas_spike_protection_disabled,
        data_scrubber,
        has_custom_metric,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        first_event as first_event_at,
        date_created as created_at,

        -- Semi-structured data
        latest_release as project_latest_release,
        symbol_sources as project_symbol_sources,
        safe_field as project_safe_field,
        sensitive_field as project_sensitive_field

        -- Other

    from {{ source('sentry', 'project') }}
    where _fivetran_deleted = false
)

select *
from final
