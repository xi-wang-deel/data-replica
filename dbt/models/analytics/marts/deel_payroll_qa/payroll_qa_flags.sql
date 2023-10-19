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
    select
        date as calendar_date
    from {{ ref('dim_date') }}
    where date between '2023-08-01' and current_date() -- starting in Aug-23 to have the total active contracts in the month
),

payroll_qa_flag as (
    select *
    from {{ ref('stg_deel_payroll_qa__flags') }}
),

active_contracts as (
    select
        date,
        contract_oid
    from {{ ref('all_contracts_activity') }}
    where (is_internal = false or is_internal is null)
),

daily_active_contracts as (
    select
        date,
        count(distinct contract_oid) as count_daily_active_contracts
    from active_contracts
    group by 1
),

weekly_active_contracts as (
    select
        date_trunc('week', date) as week,
        count(distinct contract_oid) as count_weekly_active_contracts
    from active_contracts
    group by 1
),

monthly_active_contracts as (
    select
        date_trunc('month', date) as month,
        count(distinct contract_oid) as count_monthly_active_contracts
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
        daily_active_contracts.count_daily_active_contracts,
        weekly_active_contracts.count_weekly_active_contracts,
        monthly_active_contracts.count_monthly_active_contracts,

        -- Booleans

        -- Dates
        dim_date.calendar_date,
        payroll_qa_flag.lock_date,
        payroll_qa_flag.created_at,
        payroll_qa_flag.updated_at,
        payroll_qa_flag.deleted_at

        -- Timestamps
        -- Semi-structured data

    from dim_date
        left join payroll_qa_flag
            on payroll_qa_flag.created_at::date = dim_date.calendar_date
        left join daily_active_contracts
            on daily_active_contracts.date = dim_date.calendar_date
        left join weekly_active_contracts
            on weekly_active_contracts.week = dim_date.calendar_date
        left join monthly_active_contracts
            on monthly_active_contracts.month = dim_date.calendar_date
)

select *
from final
