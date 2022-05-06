{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["eor"]
) }}

-- MIGHT NOT USE THIS, SO NOT ADDED "hourly" tag, superseeded by DR-3120

/*
Changelog for important columns for healthcare enrolments
Therefore only show changes post full eor sign
*/

-- Contract latest sign
with contract_full_sign_date as (
    select
        ec.eor_contract_id,
        greatest(c.client_signed_at, c.contractor_signed_at, empc.client_signed_at, empc.contractor_signed_at) as contract_full_sign_at
    from 
        {{ active_snapshot('eor_contract_snapshot') }} ec
        left join {{ active_snapshot('contract_snapshot') }} c
            on ec.contract_id = c.contract_id
        left join {{ active_snapshot('contract_snapshot') }} empc
            on ec.employee_contract_id = empc.contract_id
    where 
        coalesce(c.client_signed_at, c.contractor_signed_at, empc.client_signed_at, empc.contractor_signed_at) is not null
),

-- salary changes
salary_changes as (
    select
        eor_contract_id,
        effective_date,
        lag(effective_date) over (partition by eor_contract_id order by dbt_valid_from) as previous_effective_date,
        salary,
        lag(salary) over (partition by eor_contract_id order by dbt_valid_from) as previous_salary,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('eor_sow_snapshot') }}
    where
        status = 'active'
        and effective_date <= current_date()
    qualify 
        row_number() over (partition by eor_contract_id order by dbt_valid_from) != 1
        and ifnull(lag(salary) over (partition by eor_contract_id order by dbt_valid_from), 0) != ifnull(salary, 0)
),

-- start date changes
eor_start_date_changes as (
    select
        eor_contract_id,
        coalesce(late_start_date, start_date) as start_date,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('eor_sow_snapshot') }}
    where
        status = 'active'
    qualify 
        ifnull(lag(coalesce(late_start_date, start_date)) over (partition by eor_contract_id order by dbt_valid_from), '0') != ifnull(coalesce(late_start_date, start_date), '0')
    order by 1, 3
),

contract_start_date_changes as (
    select
        ec.eor_contract_id,
        c.effective_date,
        c.dbt_valid_from,
        c.dbt_valid_to
    from
        {{ ref('contract_snapshot') }} c
        join {{ active_snapshot('eor_contract_snapshot') }} ec
            on c.contract_id = ec.contract_id
    qualify
        ifnull(lag(c.effective_date) over (partition by ec.eor_contract_id order by c.dbt_valid_from), '0') != ifnull(c.effective_date, '0')
),

start_date_changes as (
    select
        coalesce(es.eor_contract_id, c.eor_contract_id) as eor_contract_id,
        coalesce(es.start_date, c.effective_date) as actual_start_date,
        lag(actual_start_date) over (partition by coalesce(es.eor_contract_id, c.eor_contract_id) order by coalesce(es.dbt_valid_from, c.dbt_valid_from)) as previous_actual_start_date,
        coalesce(es.dbt_valid_from, c.dbt_valid_from) as dbt_valid_from,
        coalesce(es.dbt_valid_to, c.dbt_valid_to) as dbt_valid_to
    from 
        eor_start_date_changes es
        full outer join contract_start_date_changes c
            on es.eor_contract_id = c.eor_contract_id
  qualify 
    row_number() over (partition by coalesce(es.eor_contract_id, c.eor_contract_id) order by coalesce(es.dbt_valid_from, c.dbt_valid_from)) != 1
    and ifnull(lag(actual_start_date) over (partition by coalesce(es.eor_contract_id, c.eor_contract_id) order by coalesce(es.dbt_valid_from, c.dbt_valid_from)), '0') != ifnull(actual_start_date, '0')
),

-- termination date changes
eor_termination_date_changes as (
    select
        eor_contract_id,
        end_date,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('eor_terminations_snapshot') }}
    qualify 
        ifnull(lag(end_date) over (partition by eor_contract_id order by dbt_valid_from), '0') != ifnull(end_date, '0')
),

contract_termination_date_changes as (
    select
        ec.eor_contract_id,
        c.completed_at,
        c.dbt_valid_from,
        c.dbt_valid_to
    from
        {{ ref('contract_snapshot') }} c
        join {{ active_snapshot('eor_contract_snapshot') }} ec
            on c.contract_id = ec.contract_id
    qualify
        ifnull(lag(c.completed_at) over (partition by ec.eor_contract_id order by c.dbt_valid_from), '0') != ifnull(c.completed_at, '0')
),

