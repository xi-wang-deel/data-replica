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
        team_id_old as old_team_id,
        hris_profile_id_old as old_hris_profile_id,
        department_role_id,
        substitute_approver_id,
        department_id,
        hris_profile_id,

        -- Strings
        role_scope_old,
        lower(type) as type,
        lower(relationship) as relationship,
        client_role,

        -- Numerics
        department_old,
        department_association_type_old,
        role_old,
        -- surrounding the column name with double quotes to avoid conflict with reserved keyword "group"
        "GROUP" as approval_group,

        -- Booleans
        is_substitute,

        -- Dates

        -- Timestamps
        _fivetran_synced,

        -- Semi-structured data
        type_specific_config,
        substitution_conditions

    from {{ source('deel_public', 'approval_policy_approvers') }}
    where
        _fivetran_deleted = false
)

select *
from final
