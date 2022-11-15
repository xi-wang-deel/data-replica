{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    unique_key = 'contract_revenue_monthly_id',
    tags = ['hourly', 'success']
) }}

with main_base as ( -- main table storing the logic to group revenues by contract
    select
        date_trunc(month, fr.revenue_date) as month_date,
        fr.contract_id,
        fr.profile_id,
        fr.organization_id,

        sum(fr.arr_in_usd) as arr_in_usd,
        sum(iff(rs.is_saas = true, fr.arr_in_usd, 0)) as saas_arr_in_usd,
        sum(iff(rs.is_saas = false, fr.arr_in_usd, 0)) as non_saas_arr_in_usd,

        sum(fr.mrr_in_usd) as mrr_in_usd,
        sum(iff(rs.is_saas = true, fr.mrr_in_usd, 0)) as saas_mrr_in_usd,
        sum(iff(rs.is_saas = false, fr.mrr_in_usd, 0)) as non_saas_mrr_in_usd,
        sum(iff(fc.contract_type in ('eor', 'employee'), fr.mrr_in_usd, 0)) as eor_mrr_in_usd,
        sum(iff(fc.contract_type in ('payg_milestones'), fr.mrr_in_usd, 0)) as milestone_mrr_in_usd,
        sum(iff(fc.contract_type in ('ongoing_time_based'), fr.mrr_in_usd, 0)) as fixed_mrr_in_usd,
        sum(iff(fc.contract_type in ('pay_as_you_go_time_based', 'payg_tasks'), fr.mrr_in_usd, 0)) as payg_mrr_in_usd,
        sum(iff(fc.contract_type not in ('eor', 'employee', 'payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks', 'global_payroll', 'gp_client_agreement')
                and (fc.is_shielded = false or fr.revenue_stream_id = 5), fr.mrr_in_usd, 0)) as shield_mrr_in_usd,
        sum(iff(fc.contract_type not in ('eor', 'employee', 'payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks', 'global_payroll', 'gp_client_agreement')
                and fc.is_shielded = false and fr.revenue_stream_id != 5, fr.mrr_in_usd, 0)) as other_mrr_in_usd,
--         sum(iff(fc.contract_type in ('global_payroll', 'gp_client_agreement'), fr.mrr_in_usd, 0)) as gp_mrr_in_usd,

        sum(fr.revenue_in_usd) as revenue_in_usd,
        sum(iff(rs.is_saas = true, fr.revenue_in_usd, 0)) as saas_revenue_in_usd,
        sum(iff(rs.is_saas = false, fr.revenue_in_usd, 0)) as non_saas_revenue_in_usd,
        sum(iff(rs.revenue_category = 'EOR', fr.revenue_in_usd, 0)) as eor_revenue_in_usd,
        sum(iff(rs.revenue_category = 'Contractor fees', fr.revenue_in_usd, 0)) as contractor_revenue_in_usd,
        sum(iff(rs.revenue_category = 'Deel shield', fr.revenue_in_usd, 0)) as shield_revenue_in_usd,
        sum(iff(rs.revenue_category not in ('EOR', 'Contractor fees', 'Deel shield'), fr.revenue_in_usd, 0)) as other_revenue_in_usd

    from {{ ref('fact_revenues') }} fr
        join {{ ref('dim_revenue_stream') }} rs
            on rs.revenue_stream_id = fr.revenue_stream_id
        left join {{ ref('fact_contracts') }} fc
            on fc.contract_id = fr.contract_id
    group by 1, 2, 3, 4
),

base_with_future_month as ( -- join to self and create artificial future month
    select
        prev.month_date + interval '1 Month' as month_date,
        prev.organization_id,
        prev.profile_id,
        prev.contract_id,
        curr.arr_in_usd,
        curr.saas_arr_in_usd,
        curr.non_saas_arr_in_usd,
        curr.mrr_in_usd,
        curr.saas_mrr_in_usd,
        curr.non_saas_mrr_in_usd,
        curr.eor_mrr_in_usd,
        curr.milestone_mrr_in_usd,
        curr.fixed_mrr_in_usd,
        curr.payg_mrr_in_usd,
        curr.shield_mrr_in_usd,
        curr.other_mrr_in_usd,
--         curr.gp_mrr_in_usd,
        curr.revenue_in_usd,
        curr.saas_revenue_in_usd,
        curr.non_saas_revenue_in_usd,
        curr.eor_revenue_in_usd,
        curr.contractor_revenue_in_usd,
        curr.shield_revenue_in_usd,
        curr.other_revenue_in_usd,
        prev.revenue_in_usd as previous_revenue_in_usd,
        prev.saas_revenue_in_usd as previous_saas_revenue_in_usd

    from
        main_base prev
        left join main_base curr
            on curr.month_date = prev.month_date + interval '1 Month'
            and ifnull(curr.organization_id,0) = ifnull(prev.organization_id,0)
            and ifnull(curr.profile_id,0) = ifnull(prev.profile_id,0)
            and ifnull(curr.contract_id,0) = ifnull(prev.contract_id,0)
),

