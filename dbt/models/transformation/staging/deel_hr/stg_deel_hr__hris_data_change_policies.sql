-- stg_deel_hr__hris_data_change_policies.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id as data_change_policy_id,
        created_by as created_by_profile_id,
        modified_by as modified_by_profile_id,
        approval_policy_id,
        organization_id,
        -- Strings
        name as data_change_policy_name,
        description as data_change_policy_description,
        --Booleans
        is_enabled_worldwide,
        is_default as is_default_data_change_policy,
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        -- Semi-structured data
        enabled_countries,
        disabled_countries,
        fields as data_change_policy_fields

    from {{ source('deel_public_stream', 'hris_data_change_policies') }}
    where "_meta/op" != 'd'
)

select *
from final
