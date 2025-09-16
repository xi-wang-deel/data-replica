-- rpt_cs_ic_risk_smb_pooled

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
) }}

with contract_counts_ty as (
    -- daily count of active contracts per org since 2025
    select
        organization_id,
        date,
        contract_type_main as contract_type,
        count(contract_id) as active_contracts
    from {{ ref('fact_contracts_activity') }}
    where
        contract_type_main in ('ic', 'cor')
        and date > '2025-01-01'
        and contract_status not in ('user_cancelled', 'waiting_for_contractor_sign', 'cancelled')
    group by 1, 2, 3
),

latest_date as (
    select max(date) as max_date
    from contract_counts_ty
),

max_contracts_per_org_ty as (
    -- date of max contracts active and nb of max contracts
    select
        organization_id,
        contract_type,
        max(active_contracts) as max_active_contracts_ty,
        max_by(date, active_contracts) as date_max_active_contracts_ty
    from contract_counts_ty
    group by 1, 2
),

latest_contracts as (
    -- number of active contracts for latest available date
    select
        c.organization_id,
        c.contract_type,
        c.active_contracts as current_active_contracts,
    from contract_counts_ty as c
        cross join latest_date as l
    where c.date = l.max_date
),

deactivated_contracts as (
    select distinct
        f.organization_id,
        f.contract_type_main,
        f.contract_id,
        f.contract_oid,
        dc.termination_id,
        dc.termination_created_at::date as termination_created_at_date,
        dc.expected_end_date::date as expected_end_date
    from {{ ref('fact_contracts_activity') }} f
    cross join latest_date l
    left join {{ ref('dim_contracts') }} dc
        on f.contract_id = dc.contract_id
    where f.contract_type_main in ('ic', 'cor')
      and f.deactivated_at::date between l.max_date - 7 and l.max_date
      and f.contract_status != 'waiting_for_contractor_sign'
),

week_deactivations as (
    select
        organization_id,
        contract_type_main as contract_type,
        count(distinct contract_id) as deactivated_contracts_this_week,
        listagg(contract_oid, ' | ') within group (order by contract_id) as deactivated_contract_oids,
        listagg(contract_id, ' | ') within group (order by contract_id) as deactivated_contract_ids,
        listagg(termination_id, ' | ') within group (order by contract_id) as termination_ids,
        listagg(termination_created_at_date, ' | ') within group (order by contract_id) as termination_created_at_dates,
        listagg(expected_end_date, ' | ') within group (order by contract_id) as expected_end_dates
    from deactivated_contracts
    group by 1, 2
),

final as (
    select
        -- pk
        mxc.organization_id,
        -- string
        mxc.contract_type,
        do.name as organization_name,
        do.account_csm_segment,
        do.account_owner,
        do.account_owner_region,
        do.csm,
        do.poc_full_names_list,
        do.poc_email,
        do.sdr_owner,
        -- numeric
        do.total_arr_saas,
        do.count_total_contracts_active,
        mxc.max_active_contracts_ty,
        wd.deactivated_contract_oids,
        wd.deactivated_contract_ids,
        wd.termination_ids,
        wd.termination_created_at_dates,
        wd.expected_end_dates,
        coalesce(wd.deactivated_contracts_this_week, 0) as deactivated_contracts_this_week,
        tc.current_active_contracts,
        -- date
        mxc.date_max_active_contracts_ty,
        l.max_date as reporting_date,  -- current reference date
        l.max_date - 7 as deactivation_window_start,  -- start of 7-day window
        l.max_date as deactivation_window_end        -- end of 7-day window
    from max_contracts_per_org_ty as mxc
        left join latest_contracts as tc
            on mxc.organization_id = tc.organization_id
        left join week_deactivations as wd
            on mxc.organization_id = wd.organization_id
        left join {{ ref('dim_organization') }} as do
            on mxc.organization_id = do.organization_id
        cross join latest_date as l
    where
        tc.current_active_contracts <= mxc.max_active_contracts_ty / 2
        and coalesce(deactivated_contracts_this_week, 0) > 1
        and do.is_churn = false
        and do.total_arr_saas > 0
        and do.account_csm_segment = 'SMB - Pooled Scale'
)

select *
from final