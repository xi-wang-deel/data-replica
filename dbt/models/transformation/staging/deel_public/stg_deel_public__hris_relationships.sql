-- stg_deel_public__hris_relationships.sql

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
        id as hris_relationship_id,
        hris_relationship_type_id,
        parent_hris_profile_id,
        child_hris_profile_id,

        -- Timestamps
        created_at,
        updated_at
    from {{ source('deel_public', 'hris_relationships') }}
    where _fivetran_deleted = false
)

select *
from final