base_first_month as ( -- create table storing first record per contract
    select
        curr.month_date,
        curr.organization_id,
        curr.profile_id,
        curr.contract_id,
        curr.arr_in_usd,
        curr.saas_arr_in_usd,
        curr.non_saas_arr_in_usd,
        curr.mrr_in_usd,
        curr.saas_mrr_in_usd,
        curr.non_saas_mrr_in_usd,
        curr.eor_mrr_in_usd,
        curr.milestone_mrr_in_usd,
        curr.fixed_mrr_in_usd,
        curr.payg_mrr_in_usd,
        curr.shield_mrr_in_usd,
        curr.other_mrr_in_usd,
--         curr.gp_mrr_in_usd,
        curr.revenue_in_usd,
        curr.saas_revenue_in_usd,
        curr.non_saas_revenue_in_usd,
        curr.eor_revenue_in_usd,
        curr.contractor_revenue_in_usd,
        curr.shield_revenue_in_usd,
        curr.other_revenue_in_usd
    from
        main_base curr
        left join main_base prev
            on prev.month_date = curr.month_date - interval '1 month'
            and ifnull(prev.organization_id,0) = ifnull(curr.organization_id,0)
            and ifnull(prev.profile_id,0) = ifnull(curr.profile_id,0)
            and ifnull(prev.contract_id,0) = ifnull(curr.contract_id,0)
    where
        prev.contract_id is null
        and prev.organization_id is null
        and prev.profile_id is null
),

merged_base as ( -- create union for data with future month, and first month per contract
    select
        month_date,
        contract_id,
        profile_id,
        organization_id,
        arr_in_usd,
        saas_arr_in_usd,
        non_saas_arr_in_usd,
        mrr_in_usd,
        saas_mrr_in_usd,
        non_saas_mrr_in_usd,
        eor_mrr_in_usd,
        milestone_mrr_in_usd,
        fixed_mrr_in_usd,
        payg_mrr_in_usd,
        shield_mrr_in_usd,
        other_mrr_in_usd,
--         gp_mrr_in_usd,
        revenue_in_usd,
        saas_revenue_in_usd,
        non_saas_revenue_in_usd,
        eor_revenue_in_usd,
        contractor_revenue_in_usd,
        shield_revenue_in_usd,
        other_revenue_in_usd,
        previous_revenue_in_usd,
        previous_saas_revenue_in_usd
    from base_with_future_month
    where
        month_date <= date_trunc(month, current_date) -- remove future dates
        and (organization_id is not null or profile_id is not null or contract_id is not null) -- removes duplicates for revenue with all nulls


    union all

    select
        month_date,
        contract_id,
        profile_id,
        organization_id,
        arr_in_usd,
        saas_arr_in_usd,
        non_saas_arr_in_usd,
        mrr_in_usd,
        saas_mrr_in_usd,
        non_saas_mrr_in_usd,
        eor_mrr_in_usd,
        milestone_mrr_in_usd,
        fixed_mrr_in_usd,
        payg_mrr_in_usd,
        shield_mrr_in_usd,
        other_mrr_in_usd,
--         gp_mrr_in_usd,
        revenue_in_usd,
        saas_revenue_in_usd,
        non_saas_revenue_in_usd,
        eor_revenue_in_usd,
        contractor_revenue_in_usd,
        shield_revenue_in_usd,
        other_revenue_in_usd,
        null as previous_revenue_in_usd,
        null as previous_saas_revenue_in_usd
    from base_first_month
),

max_month_per_profile as ( -- grab first month per contract
    select
        contract_id,
        profile_id,
        organization_id,
        max(month_date) as max_month_date
    from merged_base
    group by 1, 2, 3
),

