-- stg_ashby_deel__custom_fields.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people','ashby']
  )
}}

with final as (
    select
        -- IDs
        custom_field_id,
        organization_id,
        imported_id,

        -- Strings
        object_type,
        field_type,
        custom_field_title,
        custom_field_description,
        imported_key,
        referenced_entity_type,
        previous_field_path,
        system_field_identifier,
        import_source,
        substitution_token,

        -- Booleans
        is_required,
        is_private,
        is_date_only_field,
        is_dimension_filter_enabled,
        is_exposable_to_candidate,

        -- Numerics
        priority,

        -- Timestamps
        custom_field_created_at,
        custom_field_updated_at,
        deactivated_at,
        deleted_at,

        -- Semi-structured data
        configuration,
        dimension_filter

    from
        {{ source('shares', 'custom_field') }}
)

select *
from final
