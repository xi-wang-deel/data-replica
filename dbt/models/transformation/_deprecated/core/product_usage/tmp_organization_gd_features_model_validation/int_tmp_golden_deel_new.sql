-- int_tmp_golden_deel_new.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['hourly', 'product'],
    enabled = false
) }}

with final as (
    select
        product_hub.*,
        csm_scoring.* exclude organization_id
    from {{ ref('int_organization_gd_features') }} as product_hub
        left join {{ ref('int_tmp_gd_csm_scoring_new') }} as csm_scoring
            on product_hub.organization_id = csm_scoring.organization_id
)

select *
from final
