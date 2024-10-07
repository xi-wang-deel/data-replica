-- fact_mobility_process_quote_items

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'quote_item_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        items.quote_item_id,
        items.quote_id,
        items.amount as quote_item_amount,
        items.usd_amount as quote_item_usd_amount,
        items.created_at as quote_item_created_at,
        types.name as quote_item_type_name,
        types.description as quote_item_type_description,
        types.report_type as quote_item_type_report_type
    from
        {{ ref('stg_deel_mobility__process_quote_items') }} as items
        left join {{ ref('stg_deel_mobility__quote_item_type') }} as types
            on items.quote_item_type_id = types.quote_item_type_id
)

select * from final
