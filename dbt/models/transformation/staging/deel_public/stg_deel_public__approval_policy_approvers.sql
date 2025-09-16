-- stg_deel_public__approval_policy_approvers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'approval_policy_approver_id',
    tags = ['hourly', 'approvals']
  )
}}

with final as (
    select
        -- IDs
        id as approval_policy_approver_id,
        public_id,
        approval_policy_id,
        relationship_type_id,
        NULL as old_team_id,
        NULL as old_hris_profile_id,
        department_role_id,
        substitute_approver_id,
        department_id,
        hris_profile_id,

        -- Strings
        NULL as role_scope_old,
        lower(type) as type,
        lower(relationship) as relationship,
        client_role,

        -- Numerics
        NULL as department_old,
        NULL as department_association_type_old,
        NULL as role_old,
        -- surrounding the column name with double quotes to avoid conflict with reserved keyword "group"
        "group" as approval_group,

        -- Booleans
        is_substitute,

        -- Dates

        -- Timestamps
        flow_published_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(type_specific_config) as type_specific_config,
        {{ fivetran_estuary_variant_mapping('substitution_conditions') }} as substitution_conditions

    from {{ source('deel_public_stream', 'approval_policy_approvers') }}
    where
        "_meta/op" != 'd'
)

select *
from final
