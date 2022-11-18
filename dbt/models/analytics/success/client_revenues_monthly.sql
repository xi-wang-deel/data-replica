{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    unique_key = 'client_revenue_monthly_id',
    tags = ['hourly', 'success']
) }}

with monthly_client_base as ( -- aggregate contract table for main data points
    select
        month_date,
        profile_id,
        organization_id,
        sum(arr_in_usd) as arr_in_usd,
        sum(saas_arr_in_usd) as saas_arr_in_usd,
        sum(non_saas_arr_in_usd) as non_saas_arr_in_usd,

        sum(mrr_in_usd) as mrr_in_usd,
        sum(saas_mrr_in_usd) as saas_mrr_in_usd,
        sum(non_saas_mrr_in_usd) as non_saas_mrr_in_usd,
        sum(eor_mrr_in_usd) as eor_mrr_in_usd,
        sum(milestone_mrr_in_usd) as milestone_mrr_in_usd,
        sum(fixed_mrr_in_usd) as fixed_mrr_in_usd,
        sum(payg_mrr_in_usd) as payg_mrr_in_usd,
        sum(shield_mrr_in_usd) as shield_mrr_in_usd,
        sum(other_mrr_in_usd) as other_mrr_in_usd,
--         sum(gp_mrr_in_usd) as gp_mrr_in_usd,

        sum(revenue_in_usd) as revenue_in_usd,
        sum(saas_revenue_in_usd) as saas_revenue_in_usd,
        sum(non_saas_revenue_in_usd) as non_saas_revenue_in_usd,
        sum(eor_revenue_in_usd) as eor_revenue_in_usd,
        sum(contractor_revenue_in_usd) as contractor_revenue_in_usd,
        sum(shield_revenue_in_usd) as shield_revenue_in_usd,
        sum(other_revenue_in_usd) as other_revenue_in_usd,
        sum(previous_revenue_in_usd) as previous_revenue_in_usd,
        sum(previous_saas_revenue_in_usd) as previous_saas_revenue_in_usd

    from {{ ref('contract_revenues_monthly') }}
    group by 1, 2, 3
),

max_month_per_client as ( -- grab first record per client
    select
        profile_id,
        organization_id,
        max(month_date) as max_month_date
    from monthly_client_base
    group by 1, 2
),

final as (
    select
        {{ dbt_utils.surrogate_key(['mcb.month_date', 'mcb.profile_id', 'mcb.organization_id']) }} as client_revenue_monthly_id,
        mcb.month_date,
        mcb.profile_id,
        mcb.organization_id,
        mcb.month_date = mmpc.max_month_date as is_latest_month,
        mcb.arr_in_usd,
        mcb.saas_arr_in_usd,
        mcb.non_saas_arr_in_usd,
        mcb.mrr_in_usd,
        mcb.saas_mrr_in_usd,
        mcb.non_saas_mrr_in_usd,
        mcb.eor_mrr_in_usd,
        mcb.milestone_mrr_in_usd,
        mcb.fixed_mrr_in_usd,
        mcb.payg_mrr_in_usd,
        mcb.shield_mrr_in_usd,
        mcb.other_mrr_in_usd,
--         mcb.gp_mrr_in_usd,
        mcb.revenue_in_usd,
        mcb.saas_revenue_in_usd,
        mcb.non_saas_revenue_in_usd,
        mcb.eor_revenue_in_usd,
        mcb.contractor_revenue_in_usd,
        mcb.shield_revenue_in_usd,
        mcb.other_revenue_in_usd,

        -- comparisons for monthly pct change - utilize rounded values to 2 decimals
        mcb.previous_revenue_in_usd,
        mcb.previous_saas_revenue_in_usd,
        round(coalesce(coalesce(round(mcb.saas_revenue_in_usd, 2), 0) - round(mcb.previous_saas_revenue_in_usd, 2), 0) / nullif(round(mcb.previous_saas_revenue_in_usd, 2), 0), 2) as latest_saas_revenue_change,
        round(coalesce(coalesce(round(mcb.revenue_in_usd, 2), 0) - round(mcb.previous_revenue_in_usd, 2), 0) / nullif(round(mcb.previous_revenue_in_usd, 2), 0), 2) as latest_revenue_change,

        -- running sum revenues
        sum(coalesce(mcb.revenue_in_usd,0)) over (partition by mcb.profile_id, mcb.organization_id order by mcb.month_date) as total_revenue_in_usd,
        sum(coalesce(mcb.saas_revenue_in_usd,0)) over (partition by mcb.profile_id, mcb.organization_id order by mcb.month_date) as total_saas_revenue_in_usd,
        sum(coalesce(mcb.eor_revenue_in_usd,0)) over (partition by mcb.profile_id, mcb.organization_id order by mcb.month_date) as total_eor_revenue_in_usd,
        sum(coalesce(mcb.contractor_revenue_in_usd,0)) over (partition by mcb.profile_id, mcb.organization_id order by mcb.month_date) as total_contractor_revenue_in_usd,
        sum(coalesce(mcb.shield_revenue_in_usd,0)) over (partition by mcb.profile_id, mcb.organization_id order by mcb.month_date) as total_shield_revenue_in_usd,
        sum(coalesce(mcb.other_revenue_in_usd,0)) over (partition by mcb.profile_id, mcb.organization_id order by mcb.month_date) as total_other_revenue_in_usd

    from monthly_client_base mcb
        left join max_month_per_client mmpc
            on mmpc.organization_id = mcb.organization_id
            and mmpc.profile_id = mcb.profile_id
)

select *
from final
