-- int_csm_segment

{{ config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily'],
) }}

{% set business_units = ["contractor", "deel_it", "hris"] %}

with accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts') }}
),

accounts_enriched as (
    select
        account_id,
        case when segment_enriched = 'no_segment_attributed' or segment_enriched is null then 'SMB' else segment_enriched end as segment_enriched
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
        {% for bu in business_units %}
            sum(
                case
                    when
                        lower(rev_stream.business_unit) = '{{ bu }}'
                        and date_trunc('month', base.revenue_date) = date_trunc('month', dateadd(month, -1, current_date()))
                        then base.arr_in_usd
                    else 0
                end
            ) as {{ bu }}_arr_saas {% if not loop.last %} , {% endif %}
        {% endfor %}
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
        round(bu_rev.hris_arr_saas, 2) as total_hris_arr_saas,
        total_arr_saas - total_hris_arr_saas as total_arr_saas_without_hris,
        round(bu_rev.deel_it_arr_saas, 2) as total_deel_it_arr_saas,
        round(bu_rev.contractor_arr_saas, 2) as total_contractor_saas_arr,
        round(orm.saas_arr_in_usd, 2) - coalesce(round(bu_rev.deel_it_arr_saas, 2), 0) as total_saas_arr_without_deel_it
    from organization_revenues_monthly_previous as orm
        left join business_unit_revenue as bu_rev
            on orm.organization_id = bu_rev.organization_id
),

csm_journey_gainsight as (
    select
        organization_id,
        key_client_tier_exception_dropdown
    from {{ ref('stg_gainsight_deel__company') }}
),

deel_engage as (
    select
        date_trunc('month', revenues.revenue_date) as revenue_month,
        revenues.organization_id,
        round(coalesce(sum((revenues.arr_in_usd)), 0), 2) as total_deel_engage_arr
    from {{ ref('fact_revenues_base') }} as revenues
    where
        date_trunc('month', revenues.revenue_date) = date_trunc('month', current_date) - interval '1 Month'
        and revenues.new_revenue_stream = 'Deel Engage'
    group by 1, 2
),

csm_segment_base as (
    select
        -- Ids
        a.account_id,
        a.organization_id,
        -- String
        ae.segment_enriched,
        csm_journey_gainsight.key_client_tier_exception_dropdown,
        a.expected_csm_client_segment,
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
        deel_engage.total_deel_engage_arr,
        -- Boolean
        case
            when arr_saas.total_arr_saas_without_hris = arr_saas.total_contractor_saas_arr and arr_saas.total_arr_saas_without_hris != 0 then true
        end as is_org_ic_only,
        case when arr_saas.total_arr_saas_without_hris = arr_saas.total_deel_it_arr_saas and arr_saas.total_arr_saas_without_hris != 0 then true end
            as is_org_it_only,
        case when ac.count_eor_contracts_active = 1 and ac.count_total_contracts_active = ac.count_eor_contracts_active then true end
            as is_one_eor_only,
        case when ac.count_eor_contracts_active > 1 and ac.count_total_contracts_active = ac.count_eor_contracts_active then true end
            as is_multiple_eor,
        case
            when deel_engage.total_deel_engage_arr = arr_saas.total_arr_saas_without_hris and arr_saas.total_arr_saas_without_hris != 0 then true
        end as is_deel_engage_only
    from accounts as a
        left join accounts_enriched as ae
            on a.account_id = ae.account_id
        left join active_contracts as ac
            on a.organization_id = ac.organization_id
        left join arr_saas
            on a.organization_id = arr_saas.organization_id
        left join csm_journey_gainsight
            on a.organization_id = csm_journey_gainsight.organization_id
        left join deel_engage
            on a.organization_id = deel_engage.organization_id
),

