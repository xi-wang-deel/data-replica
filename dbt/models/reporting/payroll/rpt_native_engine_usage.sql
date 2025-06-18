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
        cycle_end_date
    from {{ ref('fact_payroll_cycles') }}
    where
        has_embedded_payroll_enabled = false -- no USP
        and is_soft_gp_enabled = false -- no GP Payroll Connect
),

lead_regular_cycle_start_dates as (
    -- to use in the Data Updates logic
    select
        payroll_event_id,
        payroll_legal_entity_id,
        cycle_start_date,
        lead(cycle_start_date) over (partition by payroll_legal_entity_id order by cycle_start_date) as lead_regular_cycle_start_date,
        lead(payroll_event_id) over (partition by payroll_legal_entity_id order by cycle_start_date) as lead_regular_cycle_id
    from fact_payroll_cycle
    where payroll_event_type = 'REGULAR'
),

onboarding_integration as (
    -- one sync in the cycle should trigger TRUE for that cycle
    select distinct
        epe.payroll_event_id,
        boolor_agg(pe.synced_date < pc.cycle_start_date) as has_onboarding_integration
    from {{ ref('dim_payroll_employments') }} as pe
        inner join {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
            on pe.employment_id = epe.employment_id
        inner join {{ ref('fact_payroll_cycles') }} as pc
            on epe.payroll_event_id = pc.payroll_event_id
    where
        pe.vendor = 'payspace'
        and pe.synced_date is not null -- onboarded via API
        and pc.payroll_event_type = 'REGULAR'
    group by all
),

data_update_integration as (
    -- cannot link data updates and cycle
    -- the logic aligned with stakeholder is to count the data update in the next regular cycle (see sheets link on top of model)
    select distinct
        dcml.legal_entity_id,
        lrcd.lead_regular_cycle_id
    from {{ ref('data_changes_management_logs') }} as dcml
        inner join lead_regular_cycle_start_dates as lrcd
            on
                dcml.legal_entity_id = lrcd.payroll_legal_entity_id
                and dcml.synced_at::date between lrcd.cycle_start_date and lrcd.lead_regular_cycle_start_date
    where
        dcml.vendor = 'PAYSPACE'
        and dcml.is_checked_by_prm = true
        and dcml.is_integrated_api = true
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
        boolor_agg(sync.is_success = true) as has_successfull_sync
    from {{ ref('fact_payroll_entry_sync_results') }} as sync
        inner join {{ ref('fact_payroll_cycles') }} as pc
            on sync.payroll_event_id = pc.payroll_event_id
    where
        pc.has_rtp_enabled = true
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['d.date','pc.payroll_event_id']) }} as unique_key,
        pc.payroll_event_id,
        pc.payroll_legal_entity_id,

        -- Strings
        pc.experience_type,
        pc.payroll_event_type,

        -- Numerics
        -- Booleans
        coalesce(oi.has_onboarding_integration, false) as has_contract_onboarded_dl,
        dui.lead_regular_cycle_id is not null as has_data_update_dl,
        pr.payroll_event_id is not null as has_payslip_retrieval_dl,
        rs.payroll_event_id is not null as has_rtp_sync_dl,
        rss.payroll_event_id is not null as has_rtp_successful_sync_dl,

        -- Dates
        pc.cycle_start_date,
        pc.cycle_end_date,
        d.date
        -- Timestamps

    from {{ ref('dim_date') }} as d
        left join fact_payroll_cycle as pc
            on d.date between pc.cycle_start_date and pc.cycle_end_date
        left join onboarding_integration as oi
            on pc.payroll_event_id = oi.payroll_event_id
        left join data_update_integration as dui
            on pc.payroll_event_id = dui.lead_regular_cycle_id
        left join payslip_retrieval as pr
            on pc.payroll_event_id = pr.payroll_event_id
        left join rtp_syncs as rs
            on pc.payroll_event_id = rs.payroll_event_id
        left join rtp_syncs as rss
            on
                pc.payroll_event_id = rss.payroll_event_id
                and rss.has_successfull_sync = true
    where
        d.date <= current_date
        and pc.cycle_start_date is not null
)

select *
from final
