-- stg_deel_public_stream__customfields_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as custom_field_id,

        -- IDs
        data_change_approval_policy_id,
        public_id,
        teamid,
        organizationid,
        provided_by,

        -- Strings
        description,
        name,
        currency,
        group_permission_set,
        association_name,
        defaultvalue,
        "_meta/op" as meta_op,
        field_placement,
        type,

        -- Numerics

        -- Booleans
        is_multiselect,
        is_sensitive,
        enable_associations,
        required,
        is_enabled,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        "values" as field_values,
        only_for_worker_types,

        -- Other
        createdat,
        deletedat,
        flow_published_at,
        updatedat

    from {{ source('deel_public_stream', 'customfields_live') }}
    where "_meta/op" != 'd'
)

select *
from final
