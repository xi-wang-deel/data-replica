-- stg_seeds__deel_it_acquisition_channel_taxonomy

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['raw_lead_source_category', 'raw_lead_source', 'customer_acquisition_channel_l1']) }} as unique_key,
        raw_lead_source_category,
        raw_lead_source,
        customer_acquisition_channel_l1
    from {{ ref('acquisition_channel_taxonomy') }}

)

select *
from final
