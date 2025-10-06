{{
  config(
    schema = 'salesforce',
    tags = ['salesforce'],
    enabled = false
) }}

with final as (
    select
        id as opportunity_line_item_id,
        opportunity_id,
        product_code,
        name,
        quantity,
        case
            when dealhub_quantity_c > 0 and year_c = 'Year 1' then total_price / quantity / nullif(dealhub_duration_c, 0)
            when dealhub_quantity_c > 0 and (year_c != 'Year 1' or year_c is null) then 0
            else unit_price
        end as dealhub_unit_price,
        total_price,
        list_price,
        quantity * dealhub_unit_price as line_item_mrr_expected,
        quantity_first_pay_cycle_c * dealhub_unit_price as line_item_initial_mrr,
        created_date::date,
        created_by_id,
        last_modified_date::date,
        last_modified_by_id
    from {{ source('salesforce','opportunity_line_item') }}
    where is_deleted = false
)

select * from final
