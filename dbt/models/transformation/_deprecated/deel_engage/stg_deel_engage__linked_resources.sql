-- stg_deel_engage__linked_resources

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'linked_resource_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as linked_resource_id,
        linkable_id,
        resourceable_id,
        created_by_company_user_id,
        company_id,
        duplicated_from_id,

        -- Strings
        {{ convert_pascal_to_snake_case('linkable_type') }} as linkable_type,
        {{ convert_pascal_to_snake_case('resourceable_type') }} as resourceable_type,

        -- Booleans
        is_mandatory,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
        deleted_at,

    from {{ source('zavvy_public', 'linked_resources') }}
    where
        _fivetran_deleted = false
)

select * from final
