-- rpt_native_engine_usage.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

-- sheets with more information: https://docs.google.com/spreadsheets/d/1ybHwOoa_0VMuxKTj_s4Xqf8NexIPlRiRmG7b030-x8Y/edit?gid=0#gid=0

with fact_payroll_cycle as (
    -- getting all cycles excluding USP and PC
    select
        payroll_event_id,
        payroll_legal_entity_id,
        experience_type,
        payroll_event_type,
        cycle_start_date,
        cycle_end_date,
        vendor,
        has_rtp_enabled,
        is_cycle_active
    from {{ ref('fact_payroll_cycles') }}
    where
        has_embedded_payroll_enabled = false -- no USP
        and is_soft_gp_enabled = false -- no GP Payroll Connect
),


regular_cycle_lag_lead_cycles as (
    -- to use in the Data Updates logic
    select
        payroll_event_id,
        payroll_legal_entity_id,
        cycle_start_date,
        lead(cycle_start_date) over (partition by payroll_legal_entity_id order by cycle_start_date) as lead_regular_cycle_start_date,
        lead(payroll_event_id) over (partition by payroll_legal_entity_id order by cycle_start_date) as lead_regular_cycle_id,
        lag(payroll_event_id) over (partition by payroll_legal_entity_id order by cycle_start_date) as lag_regular_cycle_id,
        lag(cycle_end_date) over (partition by payroll_legal_entity_id order by cycle_end_date) as lag_regular_cycle_end_date
    from fact_payroll_cycle
    where payroll_event_type = 'REGULAR'
),

onboarding_integration_prep as (
    -- the logic aligned with stakeholder is to count the data update in the next regular cycle (see sheets link on top of model)
    select
        pp.payroll_event_id,
        pe.employment_created_at,
        pe.contract_oid,
        iff(
            pe.employment_created_at > coalesce(rc.lag_regular_cycle_end_date, '2000-01-01') and pe.employment_created_at <= pp.cycle_end_date,
            true,
            false
        ) as is_cycle_attributed_onboarding,
        iff(is_cycle_attributed_onboarding = true and pe.vendor = 'payspace' and pe.synced_date is not null, true, false)
            as is_dl_cycle_attributed_onboarding
    from {{ ref('dim_payroll_employments') }} as pe
        inner join {{ ref('fact_payroll_processing') }} as pp
            on pe.contract_oid = pp.contract_oid
        left join regular_cycle_lag_lead_cycles as rc
            on pp.payroll_event_id = rc.payroll_event_id
    where
        pp.payroll_event_type = 'REGULAR'
    group by all
),

onboarding_integration as (
    select
        payroll_event_id,
        count(distinct case when is_cycle_attributed_onboarding = true then contract_oid end) as cnt_total_contracts_onboarded,
        count(distinct case when is_dl_cycle_attributed_onboarding = true then contract_oid end) as cnt_dl_contracts_onboarded
    from onboarding_integration_prep
    group by all
),

data_update_integration_prep as (
    -- the logic aligned with stakeholder is to count the data update in the next regular cycle (see sheets link on top of model)
    select
        pp.payroll_event_id,
        pp.cycle_start_date,
        pp.cycle_end_date,
        rc.lag_regular_cycle_end_date,
        dcml.created_at,
        dcml.change_log_id,
        iff(dcml.created_at > coalesce(rc.lag_regular_cycle_end_date, '2000-01-01') and dcml.created_at <= pp.cycle_end_date, true, false)
            as is_cycle_attributed_data_change,
        iff(
            is_cycle_attributed_data_change = true and dcml.vendor = 'PAYSPACE' and dcml.is_checked_by_prm = true and dcml.is_integrated_api = true,
            true,
            false
        ) as is_dl_cycle_attributed_data_change

    from {{ ref('data_changes_management_logs') }} as dcml
        inner join {{ ref('fact_payroll_processing') }} as pp
            on dcml.employee_contract_oid = pp.contract_oid
        left join regular_cycle_lag_lead_cycles as rc
            on pp.payroll_event_id = rc.payroll_event_id
    where pp.payroll_event_type = 'REGULAR'

    group by all
),

