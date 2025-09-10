-- int_deel_it_contributions_from_equipment

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with original_rental_contract_ids as (

    select
        id,
        original_rental_contract_id
    from {{ ref('int_deel_it_rental_contracts') }}

),

filtered_rental_contracts as (

    select id
    from {{ ref('int_deel_it_rental_contracts') }}
    where
        status = 'pending'
        and was_ever_assigned = false

),

tcv_rows as (

    select
        tcv.contract_id,
        tcv.reporting_date,
        tcv.reporting_type,
        tcv.rental_contract_id,
        tcv.purchase_contract_id,
        original_rental_contract_ids.original_rental_contract_id,
        tcv.tcv_usd,
        tcv.tcv_discount_usd
    from {{ ref('int_deel_it_equipment_tcv') }} as tcv
        left join original_rental_contract_ids
            on tcv.rental_contract_id = original_rental_contract_ids.id
    where
        (
            tcv.rental_contract_id not in (select filtered_rental_contracts.id from filtered_rental_contracts)
            or tcv.rental_contract_id is null
        )
        and tcv.contract_id is not null

),

tcv as (

    select
        tcv_rows.contract_id,
        case
            when tcv_rows.rental_contract_id is not null then 'rental'
            when tcv_rows.purchase_contract_id is not null then 'purchase'
        end as contract_item_type,
        tcv_rows.original_rental_contract_id as rental_contract_id,
        tcv_rows.purchase_contract_id,
        min(tcv_rows.reporting_date) as reporting_date,
        sum(tcv_rows.tcv_usd) as tcv_usd,
        sum(tcv_rows.tcv_discount_usd) as tcv_discount_usd
    from tcv_rows
    group by all
),

tcv_pivot as (

    select
        tcv_rows.contract_id,
        sum(case when tcv_rows.reporting_type = 'rental' then tcv_rows.tcv_usd else 0 end) as tcv_usd_rental,
        sum(case when tcv_rows.reporting_type = 'purchase' then tcv_rows.tcv_usd else 0 end) as tcv_usd_purchase,
        sum(case when tcv_rows.reporting_type = 'service' then tcv_rows.tcv_usd else 0 end) as tcv_usd_service,
        sum(case when tcv_rows.reporting_type = 'warranty' then tcv_rows.tcv_usd else 0 end) as tcv_usd_warranty,
        sum(case when tcv_rows.reporting_type = 'end_of_contract_purchase' then tcv_rows.tcv_usd else 0 end) as tcv_usd_end_of_contract_purchase,
        sum(case when tcv_rows.reporting_type = 'early_rental_end' then tcv_rows.tcv_usd else 0 end) as tcv_usd_early_rental_end,
        sum(case when tcv_rows.reporting_type = 'credit_note' then tcv_rows.tcv_usd else 0 end) as tcv_usd_credit_note,
        sum(case when tcv_rows.reporting_type = 'cancellation' then tcv_rows.tcv_usd else 0 end) as tcv_usd_cancellation,
        sum(case when tcv_rows.reporting_type = 'assembled_delivery' then tcv_rows.tcv_usd else 0 end) as tcv_usd_assembled_delivery,
        sum(case when tcv_rows.reporting_type = 'packaging' then tcv_rows.tcv_usd else 0 end) as tcv_usd_packaging
    from tcv_rows
    group by tcv_rows.contract_id

),

cogs as (

    select
        cogs.contract_id,
        cogs.cogs_contract_type as contract_item_type,
        original_rental_contract_ids.original_rental_contract_id as rental_contract_id,
        cogs.purchase_contract_id,
        -sum(cogs.procurement_amount_usd) as cogs_usd_procurement_amount,
        -sum(cogs.expected_residual_value_usd) as cogs_usd_expected_residual_value,
        -sum(cogs.npv_residual_value_usd) as cogs_usd_npv_residual_value,
        -sum(cogs.end_of_contract_purchase_cost_usd) as cogs_usd_end_of_contract_purchase_cost,
        -sum(cogs.avg_other_cost_usd) as cogs_usd_avg_other_cost,
        -sum(cogs.clearance_cost_usd) as cogs_usd_clearance_cost,
        -sum(cogs.financing_cost_usd) as cogs_usd_financing_cost,
        -sum(cogs.service_cost_usd) as cogs_usd_service_cost,
        -sum(cogs.warranty_cost_usd) as cogs_usd_warranty_cost,
        -sum(cogs.laptop_config_cost_usd) as cogs_usd_laptop_config_cost,
        -sum(cogs.other_cost_usd) as cogs_usd_other,
        -sum(cogs.custom_sourcing_cost_usd) as cogs_usd_custom_sourcing,
        -sum(cogs.express_shipping_cost_usd) as cogs_usd_express_shipping,
        -sum(cogs.custom_shipping_cost_usd) as cogs_usd_custom_shipping,
        -sum(cogs.redistribution_fee_cost_usd) as cogs_usd_redistribution_fee,
        -sum(cogs.repair_cost_usd) as cogs_usd_repair,
        -sum(cogs.replacement_cost_usd) as cogs_usd_replacement
    from {{ ref('int_deel_it_equipment_cogs') }} as cogs
        left join original_rental_contract_ids
            on cogs.rental_contract_id = original_rental_contract_ids.id
    group by
        cogs.contract_id,
        cogs.cogs_contract_type,
        original_rental_contract_ids.original_rental_contract_id,
        cogs.purchase_contract_id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['tcv.reporting_date', 'tcv.contract_id','tcv.rental_contract_id','tcv.purchase_contract_id']) }}
            as unique_key,
        tcv.reporting_date,
        tcv.contract_item_type,
        tcv.contract_id,
        tcv.rental_contract_id,
        tcv.purchase_contract_id,
        tcv_pivot.tcv_usd_rental,
        tcv_pivot.tcv_usd_purchase,
        tcv_pivot.tcv_usd_service,
        tcv_pivot.tcv_usd_warranty,
        tcv_pivot.tcv_usd_end_of_contract_purchase,
        tcv_pivot.tcv_usd_early_rental_end,
        tcv_pivot.tcv_usd_credit_note,
        tcv_pivot.tcv_usd_cancellation,
        tcv_pivot.tcv_usd_assembled_delivery,
        tcv_pivot.tcv_usd_packaging,
        tcv.tcv_discount_usd,
        tcv.tcv_usd,
        cogs.cogs_usd_procurement_amount,
        cogs.cogs_usd_expected_residual_value,
        cogs.cogs_usd_npv_residual_value,
        cogs.cogs_usd_end_of_contract_purchase_cost,
        cogs.cogs_usd_avg_other_cost,
        cogs.cogs_usd_clearance_cost,
        cogs.cogs_usd_financing_cost,
        cogs.cogs_usd_service_cost,
        cogs.cogs_usd_warranty_cost,
        cogs.cogs_usd_laptop_config_cost,
        cogs.cogs_usd_other,
        cogs.cogs_usd_custom_sourcing,
        cogs.cogs_usd_express_shipping,
        cogs.cogs_usd_custom_shipping,
        cogs.cogs_usd_redistribution_fee,
        cogs.cogs_usd_repair,
        cogs.cogs_usd_replacement
    from tcv
        left join tcv_pivot
            on tcv.contract_id = tcv_pivot.contract_id
        left join cogs
            on
                tcv.contract_id = cogs.contract_id
                and (
                    (
                        tcv.rental_contract_id = cogs.rental_contract_id
                    )
                    or
                    (
                        tcv.purchase_contract_id = cogs.purchase_contract_id
                    )
                )

)

select * from final
