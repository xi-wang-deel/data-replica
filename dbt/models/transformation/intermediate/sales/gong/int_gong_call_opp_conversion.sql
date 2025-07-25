-- int_gong_call_opp_conversion.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['bi_daily']
) }}

with gong_calls as (
    select * exclude (unique_key)
    from {{ ref('int_gong_calls_enriched') }}
),

final as ( -- use the parsed opp id to bring opp results to conversation level data
    select
        {{ dbt_utils.generate_surrogate_key(['ct.conversation_id', 'ct.opportunity_id', 'oli.line_item_id', 'ct.call_tracker_name',
            'ct.call_tracker_type', 'oli.product_code']) }} as unique_key,
        ct.*,
        oli.product_code,
        oli.line_item_id,
        o.is_won as is_opportunity_won
    from
        gong_calls as ct
        left join {{ ref('stg_salesforce_deel__opportunities') }} as o
            on ct.opportunity_id = o.opportunity_id
        left join {{ ref('stg_salesforce_deel__opportunity_line_items') }} as oli
            on o.opportunity_id = oli.opportunity_id
)

select *
from final
