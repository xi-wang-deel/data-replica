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
        has_rtp_enabled
    from {{ ref('fact_payroll_cycles') }}
    where
        has_embedded_payroll_enabled = false -- no USP
        and is_soft_gp_enabled = false -- no GP Payroll Connect
),

entity_features_usage as (
    select
        pe.payroll_legal_entity_id,
        iff(pee.payroll_legal_entity_id is null, false, true) as entity_has_onboarding_integration_usage,
        iff(cl.legal_entity_id is null, false, true) as entity_has_data_change_integration_usage,
        iff(sc.legal_entity_id is null, false, true) as entity_has_employee_sync_integration_usage
    from {{ ref('dim_payroll_entities') }} as pe
        left join {{ ref('dim_payroll_employments') }} as pee
            on pe.payroll_legal_entity_id = pee.payroll_legal_entity_id and pee.vendor = 'PAYSPACE'
        left join {{ ref('data_changes_management_logs') }} as cl
            on pe.payroll_legal_entity_id = cl.legal_entity_id and cl.vendor = 'PAYSPACE'
        left join {{ ref('fact_sync_contracts') }} as sc
            on pe.payroll_legal_entity_id = sc.legal_entity_id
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
    select distinct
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
    select distinct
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
),

employee_sync_integration as (

    select
        payroll_event_id,
        count(distinct case when is_cycle_attributed_employee_sync = true then contract_oid end) as cnt_total_employee_sync,
        count(distinct case when is_dl_cycle_attributed_employee_sync = true then contract_oid end) as cnt_dl_employee_sync
    from employee_sync_integration_prep
    group by all
),


payslip_retrieval as (
    select payroll_event_id
    from {{ ref('fact_payroll_cycles') }}
    where
        has_payslip_retrieval_dl = true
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
        count(distinct case when status = 'SUCCESS' then g2n.history_log_record_id end) as cnt_success_dl_g2n_retrieved,
        cnt_dl_g2n_retrieved = cnt_success_dl_g2n_retrieved as has_g2n_retrieval_dl
    from {{ ref('fact_g2n_retrieval') }} as g2n
    where source = 'PAYSPACE'
    group by all
),

final as (
    select distinct
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['d.date','pc.payroll_event_id']) }} as unique_key,
        pc.payroll_event_id,
        pc.payroll_legal_entity_id,

        -- Strings
        pc.experience_type,
        pc.payroll_event_type,
        pc.vendor,

        -- Numerics
        oi.cnt_total_contracts_onboarded,
        oi.cnt_dl_contracts_onboarded,
        dui.cnt_total_data_logs,
        dui.cnt_dl_data_logs,
        g2n.cnt_dl_g2n_retrieved,
        g2n.cnt_success_dl_g2n_retrieved,
        rs.cnt_total_rtp_sync,
        rs.cnt_success_rtp_sync,
        esi.cnt_total_employee_sync,
        esi.cnt_dl_employee_sync,

        -- Booleans
        iff(
            coalesce(oi.cnt_total_contracts_onboarded, 0) = coalesce(oi.cnt_dl_contracts_onboarded, 0) and entity_has_onboarding_integration_usage,
            true,
            false
        ) as has_contract_onboarded_dl_automation,
        iff(coalesce(dui.cnt_total_data_logs, 0) = coalesce(dui.cnt_dl_data_logs, 0) and entity_has_data_change_integration_usage, true, false)
            as has_data_update_dl_automation,
        iff(g2n.cnt_dl_g2n_retrieved = g2n.cnt_success_dl_g2n_retrieved, true, false) as has_g2n_retrieval_dl_automation,
        iff(rs.cnt_total_rtp_sync = rs.cnt_success_rtp_sync, true, false) as has_rtp_sync_dl_automation,
        iff(
            coalesce(esi.cnt_total_employee_sync, 0) = coalesce(esi.cnt_dl_employee_sync, 0) and entity_has_employee_sync_integration_usage,
            true,
            false
        ) as has_employee_sync_integration_automation,
        iff(pr.payroll_event_id is not null, true, false) as has_payslip_retrieval_dl_automation,

        entity_has_onboarding_integration_usage,
        entity_has_data_change_integration_usage,
        entity_has_employee_sync_integration_usage,


        -- Dates
        pc.cycle_start_date,
        pc.cycle_end_date,
        d.date
        -- Timestamps

    from {{ ref('dim_date') }} as d
        left join fact_payroll_cycle as pc
            on d.date between pc.cycle_start_date and pc.cycle_end_date
        left join entity_features_usage as efu
            on pc.payroll_legal_entity_id = efu.payroll_legal_entity_id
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
        d.date <= current_date
        and pc.cycle_start_date is not null
)

select *
from final
