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
        count(contract_id) as contract_count
    from {{ ref('fact_contracts_activity') }}
    where
        contract_type_main = 'ic'
        and date > '2025-01-01'
        and contract_status not in ('user_cancelled', 'waiting_for_contractor_sign', 'cancelled')
    group by 1, 2
),

latest_date as (
    select max(date) as max_date
    from contract_counts_ty
),

max_contracts_per_org_ty as (
    -- date of max contracts active and nb of max contracts
    select
        organization_id,
        max(contract_count) as max_active_contracts_ty,
        max_by(date, contract_count) as date_max_active_contracts_ty
    from contract_counts_ty
    group by 1
),

latest_contracts as (
    -- number of active contracts for latest available date
    select
        c.organization_id,
        c.contract_count as current_active_ic_contracts
    from contract_counts_ty as c
        cross join latest_date as l
    where c.date = l.max_date
),

week_deactivations as (
    -- number of deactivated contracts in the last 7 days of available data
    select
        f.organization_id,
        count(distinct f.contract_id) as deactivated_this_week,
        array_agg(distinct f.contract_oid) as deactivated_contract_oids
    from {{ ref('fact_contracts_activity') }} as f
        cross join latest_date as l
    where
        f.contract_type_main = 'ic'
        and f.deactivated_at::date between l.max_date - 7 and l.max_date
        and f.contract_status != 'waiting_for_contractor_sign'
    group by 1
),

final as (
    select
        -- pk
        mxc.organization_id,
        -- string
        do.name as organization_name,
        do.account_csm_segment,
        do.account_owner,
        do.csm,
        do.poc_email,
        -- numeric    
        mxc.max_active_contracts_ty,
        wd.deactivated_contract_oids,
        coalesce(wd.deactivated_this_week, 0) as count_contracts_deactivated_this_week,
        tc.current_active_ic_contracts,
        -- date
        mxc.date_max_active_contracts_ty
    from max_contracts_per_org_ty as mxc
        left join latest_contracts as tc
            on mxc.organization_id = tc.organization_id
        left join week_deactivations as wd
            on mxc.organization_id = wd.organization_id
        left join {{ ref('dim_organization') }} as do
            on mxc.organization_id = do.organization_id
    where
        tc.current_active_ic_contracts <= mxc.max_active_contracts_ty / 2
        and coalesce(wd.deactivated_this_week, 0) > 1
        and do.is_churn = false
        and do.total_arr_saas > 0
        and do.account_csm_segment = 'SMB - Pooled Scale'
)

select *
from final
