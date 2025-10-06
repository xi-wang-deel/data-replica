-- stg_seeds__deel_it_organization_size_remap

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        original_size,
        clean_size
    from {{ ref('organization_size_remap') }}

)

select *
from final
