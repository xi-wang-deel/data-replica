-- stg_seeds__deel_it_revenue_streams_map

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['revenue_stream_id', 'invoice_entry_type']) }} as unique_key,
        revenue_stream_id,
        invoice_entry_type,
        revenue_stream_name
    from {{ ref('revenue_stream_map') }}

)

select *
from final
