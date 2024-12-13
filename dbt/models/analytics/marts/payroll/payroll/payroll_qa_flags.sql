-- payroll_qa_flags.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['hourly'],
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

qa_changelog as (
    select
        flag_id,
        message as last_change_log_message,
        created_at as last_change_log_message_created_at,
        user_id as last_user_id,
        user_name as last_user_name,
        listagg(message, ' | ') within group (order by created_at asc) over (partition by flag_id) as change_log_message_list,
        listagg(created_at, ' | ') within group (order by created_at asc) over (partition by flag_id) as change_log_message_created_at_list,
        listagg(user_name, ' | ') within group (order by created_at asc) over (partition by flag_id) as change_log_user_name_list
    from {{ ref('stg_deel_payroll_qa__flags_changelog') }}
    where action = 'STATUS_CHANGED'
    qualify row_number() over (partition by flag_id order by created_at desc) = 1
),

active_contracts as (
    select
        ca.date,
        ca.contract_type_main,
        ca.contract_oid,
        ic.contract_country as country
    from {{ ref('int_contract_activity_daily') }} as ca
        left join {{ ref('int_contracts') }} as ic
            on ca.contract_oid = ic.contract_oid
    where
        (ca.eor_is_internal = false or ca.eor_is_internal is null)
        and ca.date >= '2023-08-16' -- first data in payroll QA flag
        and ca.contract_type_main in ('gp', 'eor')
        and ca.is_active_on_date = true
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

daily_active_contracts_by_country as (
    select
        date,
        country,
        count(distinct case when contract_type_main = 'gp' then contract_oid end) as count_daily_active_gp_contracts_by_country,
        count(distinct case when contract_type_main = 'eor' then contract_oid end) as count_daily_active_eor_contracts_by_country
    from active_contracts
    group by 1, 2
),

weekly_active_contracts_by_country as (
    select
        date_trunc('week', date) as week,
        country,
        count(distinct case when contract_type_main = 'gp' then contract_oid end) as count_weekly_active_gp_contracts_by_country,
        count(distinct case when contract_type_main = 'eor' then contract_oid end) as count_weekly_active_eor_contracts_by_country
    from active_contracts
    group by 1, 2
),

monthly_active_contracts_by_country as (
    select
        date_trunc('month', date) as month,
        country,
        count(distinct case when contract_type_main = 'gp' then contract_oid end) as count_monthly_active_gp_contracts_by_country,
        count(distinct case when contract_type_main = 'eor' then contract_oid end) as count_monthly_active_eor_contracts_by_country
    from active_contracts
    group by 1, 2
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dim_date.calendar_date', 'payroll_qa_flag.flag_id']) }} as unique_key,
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
        qa_changelog.last_change_log_message,
        qa_changelog.change_log_message_list,
        qa_changelog.change_log_message_created_at_list,
        qa_changelog.last_user_id,
        qa_changelog.last_user_name,
        qa_changelog.change_log_user_name_list,


        -- Numerics
        daily_active_contracts.count_daily_active_gp_contracts,
        daily_active_contracts.count_daily_active_eor_contracts,
        weekly_active_contracts.count_weekly_active_gp_contracts,
        weekly_active_contracts.count_weekly_active_eor_contracts,
        monthly_active_contracts.count_monthly_active_gp_contracts,
        monthly_active_contracts.count_monthly_active_eor_contracts,

        daily_active_contracts_by_country.count_daily_active_gp_contracts_by_country,
        daily_active_contracts_by_country.count_daily_active_eor_contracts_by_country,
        weekly_active_contracts_by_country.count_weekly_active_gp_contracts_by_country,
        weekly_active_contracts_by_country.count_weekly_active_eor_contracts_by_country,
        monthly_active_contracts_by_country.count_monthly_active_gp_contracts_by_country,
        monthly_active_contracts_by_country.count_monthly_active_eor_contracts_by_country,

        -- Booleans

        -- Dates
        dim_date.calendar_date,
        payroll_qa_flag.lock_date,

        -- Timestamps
        payroll_qa_flag.created_at,
        payroll_qa_flag.updated_at,
        payroll_qa_flag.deleted_at,
        qa_changelog.last_change_log_message_created_at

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
        left join daily_active_contracts_by_country
            on
                cast(payroll_qa_flag.created_at as date) = daily_active_contracts_by_country.date
                and payroll_qa_flag.country = daily_active_contracts_by_country.country
        left join weekly_active_contracts_by_country
            on
                date_trunc('week', cast(payroll_qa_flag.created_at as date)) = weekly_active_contracts_by_country.week
                and payroll_qa_flag.country = weekly_active_contracts_by_country.country
        left join monthly_active_contracts_by_country
            on
                date_trunc('month', cast(payroll_qa_flag.created_at as date)) = monthly_active_contracts_by_country.month
                and payroll_qa_flag.country = monthly_active_contracts_by_country.country
        left join qa_changelog
            on payroll_qa_flag.flag_id = qa_changelog.flag_id
)

select *
from final
