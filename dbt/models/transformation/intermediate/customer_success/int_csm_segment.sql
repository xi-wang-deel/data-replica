-- int_csm_segment

{{ config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily'],
) }}

with accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts') }}
),

accounts_enriched as (
    select
        account_id,
        case when segment_enriched = 'no_segment_attributed' then 'SMB' else segment_enriched end as segment_enriched
    from {{ ref('int_account_enriched') }}
),

active_contracts as (
    select
        organization_id,
        count(distinct contract_id) as count_total_contracts_active,
        count(distinct iff(contract_type_group = 'peo', contract_oid, null)) as count_peo_contracts_active,
        count(distinct iff(contract_type_group = 'gp', contract_oid, null)) as count_gp_contracts_active,
        count(distinct iff(contract_type_main = 'eor', contract_oid, null)) as count_eor_contracts_active,
        count(distinct iff(is_usp_embedded_contract = true, contract_oid, null)) as count_usp_contracts_active,
        count(
            distinct iff(contract_type_main = 'ic' and is_shielded = true, contract_oid, null)
        ) as count_shielded_contracts_active
    from {{ ref('int_contract_activity_daily') }}
    where
        to_char(date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and is_month_last_day_or_now = 1
        and is_active_on_date = true
    group by 1
),

business_unit_revenue as (
    -- To calculate the csm segment we need to retrieve the contractor arr saas and deel it arr saas
    select
        base.organization_id,
        -- Total ARR for the business unit, using revenue from the prior reporting month.
        sum(
            case
                when
                    lower(rev_stream.business_unit) = 'contractor'
                    and date_trunc('month', base.revenue_date) = date_trunc('month', dateadd(month, -1, current_date()))
                    then base.arr_in_usd
                else 0
            end
        ) as contractor_arr_saas,
        sum(
            case
                when
                    lower(rev_stream.business_unit) = 'deel_it'
                    and date_trunc('month', base.revenue_date) = date_trunc('month', dateadd(month, -1, current_date()))
                    then base.arr_in_usd
                else 0
            end
        ) as deel_it_arr_saas
    from {{ ref('fact_revenues_base') }} as base
        inner join {{ ref('stg_deel_revenue__revenue_streams') }} as rev_stream
            on base.revenue_stream_id = rev_stream.revenue_stream_id
    where rev_stream.is_saas = true
    group by 1
),

organization_revenues_monthly_previous as ( -- pull in previous month revenue values
    select *
    from {{ ref('int_organization_revenues_monthly') }}
    where month_date = date_trunc(month, current_date) - interval '1 Month'
),

arr_saas as (
    select
        orm.organization_id,
        round(orm.arr_in_usd) as total_arr,
        round(orm.non_saas_arr_in_usd) as total_arr_non_saas,
        round(orm.saas_arr_in_usd, 2) as total_arr_saas,
        round(bu_rev.deel_it_arr_saas, 2) as total_deel_it_arr_saas,
        round(bu_rev.contractor_arr_saas, 2) as total_contractor_saas_arr,
        total_arr_saas - coalesce(deel_it_arr_saas, 0) as total_saas_arr_without_deel_it,
    from organization_revenues_monthly_previous as orm
    left join business_unit_revenue as bu_rev
        on orm.organization_id = bu_rev.organization_id
),

csm_journey_gainsight as (
    select
        organization_id,
        key_client_tier_exception
    from {{ ref('stg_gainsight_deel__company') }}
),

csm_segment_base as (
    select
        -- Ids
        a.account_id,
        a.organization_id,
        -- String
        ae.segment_enriched,
        -- Contracts
        ac.count_total_contracts_active,
        ac.count_peo_contracts_active,
        ac.count_gp_contracts_active,
        ac.count_eor_contracts_active,
        ac.count_usp_contracts_active,
        ac.count_shielded_contracts_active,
        -- ARR SaaS
        arr_saas.total_arr,
        arr_saas.total_arr_non_saas,
        arr_saas.total_arr_saas,
        arr_saas.total_deel_it_arr_saas,
        arr_saas.total_saas_arr_without_deel_it,
        arr_saas.total_contractor_saas_arr,
        -- Boolean
        csm_journey_gainsight.key_client_tier_exception,
        case when arr_saas.total_arr_saas = arr_saas.total_contractor_saas_arr and arr_saas.total_arr_saas != 0 then true end as is_org_ic_only,
        case when arr_saas.total_arr_saas = arr_saas.total_deel_it_arr_saas and arr_saas.total_arr_saas != 0 then true end as is_org_it_only,
        case when ac.count_eor_contracts_active = 1 and ac.count_total_contracts_active = ac.count_eor_contracts_active then true end as is_one_eor_only
    from accounts a
    left join accounts_enriched as ae
        on a.account_id = ae.account_id
    left join active_contracts as ac
        on a.organization_id = ac.organization_id
    left join arr_saas
        on a.organization_id = arr_saas.organization_id
    left join csm_journey_gainsight
        on a.organization_id = csm_journey_gainsight.organization_id
),

csm_segment_calculation as (
    select
        csm_segment_base.*,
        case
            -- EOR-only special case for SMB and MM ---
            when is_one_eor_only and segment_enriched in ('SMB', 'MM') then 'Scale Pooled'
            -- ARR ≥ $159K → L1 ---
            when total_saas_arr_without_deel_it >= 159000
                then 'L1'
            -- USP/PEO/GP always → L2 ---
            when (total_saas_arr_without_deel_it between 0 and 159000 and
                (count_peo_contracts_active > 0 or count_gp_contracts_active > 0 or count_usp_contracts_active > 0))
                or total_saas_arr_without_deel_it between 35000 and 159000
                then 'L2'
            -- ENT & ARR < $35K → L3 ---
            when segment_enriched = 'ENT' and total_saas_arr_without_deel_it between 0 and 35000
                then 'L3'
            -- IC-Only ---
            when is_org_ic_only = true then
                case
                    when total_saas_arr_without_deel_it between 20000 and 34999 then 'L3'
                    when total_saas_arr_without_deel_it between 0 and 20000 and segment_enriched in ('SMB', 'MM') then 'Scale Pooled'
                end
            -- EOR / SHIELD (Low ARR) ---
            when total_saas_arr_without_deel_it between 0 and 7500 
                and (count_eor_contracts_active > 0 or count_shielded_contracts_active > 0)
                and segment_enriched in ('SMB', 'MM') 
            then 'Scale Pooled'    
            -- Deel IT Only ---
            when is_org_it_only = true
                and total_deel_it_arr_saas between 0 and 159000 
                and segment_enriched in ('SMB', 'MM') then 'Scale Pooled'
            -- Generic Catch-Alls ---
            when total_saas_arr_without_deel_it between 7500 and 34999 then 'L3'
            when total_saas_arr_without_deel_it between 0 and 7500 
                and segment_enriched in ('SMB', 'MM') then 'Scale Pooled'
        end as initial_csm_segment
    from csm_segment_base
),

final as (
    select
        csm_segment_calculation.*,
        -- adding a level bump in case it has been flagged as high potential
        case
            when key_client_tier_exception = true then
                case
                    when initial_csm_segment = 'Scale Pooled' then 'L3'
                    when initial_csm_segment = 'L3' then 'L2'
                    when initial_csm_segment = 'L2' then 'L1'
                    else initial_csm_segment
                end
            else initial_csm_segment
        end as csm_segment_bumped_up,
        -- adding the segment enriched to the name csm segment
        case
            when segment_enriched is null then
                csm_segment_bumped_up
            else segment_enriched || ' ' || csm_segment_bumped_up end as csm_segment_size,
        -- In case the segment is scale pooled, it will always be SMB
        case
            when csm_segment_size like '%Scale Pooled%' then 'SMB Scale Pooled'
        else csm_segment_size end as csm_segment,
    from csm_segment_calculation
)

select
    -- Ids
    account_id,
    organization_id,
    -- Strings
    csm_segment,
    segment_enriched,
    -- Contracts
    count_total_contracts_active,
    count_peo_contracts_active,
    count_gp_contracts_active,
    count_eor_contracts_active,
    count_usp_contracts_active,
    count_shielded_contracts_active,
    -- ARR SaaS
    total_arr,
    total_arr_non_saas,
    total_arr_saas,
    total_deel_it_arr_saas,
    total_saas_arr_without_deel_it,
    total_contractor_saas_arr,
    -- Boolean
    key_client_tier_exception,
    is_org_ic_only,
    is_org_it_only,
    is_one_eor_only
from final
