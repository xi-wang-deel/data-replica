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
        quantity * unit_price as line_item_mrr_expected,
        quantity_first_pay_cycle_c * unit_price as line_item_initial_mrr,
        created_date::date,
        created_by_id,
        last_modified_date::date,
        last_modified_by_id
    from {{ source('salesforce','opportunity_line_item') }} o
    where o.is_deleted = false
)

select * from final
