-- int_deel_it_organization_size_segments

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with organizations as (

    select
        id,
        size
    from {{ ref('stg_deel_it_public__organizations') }}

),

accounts as (

    select
        organization_id,
        company_size_segment
    from {{ ref('int_deel_it_accounts') }}
    where is_customer and not is_deleted

),

size_segment_map as (

    select
        original_size,
        clean_size
    from {{ ref('stg_seeds__deel_it_organization_size_remap') }}

),

final as (

    select
        organizations.id as organization_id,
        size_segment_map.clean_size as company_size_segment
    from organizations
        left join accounts
            on organizations.id = accounts.organization_id
        left join size_segment_map
            on coalesce(
                organizations.size,
                accounts.company_size_segment
            ) = size_segment_map.original_size

)

select *
from final
