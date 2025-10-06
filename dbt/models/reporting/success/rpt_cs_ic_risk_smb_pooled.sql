-- rpt_cs_ic_risk_smb_pooled

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['weekly'],
) }}

with weekly_active_contracts as (
    select
        organization_id,
        date_trunc('week', date) as date_week,
        case when is_shielded then 'cor' else 'ic' end as contract_type,
        count(distinct contract_id) as active_contracts
    from {{ ref('fact_contracts_activity') }}
    where
        is_active_on_date
        and date >= date_trunc('year', current_date)
        and not is_likely_fake_contract or is_likely_fake_contract is null
        and contract_type_main = 'ic'
    group by 1, 2, 3
),

max_active_contracts as (
    select
        organization_id,
        contract_type,
        max(active_contracts) as max_active_contracts_ty
    from weekly_active_contracts
    group by 1, 2
),

weekly_deactivations as (
    select
        t.organization_id,
        case when t.is_shielded then 'cor' else 'ic' end as contract_type,
        date_trunc('week', t.created_at::date) as termination_created_week,
        count(distinct t.contract_id) as deactivated_contracts,
        listagg(c.contract_oid, ' | ') within group (order by t.contract_id) as deactivated_contract_oids,
        listagg(t.contract_id, ' | ') within group (order by t.contract_id) as deactivated_contract_ids,
        listagg(c.termination_id, ' | ') within group (order by t.contract_id) as termination_ids,
        listagg(c.expected_end_date::date, ' | ') within group (order by t.contract_id) as expected_end_dates
    from {{ ref('int_ic_contract_terminations') }} as t
        left join {{ ref('dim_contracts') }} as c
            on t.contract_id = c.contract_id
    group by 1, 2, 3
)

select
    -- pd
    {{ dbt_utils.generate_surrogate_key(['c.organization_id', 'c.date_week', 'c.contract_type']) }} as unique_key,
    -- id
    c.organization_id,
    -- string
    c.contract_type,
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
    c.active_contracts,
    -- date
    w.termination_created_week,
    m.max_active_contracts_ty,
    -- arrays
    w.deactivated_contracts,
    w.deactivated_contract_oids,
    w.deactivated_contract_ids,
    w.termination_ids,
    w.expected_end_dates,
    -- boolean
    case when c.active_contracts <= m.max_active_contracts_ty / 2 then true end as is_high_risk
from weekly_active_contracts as c
    left join weekly_deactivations as w
        on
            c.organization_id = w.organization_id
            and c.date_week = w.termination_created_week
            and c.contract_type = w.contract_type
    left join max_active_contracts as m
        on
            w.organization_id = m.organization_id
            and w.contract_type = m.contract_type
    left join {{ ref('dim_organization') }} as do
        on w.organization_id = do.organization_id
where
    do.account_csm_segment = 'SMB - Pooled Scale'
    and do.is_churn = false
    and do.total_arr_saas > 0
    and w.deactivated_contracts > 0
