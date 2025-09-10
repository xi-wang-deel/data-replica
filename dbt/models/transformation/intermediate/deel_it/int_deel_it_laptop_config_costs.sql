-- int_deel_it_laptop_config_costs

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with invoice_entries as (

    select
        contract_id,
        organization_id,
        count(distinct id) as config_count -- original count rows was ok since laptop_configs do not have fanned out rows, but this is more robust
    from {{ ref('int_deel_it_invoice_entries') }}
    where
        invoice_entry_type = 'laptop_config'
        and invoice_time < current_date()
    group by
        contract_id,
        organization_id

),

-- raw data is count of _something_ per org - machines? config event count?
org_config_count as (

    select
        organization_id,
        sum(config_count) as config_count
    from invoice_entries
    group by organization_id

),

org_level_rate as (

    select
        organization_id,
        config_count,
        0.4 * config_count as implementation_hours,
        2 + 6 + (0.4 * config_count) as total_hours,
        (2 + 6 + (0.4 * config_count)) * 27.0 as total_cost,
        ((2 + 6 + (0.4 * config_count)) * 27.0) / config_count as cost_per_config
    from org_config_count

),

final as (

    select
        invoice_entries.contract_id,
        -- Generate surrogate key for testing when contract_id is null
        {{ dbt_utils.generate_surrogate_key(['invoice_entries.contract_id', 'invoice_entries.organization_id']) }} as unique_key,
        org_level_rate.config_count,
        org_level_rate.implementation_hours,
        org_level_rate.total_hours,
        org_level_rate.total_cost,
        org_level_rate.cost_per_config,
        least(54, coalesce(org_level_rate.cost_per_config, 54)) as laptop_config_cost_usd
    from invoice_entries
        left join org_level_rate
            on invoice_entries.organization_id = org_level_rate.organization_id

)

select * from final