data_update_integration as (
    select
        payroll_event_id,
        count(distinct case when is_cycle_attributed_data_change = true then change_log_id end) as cnt_total_data_logs,
        count(distinct case when is_dl_cycle_attributed_data_change = true then change_log_id end) as cnt_dl_data_logs
    from data_update_integration_prep
    group by all
),

employee_sync_integration_prep as (
    select
        pp.payroll_event_id,
        pp.cycle_start_date,
        pp.cycle_end_date,
        rc.lag_regular_cycle_end_date,
        sc.sync_entity_created_at,
        sc.contract_oid,
        iff(
            sc.sync_entity_created_at > coalesce(rc.lag_regular_cycle_end_date, '2000-01-01') and sc.sync_entity_created_at <= pp.cycle_end_date,
            true,
            false
        )
            as is_cycle_attributed_employee_sync,
        iff(
            is_cycle_attributed_employee_sync = true and sc.sync_entity_status = 'SUCCESSFUL',
            true,
            false
        ) as is_dl_cycle_attributed_employee_sync
    from {{ ref('fact_sync_contracts') }} as sc
        inner join {{ ref('fact_payroll_processing') }} as pp
            on sc.contract_oid = pp.contract_oid
        left join regular_cycle_lag_lead_cycles as rc
            on pp.payroll_event_id = rc.payroll_event_id
    where pp.payroll_event_type = 'REGULAR'
),

employee_sync_integration as (

    select
        payroll_event_id,
        count(distinct case when is_cycle_attributed_employee_sync = true then contract_oid end) as cnt_total_employee_sync,
        count(distinct case when is_dl_cycle_attributed_employee_sync = true then contract_oid end) as cnt_dl_employee_sync
    from employee_sync_integration_prep
    group by all
),

/* UNION ALL to join logic that apply to results before 2025-07-01 with logic valid from 2025-07-01 */
payslip_retrieval as (
    select
        pc.payroll_event_id,
        pc.has_payslip_retrieval_dl,
        count(distinct pp.payslip_id) as cnt_payslips
    from {{ ref('fact_payroll_cycles') }} as pc
        left join {{ ref('fact_payslips') }} as pp
            on pc.payroll_event_id = pp.payroll_event_external_id
    where
        pc.has_payslip_retrieval_dl = true
        and pp.payslip_status = 'published'
        and date_trunc(month, pc.cycle_start_date) < '2025-07-01'
    group by 1, 2

    union all

    select
        pc.payroll_event_id,
        pc.has_payslip_retrieval_dl,
        pprt.count_processed_payslips as cnt_payslips
    from {{ ref('fact_payroll_cycles') }} as pc
        inner join {{ ref('stg_deel_payroll_data_sync_hub__payslip_package_retrieval_tasks') }} as pprt
            on pc.payroll_event_id = pprt.payroll_event_id
    where date_trunc(month, pc.cycle_start_date) >= '2025-07-01'
    /* one payroll event could have 2+ payslip retrieval. Getting the most recent retrieval */
    qualify row_number() over (partition by pc.payroll_event_id order by pprt.retrieval_updated_at desc) = 1
),

rtp_syncs as (
    select
        sync.payroll_event_id,
        count(distinct sync.payroll_entry_sync_result_id) as cnt_total_rtp_sync,
        count(distinct case when sync.is_success = true then sync.payroll_entry_sync_result_id end) as cnt_success_rtp_sync
    from {{ ref('fact_payroll_entry_sync_results') }} as sync
        inner join {{ ref('fact_payroll_cycles') }} as pc
            on sync.payroll_event_id = pc.payroll_event_id
    where
        pc.has_rtp_enabled = true
    group by all
),

