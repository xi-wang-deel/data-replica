-- stg_deel_engage__linked_resources

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'linked_resource_id',
    tags = ['daily', 'engage']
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
        linkable_type,
        resourceable_type,

        -- Booleans
        is_mandatory,

        -- Dates
        deleted_at,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'linked_resources') }}
    where
        _fivetran_deleted = false
)

select * from final