termination_date_changes as (
    select
        coalesce(es.eor_contract_id, c.eor_contract_id) as eor_contract_id,
        coalesce(es.end_date, c.completed_at) as confirmed_end_date,
        lag(confirmed_end_date) over (partition by coalesce(es.eor_contract_id, c.eor_contract_id) order by coalesce(es.dbt_valid_from, c.dbt_valid_from)) as previous_confirmed_end_date,
        coalesce(es.dbt_valid_from, c.dbt_valid_from) as dbt_valid_from,
        coalesce(es.dbt_valid_to, c.dbt_valid_to) as dbt_valid_to
    from 
        eor_termination_date_changes es
        full outer join contract_termination_date_changes c
            on es.eor_contract_id = c.eor_contract_id
    qualify 
        -- there's no starting value for end dates, we want all of them
        ifnull(lag(confirmed_end_date) over (partition by coalesce(es.eor_contract_id, c.eor_contract_id) order by coalesce(es.dbt_valid_from, c.dbt_valid_from)), '0') != ifnull(confirmed_end_date, '0')
),

-- health plan changes
health_plan_changes as (
    select
        ec.eor_contract_id,
        hp.name as health_plan,
        lag(hp.name) over (partition by ec.eor_contract_id order by ec.dbt_valid_from) as previous_health_plan,
        hpro.name as health_provider, 
        lag(hpro.name) over (partition by ec.eor_contract_id order by ec.dbt_valid_from) as previous_health_provider,
        hp.health_plan_id as health_plan_id, 
        lag(hp.health_plan_id) over (partition by ec.eor_contract_id order by ec.dbt_valid_from) as previous_health_plan_id,
        ec.dbt_valid_from,
        ec.dbt_valid_to
    from
        {{ ref('eor_contract_snapshot') }} ec
        left join {{ active_snapshot('health_plans_snapshot') }} hp
            on ec.health_plan_id = hp.health_plan_id
        left join {{ active_snapshot('health_plan_groups_snapshot') }} hpg
            on hp.health_plan_group_id = hpg.health_plan_group_id
        left join {{ active_snapshot('health_providers_snapshot') }} hpro
            on hpg.health_provider_id = hpro.health_provider_id        
    qualify 
        row_number() over (partition by ec.eor_contract_id order by ec.dbt_valid_from) != 1
        and ifnull(lag(hp.health_plan_id) over (partition by ec.eor_contract_id order by ec.dbt_valid_from), 0) != ifnull(hp.health_plan_id, 0)  -- any id change is a change
),

-- Union changes
changelog as (
    select 
        eor_contract_id,
        'salary' as information_changed,
        object_construct('effective_date', previous_effective_date::date, 'salary', previous_salary) as old_value,
        object_construct('effective_date', effective_date::date, 'salary', salary) as new_value,
        dbt_valid_from as updated_at
    from salary_changes
    union all
    select 
        eor_contract_id,
        'start_date' as information_changed,
        object_construct('start_date', previous_actual_start_date::date) as old_value,
        object_construct('start_date', actual_start_date::date) as new_value,
        dbt_valid_from as updated_at
    from start_date_changes
    union all
    select 
        eor_contract_id,
        'confirmed_end_date' as information_changed,
        object_construct('confirmed_end_date', previous_confirmed_end_date::date) as old_value,
        object_construct('confirmed_end_date', confirmed_end_date::date) as new_value,
        dbt_valid_from as updated_at
    from termination_date_changes
    union all
    select
        eor_contract_id,
        'health_plan' as information_changed,
        object_construct('health_plan_id', previous_health_plan_id, 'health_plan', previous_health_plan, 'health_provider', previous_health_provider) as old_value,
        object_construct('health_plan_id', health_plan_id, 'health_plan', health_plan, 'health_provider', health_provider) as new_value,
        dbt_valid_from as updated_at
    from health_plan_changes       
)   

-- Keep only changes since contract full sign
select
    a.eor_contract_id,
    a.updated_at,
    a.information_changed,
    a.old_value,
    a.new_value
from 
    changelog a
    join contract_full_sign_date b
        on a.eor_contract_id = b.eor_contract_id
where a.updated_at >= b.contract_full_sign_at
order by 1,2