g2n_retrieval as (
    select
        g2n.payroll_event_id,
        count(distinct g2n.history_log_record_id) as cnt_dl_g2n_retrieved,
        count(distinct case when g2n.status = 'SUCCESS' then g2n.history_log_record_id end) as cnt_success_dl_g2n_retrieved,
        cnt_dl_g2n_retrieved = cnt_success_dl_g2n_retrieved as has_g2n_retrieval_dl
    from {{ ref('fact_g2n_retrieval') }} as g2n
    where g2n.source = 'PAYSPACE'
    group by all
),

final as (
    select distinct
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['pc.payroll_event_id']) }} as unique_key,
        pc.payroll_event_id,
        pc.payroll_legal_entity_id,

        -- Strings
        pc.experience_type,
        pc.payroll_event_type,
        pc.vendor,

        -- Numerics
        coalesce(oi.cnt_total_contracts_onboarded, 0) as cnt_total_contracts_onboarded,
        coalesce(oi.cnt_dl_contracts_onboarded, 0) as cnt_dl_contracts_onboarded,
        coalesce(dui.cnt_total_data_logs, 0) as cnt_total_data_logs,
        coalesce(dui.cnt_dl_data_logs, 0) as cnt_dl_data_logs,
        coalesce(g2n.cnt_dl_g2n_retrieved, 0) as cnt_dl_g2n_retrieved,
        coalesce(g2n.cnt_success_dl_g2n_retrieved, 0) as cnt_success_dl_g2n_retrieved,
        coalesce(rs.cnt_total_rtp_sync, 0) as cnt_total_rtp_sync,
        coalesce(rs.cnt_success_rtp_sync, 0) as cnt_success_rtp_sync,
        coalesce(esi.cnt_total_employee_sync, 0) as cnt_total_employee_sync,
        coalesce(esi.cnt_dl_employee_sync, 0) as cnt_dl_employee_sync,
        coalesce(pr.cnt_payslips, 0) as cnt_dl_payslips,

        -- Booleans
        iff(
            coalesce(oi.cnt_total_contracts_onboarded, 0) = coalesce(oi.cnt_dl_contracts_onboarded, 0),
            true,
            false
        ) as has_contract_onboarded_dl_automation,
        iff(coalesce(dui.cnt_total_data_logs, 0) = coalesce(dui.cnt_dl_data_logs, 0), true, false)
            as has_data_update_dl_automation,
        iff(g2n.cnt_dl_g2n_retrieved = g2n.cnt_success_dl_g2n_retrieved and g2n.cnt_dl_g2n_retrieved > 0, true, false)
            as has_g2n_retrieval_dl_automation,
        iff(rs.cnt_total_rtp_sync = rs.cnt_success_rtp_sync, true, false) as has_rtp_sync_dl_automation,
        iff(
            coalesce(esi.cnt_total_employee_sync, 0) = coalesce(esi.cnt_dl_employee_sync, 0),
            true,
            false
        ) as has_employee_sync_integration_automation,
        coalesce(pr.has_payslip_retrieval_dl, false) as has_payslip_retrieval_dl_automation,
        pc.is_cycle_active,

        -- Dates
        pc.cycle_start_date,
        pc.cycle_end_date
        -- Timestamps

    from fact_payroll_cycle as pc
        left join onboarding_integration as oi
            on pc.payroll_event_id = oi.payroll_event_id
        left join data_update_integration as dui
            on pc.payroll_event_id = dui.payroll_event_id
        left join payslip_retrieval as pr
            on pc.payroll_event_id = pr.payroll_event_id
        left join rtp_syncs as rs
            on pc.payroll_event_id = rs.payroll_event_id
        left join g2n_retrieval as g2n
            on pc.payroll_event_id = g2n.payroll_event_id
        left join employee_sync_integration as esi
            on pc.payroll_event_id = esi.payroll_event_id
    where
        pc.cycle_start_date is not null
)

select *
from final
