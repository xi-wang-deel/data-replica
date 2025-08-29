-- dim_deel_engage_ats_organizations

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily','engage']
) }}

with final as (
    select
        -- Primary Key
        organization_features_id,

        -- Timestamps
        departments_and_teams_sync_with_deel_hr_enabled_at,
        departments_and_teams_last_synced_with_deel_hr_at,
        locations_sync_with_deel_hr_enabled_at,
        locations_last_synced_with_deel_hr_at,
        org_created_at,
        organization_feature_created_at,
        organization_feature_deleted_at,
        feature_created_at,

        -- IDs
        created_by_hris_organization_user_id,
        organization_id,
        feature_id,

        -- Booleans
        is_candidate_consent_required,
        is_dwd_enabled,

        -- Numerics
        candidate_id_sequence_current_value,
        application_id_sequence_current_value,
        count_scheduled_interviews,

        -- Strings
        slug,
        label,
        name,
        dwd_type
    from {{ ref('int_deel_engage_ats_organizations') }}

)

select *
from final
