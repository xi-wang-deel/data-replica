{{
  config(
    schema = 'salesforce',
    tags = ['salesforce']
) }}
with final as (
    select
        o.id as opportunity_line_item_id,
        opportunity_id,
        product_code,
        name,
        quantity,
        total_price,
        unit_price,
        list_price,
        quantity * total_price as line_item_mrr_expected,
        created_date::date,
        created_by_id,
        last_modified_date::date,
        last_modified_by_id
    from {{ source('salesforce','opportunity_line_item') }} o
    where o.is_deleted = false
)

select * from final
