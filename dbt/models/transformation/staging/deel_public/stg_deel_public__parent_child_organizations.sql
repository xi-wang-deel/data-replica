-- stg_deel_public__parent_child_organizations

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id as unique_key,
        parent_organization_id,
        child_organization_id,

        -- Strings
        lower(status) as hierarchy_status,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'parent_child_organizations') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_org_id('parent_organization_id') }}

)

select *
from final