csm_segment_calculation as (
    select
        csb.*,
        case
            -- 1 single EOR and EOR-only always Pooled Scale ---
            when csb.is_one_eor_only then 'Pooled Scale'
            -- More than 1 EOR and EOR-only always L3 ---
            when csb.is_multiple_eor and csb.total_saas_arr_without_deel_it between 0 and 35000 then 'L3'
            -- ARR ≥ $159K → L1 ---
            when csb.total_saas_arr_without_deel_it >= 159000
                then 'L1'
            -- USP/PEO/GP always → L2 ---
            when (
                csb.total_saas_arr_without_deel_it between 0 and 159000
                and (csb.count_peo_contracts_active > 0 or csb.count_gp_contracts_active > 0 or csb.count_usp_contracts_active > 0)
            )
            or csb.total_saas_arr_without_deel_it between 35000 and 159000
                then 'L2'
            -- ENT & ARR < $35K → L3 ---
            when csb.segment_enriched = 'ENT' and csb.total_saas_arr_without_deel_it between 0 and 35000
                then 'L3'
            -- IC-Only ---
            when csb.is_org_ic_only = true
                then
                    case
                        when csb.total_saas_arr_without_deel_it between 20000 and 34999 then 'L3'
                        when csb.total_saas_arr_without_deel_it between 0 and 20000 and csb.segment_enriched in ('SMB', 'MM') then 'Pooled Scale'
                    end
            -- Has deel Engage --
            when
                csb.is_deel_engage_only
                and csb.total_saas_arr_without_deel_it < 20000
                and csb.segment_enriched in ('SMB', 'MM')
                then 'Pooled Scale'
            -- EOR / SHIELD (Low ARR) ---
            when
                csb.total_saas_arr_without_deel_it between 0 and 7500
                and (csb.count_eor_contracts_active > 0 or csb.count_shielded_contracts_active > 0)
                and csb.segment_enriched in ('SMB', 'MM')
                then 'Pooled Scale'
            -- Deel IT Only ---
            when
                csb.is_org_it_only = true
                and csb.total_deel_it_arr_saas between 0 and 159000
                and csb.segment_enriched in ('SMB', 'MM') then 'Pooled Scale'
            -- Generic Catch-Alls ---
            when csb.total_saas_arr_without_deel_it between 7500 and 34999 then 'L3'
            when
                csb.total_saas_arr_without_deel_it between 0 and 7500
                and csb.segment_enriched in ('SMB', 'MM') then 'Pooled Scale'
        end as initial_csm_segment
    from csm_segment_base as csb
),

final as (
    select
        csc.*,
        -- CSM segment will be overriden by value in key_client_tier_exception_dropdown if any.
        case
            when csc.key_client_tier_exception_dropdown = 'Place in Scale - Pooled' then 'Pooled Scale'
            when csc.key_client_tier_exception_dropdown = 'Place in Tier 1' then 'L1'
            when csc.key_client_tier_exception_dropdown = 'Place in Tier 2' then 'L2'
            when csc.key_client_tier_exception_dropdown = 'Place in Tier 3' then 'L3'
            else csc.initial_csm_segment
        end as csm_segment_bumped_up,
        -- adding the segment enriched to the name csm segment
        case
            when csc.segment_enriched is null
                then
                    csm_segment_bumped_up
            else csc.segment_enriched || ' ' || csm_segment_bumped_up
        end as csm_segment_size,
        -- In case the segment is scale pooled, it will always be SMB
        case
            when csm_segment_size like '%Pooled Scale%' then 'SMB - Pooled Scale'
            else csm_segment_size
        end as csm_segment
    from csm_segment_calculation as csc
)

select
    -- Ids
    account_id,
    organization_id,
    -- Strings
    csm_segment,
    segment_enriched,
    key_client_tier_exception_dropdown,
    expected_csm_client_segment,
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
    total_deel_engage_arr,
    -- Boolean
    is_org_ic_only,
    is_org_it_only,
    is_one_eor_only,
    is_deel_engage_only
from final
