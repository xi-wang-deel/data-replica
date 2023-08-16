--all_contracts_activity.sql
{{
  config(
    materialized= 'incremental',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['daily']
  )
}}


with date_base as (
    select
        date,
        case
            when date = last_day(date) and date_trunc('month', date) != date_trunc('month', current_date()) then 1
            when date = current_date() then 1
            else 0
        end as is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where true
        and date <= current_date()
        {% if is_incremental() %}
        and date >= (select max(date) from {{ this }})
        {% endif %}
),


contract_activation_details as (
    select
        ad.contract_oid,
        c.contract_id,
        case
            when ad.contract_type = 'eor' then 'eor'
            when ad.contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks', 'payg_milestones') then 'ic' -- these contains shielded contracts as well
            when ad.contract_type = 'hris_direct_employee' then 'hris'
            when ad.contract_type = 'global_payroll' then 'gp'
            else ad.contract_type
        end as main_contract_type,
        ad.contract_type as sub_contract_type,
        ad.activated_at,
        ad.deactivated_at
    from {{ ref('int_all_contracts_activation_dates') }} as ad
        left join {{ ref('stg_deel_public__contract') }} as c
            on ad.contract_oid = c.contract_oid
),

final as (
    select
        {{ dbt_utils.surrogate_key(['c.contract_oid', 'c.contract_id', 'd.date']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        c.contract_oid,
        c.contract_id,
        c.main_contract_type,
        c.sub_contract_type
    from date_base as d
        left join contract_activation_details as c
            on d.date between date(c.activated_at) and coalesce(date(c.deactivated_at), current_date())

)

select *
from final
