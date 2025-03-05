-- dim_deel_engage_ats_organizations

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'ats','engage']
) }}

with final as (
    select
        fo.organization_features_id,
        fo.organization_id,
        fo.feature_id,
        fo.created_by_hris_organization_user_id,
        fo.created_at as organization_feature_created_at,
        fo.deleted_at as organization_feature_deleted_at,
        a.is_candidate_consent_required,
        a.candidate_id_sequence_current_value,
        a.application_id_sequence_current_value,
        a.name,
        a.departments_and_teams_sync_with_deel_hr_enabled_at,
        a.departments_and_teams_last_synced_with_deel_hr_at,
        a.locations_sync_with_deel_hr_enabled_at,
        a.locations_last_synced_with_deel_hr_at,
        a.created_at as org_created_at,
        f.slug,
        f.label,
        f.created_at as feature_created_at
    from {{ ref('stg_deel_ats__organization_features') }} as fo
        left join {{ ref('stg_deel_ats__organizations') }} as a
            on fo.organization_id = a.ats_organization_id
        left join {{ ref('stg_deel_ats__features') }} as f
            on fo.feature_id = f.features_id

)

select *
from final
