-- stg_deel_public__custom_fields.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as custom_field_id,
        teamid as team_id,
        organizationid as organization_id,
        data_change_approval_policy_id,

        -- Strings
        field_placement,
        description,
        "values" as possible_values,
        defaultvalue as default_value,
        provided_by as provided_by_client_or_worker,
        name,
        type,
        currency,
        association_name,
        group_permission_set,

        -- Booleans
        required as is_required,
        is_enabled,
        is_sensitive,
        is_multiselect,
        enable_associations as are_associations_enabled,

        -- Array
        {{ fivetran_estuary_variant_mapping('only_for_worker_types') }} as only_for_worker_types,

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at

    from {{ source('deel_public_stream', 'customfields') }}
    where "_meta/op" != 'd'
)

select *
from final
