-- fact_deel_it_contributions_from_services.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with tcv as (

    -- Service TCV data with type-specific breakdowns

    select
        invoice_entry_id,
        invoice_entry_type,
        invoice_time,
        organization_id,
        organization_name,
        quantity,
        price_amount,
        price_currency,
        case when invoice_entry_type = 'mdm' then tcv_usd end as tcv_usd_mdm,
        case when invoice_entry_type = 'saas' then tcv_usd end as tcv_usd_saas,
        case when invoice_entry_type = 'non_hofy_device_charge' then tcv_usd end as tcv_usd_non_hofy_device_charge,
        tcv_usd
    from {{ ref('int_deel_it_services_tcv') }}

),

-- MDM cost data
mdm_cogs as (

    select
        invoice_entry_id,
        mdm_cost_usd
    from {{ ref('int_deel_it_mdm_costs') }}

),

-- SaaS cost data
saas_cogs as (

    select
        invoice_entry_id,
        saas_cost_usd
    from {{ ref('int_deel_it_saas_costs') }}

),

-- Miscellaneous service cost data
misc_cogs as (

    select
        invoice_entry_id,
        non_hofy_device_charge_cost_usd
    from {{ ref('int_deel_it_misc_service_costs') }}

),

-- Combine TCV and COGS data with margin calculations
contributions as (

    select
        tcv.invoice_entry_id,
        tcv.invoice_entry_type,
        tcv.invoice_time,
        tcv.invoice_time as reporting_date,
        tcv.organization_id,
        tcv.organization_name,
        tcv.tcv_usd_mdm,
        tcv.tcv_usd_saas,
        tcv.tcv_usd_non_hofy_device_charge,
        tcv.tcv_usd,
        -coalesce(mdm_cogs.mdm_cost_usd, 0) as cogs_usd_mdm,
        -coalesce(saas_cogs.saas_cost_usd, 0) as cogs_usd_saas,
        -coalesce(misc_cogs.non_hofy_device_charge_cost_usd, 0) as cogs_usd_non_hofy_device_charge,
        -1 * (
            coalesce(mdm_cogs.mdm_cost_usd, 0)
            + coalesce(saas_cogs.saas_cost_usd, 0)
            + coalesce(misc_cogs.non_hofy_device_charge_cost_usd, 0)
        ) as cogs_cm1_usd
    from tcv
        left join mdm_cogs
            on tcv.invoice_entry_id = mdm_cogs.invoice_entry_id
        left join saas_cogs
            on tcv.invoice_entry_id = saas_cogs.invoice_entry_id
        left join misc_cogs
            on tcv.invoice_entry_id = misc_cogs.invoice_entry_id
    where tcv.invoice_time < (
        select lv.last_valid_date
        from {{ ref('int_deel_it_last_valid_margin_date') }} as lv
    )

),

final as (

    select
        -- ids
        invoice_entry_id,
        organization_id,

        -- strings
        invoice_entry_type,
        organization_name,

        -- numerics
        cogs_cm1_usd,
        cogs_usd_mdm,
        cogs_usd_non_hofy_device_charge,
        cogs_usd_saas,
        tcv_usd,
        tcv_usd_mdm,
        tcv_usd_non_hofy_device_charge,
        tcv_usd_saas,

        -- booleans

        -- dates
        invoice_time,
        reporting_date
    from contributions

)

select * from final