final as (
    select
        {{ dbt_utils.surrogate_key(['mb.contract_id', 'mb.month_date', 'mb.profile_id', 'mb.organization_id']) }} as contract_revenue_monthly_id,
        mb.month_date,
        mb.organization_id,
        mb.profile_id,
        mb.contract_id,
        mb.month_date = mmpp.max_month_date as is_latest_month,
        coalesce(mb.arr_in_usd, 0) as arr_in_usd,
        coalesce(mb.saas_arr_in_usd, 0) as saas_arr_in_usd,
        coalesce(mb.non_saas_arr_in_usd, 0) as non_saas_arr_in_usd,
        coalesce(mb.mrr_in_usd, 0) as mrr_in_usd,
        coalesce(mb.saas_mrr_in_usd, 0) as saas_mrr_in_usd,
        coalesce(mb.non_saas_mrr_in_usd, 0) as non_saas_mrr_in_usd,
        coalesce(mb.eor_mrr_in_usd, 0) as eor_mrr_in_usd,
        coalesce(mb.milestone_mrr_in_usd, 0) as milestone_mrr_in_usd,
        coalesce(mb.fixed_mrr_in_usd, 0) as fixed_mrr_in_usd,
        coalesce(mb.payg_mrr_in_usd, 0) as payg_mrr_in_usd,
        coalesce(mb.shield_mrr_in_usd, 0) as shield_mrr_in_usd,
        coalesce(mb.other_mrr_in_usd, 0) as other_mrr_in_usd,
--         coalesce(mb.gp_mrr_in_usd, 0) as gp_mrr_in_usd,
        coalesce(mb.revenue_in_usd, 0) as revenue_in_usd,
        coalesce(mb.saas_revenue_in_usd, 0) as saas_revenue_in_usd,
        coalesce(mb.non_saas_revenue_in_usd, 0) as non_saas_revenue_in_usd,
        coalesce(mb.eor_revenue_in_usd, 0) as eor_revenue_in_usd,
        coalesce(mb.contractor_revenue_in_usd, 0) as contractor_revenue_in_usd,
        coalesce(mb.shield_revenue_in_usd, 0) as shield_revenue_in_usd,
        coalesce(mb.other_revenue_in_usd, 0) as other_revenue_in_usd,

        -- comparisons for monthly pct change - utilize rounded values to 2 decimals
        mb.previous_revenue_in_usd,
        mb.previous_saas_revenue_in_usd,
        round(coalesce(coalesce(round(saas_revenue_in_usd, 2), 0) - round(mb.previous_saas_revenue_in_usd, 2), 0) / nullif(round(mb.previous_saas_revenue_in_usd, 2),0),2) as latest_saas_revenue_change,
        round(coalesce(coalesce(round(revenue_in_usd, 2), 0) - round(mb.previous_revenue_in_usd, 2), 0) / nullif(round(mb.previous_revenue_in_usd, 2),0),2) as latest_revenue_change,

        -- running sum revenues
        sum(coalesce(revenue_in_usd,0)) over (partition by mb.contract_id, mb.profile_id, mb.organization_id order by mb.month_date) as total_revenue_in_usd,
        sum(coalesce(saas_revenue_in_usd,0)) over (partition by mb.contract_id, mb.profile_id, mb.organization_id order by mb.month_date) as total_saas_revenue_in_usd,
        sum(coalesce(eor_revenue_in_usd,0)) over (partition by mb.contract_id, mb.profile_id, mb.organization_id order by mb.month_date) as total_eor_revenue_in_usd,
        sum(coalesce(contractor_revenue_in_usd,0)) over (partition by mb.contract_id, mb.profile_id, mb.organization_id order by mb.month_date) as total_contractor_revenue_in_usd,
        sum(coalesce(shield_revenue_in_usd,0)) over (partition by mb.contract_id, mb.profile_id, mb.organization_id order by mb.month_date) as total_shield_revenue_in_usd,
        sum(coalesce(other_revenue_in_usd,0)) over (partition by mb.contract_id, mb.profile_id, mb.organization_id order by mb.month_date) as total_other_revenue_in_usd

    from merged_base mb
        left join max_month_per_profile mmpp
            on mmpp.profile_id = mb.profile_id
            and mmpp.organization_id = mb.organization_id
            and mmpp.contract_id = mb.contract_id
    where mb.month_date is not null
)

select *
from final
