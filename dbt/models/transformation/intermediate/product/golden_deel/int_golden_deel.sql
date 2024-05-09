-- int_golden_deel.sql

{{ config(
    materialized = 'table',
    schema = 'product',
    unique_key = 'organization_id',
    tags = ['hourly', 'product'],
) }}

with final as (
    select
        product_hub.*,
        csm_scoring.* exclude organization_id
        --obm_scoring.* exclude organization_id
    from {{ ref('int_gd_product_hub') }} as product_hub
        left join {{ ref('int_gd_csm_scoring') }} as csm_scoring
            on product_hub.organization_id = csm_scoring.organization_id
--     left join {{ ref('int_gd_obm_scoring') }} as obm_scoring
--         on obm_scoring.organization_id = product_hub.organization_id
)

select *
from final
