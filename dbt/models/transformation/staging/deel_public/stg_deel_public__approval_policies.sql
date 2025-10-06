-- stg_deel_public__approval_policies.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'approval_policy_id',
    tags = ['hourly', 'approvals']
  )
}}

with final as (
    select
        -- IDs
        id as approval_policy_id,
        public_id,
        organization_id,

        -- Strings
        lower(description) as approval_policy_description,
        lower(domain) as approval_policy_domain,
        lower(name) as approval_policy_name,

        -- Numerics
        reminder,
        created_by,
        modified_by,

        -- Booleans
        deletable as is_deletable,
        editable as is_editable,
        reminder is not null as has_reminder,
        array_size(notification_types) >= 1 as has_notification,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        modified_at::timestamp_tz as modified_at,

        -- Semi-structured data
        -- requires using macro first
        {{ fivetran_estuary_variant_mapping('notification_types') }} as notification_types,

    from {{ source('deel_public_stream', 'approval_policies') }}
    where
        "_meta/op" != 'd'
)

select *
from final
