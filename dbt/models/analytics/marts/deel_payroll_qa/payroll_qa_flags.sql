-- payroll_qa_flags.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core_payroll',
    unique_key = 'unique_key',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with dim_date as (
    select date as calendar_date
    from {{ ref('dim_date') }}
    where date between '2023-08-01' and current_date() --2023-08-01 to have the count of active contracts for August-23
),

payroll_qa_flag as (
    select *
    from {{ ref('stg_deel_payroll_qa__flags') }}
),

active_contracts as (
    select
        date,
        contract_type_main,
        contract_oid
    from {{ ref('all_contracts_activity') }}
    where
        (is_internal = false or is_internal is null)
        and date >= '2023-08-16' -- first data in payroll QA flag
        and contract_type_main in ('gp', 'eor')
),

daily_active_contracts as (
    select
        date,
        count(distinct case when contract_type_main = 'gp' then contract_oid end) as count_daily_active_gp_contracts,
        count(distinct case when contract_type_main = 'eor' then contract_oid end) as count_daily_active_eor_contracts
    from active_contracts
    group by 1
),

weekly_active_contracts as (
    select
        date_trunc('week', date) as week,
        count(distinct case when contract_type_main = 'gp' then contract_oid end) as count_weekly_active_gp_contracts,
        count(distinct case when contract_type_main = 'eor' then contract_oid end) as count_weekly_active_eor_contracts
    from active_contracts
    group by 1
),

monthly_active_contracts as (
    select
        date_trunc('month', date) as month,
        count(distinct case when contract_type_main = 'gp' then contract_oid end) as count_monthly_active_gp_contracts,
        count(distinct case when contract_type_main = 'eor' then contract_oid end) as count_monthly_active_eor_contracts
    from active_contracts
    group by 1
),

final as (
    select
        -- IDs
        {{ dbt_utils.surrogate_key(['dim_date.calendar_date', 'payroll_qa_flag.flag_id']) }} as unique_key,
        payroll_qa_flag.flag_id,
        payroll_qa_flag.public_id,
        payroll_qa_flag.legal_entity_id,
        payroll_qa_flag.payroll_event_id,
        payroll_qa_flag.runs_id,
        payroll_qa_flag.eor_id,
        payroll_qa_flag.icp_id,
        payroll_qa_flag.contract_oid,

        -- Strings
        payroll_qa_flag.country,
        payroll_qa_flag.flag_description,
        payroll_qa_flag.contract_type,
        payroll_qa_flag.flag_type,
        payroll_qa_flag.qa_type,
        payroll_qa_flag.employee_name,
        payroll_qa_flag.target,
        payroll_qa_flag.aggregator_alias,
        payroll_qa_flag.legal_entity_name,
        payroll_qa_flag.flag_status,

        -- Numerics
        daily_active_contracts.count_daily_active_gp_contracts,
        daily_active_contracts.count_daily_active_eor_contracts,
        weekly_active_contracts.count_weekly_active_gp_contracts,
        weekly_active_contracts.count_weekly_active_eor_contracts,
        monthly_active_contracts.count_monthly_active_gp_contracts,
        monthly_active_contracts.count_monthly_active_eor_contracts,

        -- Booleans

        -- Dates
        dim_date.calendar_date,
        payroll_qa_flag.lock_date,

        -- Timestamps
        payroll_qa_flag.created_at,
        payroll_qa_flag.updated_at,
        payroll_qa_flag.deleted_at

        -- Semi-structured data

    from dim_date
        left join payroll_qa_flag
            on cast(payroll_qa_flag.created_at as date) = dim_date.calendar_date
        left join daily_active_contracts
            on dim_date.calendar_date = daily_active_contracts.date
        left join weekly_active_contracts
            on dim_date.calendar_date = weekly_active_contracts.week
        left join monthly_active_contracts
            on dim_date.calendar_date = monthly_active_contracts.month
)

select *
from final
