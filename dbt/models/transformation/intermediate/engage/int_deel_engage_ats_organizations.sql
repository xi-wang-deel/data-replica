-- int_deel_engage_ats_organizations

{{ config(
    materialized = 'table',
    schema = 'engage',
    unique_key = 'organization_features_id',
    tags = ['daily', 'engage']
) }}

with scheduled_interviews as (
    select
        organization_id,
        count(distinct scheduled_interview_id) as count_scheduled_interviews
    from {{ ref('stg_deel_ats__scheduled_interviews') }}
    group by all
),


final as (
    select
        -- Primary Key
        fo.organization_features_id,

        -- Timestamps
        a.departments_and_teams_sync_with_deel_hr_enabled_at,
        a.departments_and_teams_last_synced_with_deel_hr_at,
        a.locations_sync_with_deel_hr_enabled_at,
        a.locations_last_synced_with_deel_hr_at,
        a.created_at as org_created_at,
        fo.created_at as organization_feature_created_at,
        fo.deleted_at as organization_feature_deleted_at,
        f.created_at as feature_created_at,

        -- IDs
        fo.created_by_hris_organization_user_id,
        fo.organization_id,
        fo.feature_id,

        -- Booleans
        a.is_candidate_consent_required,
        co.is_dwd_enabled,

        -- Numerics
        a.candidate_id_sequence_current_value,
        a.application_id_sequence_current_value,
        si.count_scheduled_interviews,

        -- Strings
        f.slug,
        f.label,
        a.name,
        co.dwd_type_slug as dwd_type
    from {{ ref('stg_deel_ats__organization_features') }} as fo
        left join {{ ref('stg_deel_ats__organizations') }} as a
            on fo.organization_id = a.ats_organization_id
        left join {{ ref('stg_deel_ats__features') }} as f
            on fo.feature_id = f.features_id
        left join {{ ref('stg_deel_ats__calcom_organizations') }} as co
            on co.organization_id = a.ats_organization_id
        left join scheduled_interviews as si
            on si.organization_id = a.ats_organization_id

)

select *
from final
