-- int_golden_deel.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['hourly', 'product', 'golden_deel'],
) }}

with final as (
    select
        product_hub.*,
        csm_scoring.* exclude organization_id
    from {{ ref('int_organization_gd_features') }} as product_hub
        left join {{ ref('int_gd_csm_scoring') }} as csm_scoring
            on product_hub.organization_id = csm_scoring.organization_id
)

select *
from final
