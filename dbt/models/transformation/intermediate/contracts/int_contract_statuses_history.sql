-- int_contract_statuses_history.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with deleted_ids as (
    select contract_id
    from {{ ref('contract_snapshot') }}
    where
        _fivetran_deleted = true
        or deleted_at is not null
),

status_changes as (
    select
        dbt_valid_from,
        dbt_valid_to,
        status,
        contract_type,
        contract_oid,
        contract_id,
        updated_at as status_updated_at,
        created_at
    from
        {{ ref('contract_snapshot') }} as c
    where
        updated_at >= '2021-10-01'
        and not exists (select 1 as col from deleted_ids as i where c.contract_id = i.contract_id)
    qualify coalesce(lag(status) over (partition by contract_id order by dbt_valid_from), '') != status
),

new_and_previous_statuses as (
    select
        dbt_valid_from,
        dbt_valid_to,
        status,
        contract_type,
        contract_oid,
        contract_id,
        status_updated_at,
        created_at,
        lag(status) over (partition by contract_id order by dbt_valid_from) as previous_status,
        lag(status_updated_at) over (partition by contract_id order by dbt_valid_from) as previous_status_updated_at
    from status_changes
    qualify coalesce(lag(status_updated_at) over (partition by contract_id order by dbt_valid_from), created_at) <= status_updated_at
),

full_status_history as (
    select
        contract_id,
        contract_type,
        -- Status change categories as KPIs [EX employee contract only]
        -- EMPLOYEE CONTRACTS [EX]
        -- KPI 1: Time from additional info requested / contract created -->  additional info is under review.
        case
            when contract_type = 'employee' and previous_status = 'new' and status = 'under_review' then 'EX KPI 1'
            when contract_type = 'employee' and previous_status is null and status = 'under_review' then 'EX KPI 1'

            -- KPI 2: Time from additional info is under review -->  additional info is reviewed and approved
            when contract_type = 'employee' and previous_status = 'under_review' and status = 'waiting_for_employee_contract' then 'EX KPI 2'

            -- KPI 3: Time from additional info is reviewed and approved or wasn't required at all --> Employee contract has been sent
            when
                contract_type = 'employee' and previous_status = 'waiting_for_employee_contract' and status = 'waiting_for_employee_sign'
                then 'EX KPI 3'
            when contract_type = 'employee' and previous_status is null and status = 'waiting_for_employee_sign' then 'EX KPI 3'

            -- KPI 4: Time from Employee contract has been sent --> Employee signed
            when contract_type = 'employee' and previous_status = 'waiting_for_employee_sign' and status = 'waiting_for_eor_sign' then 'EX KPI 4'

            -- KPI 4: Time from Employee contract has been sent --> EOR signed (when EOR signature is done automatically, so Employee signature is not captured by snapshot)
            when contract_type = 'employee' and previous_status = 'waiting_for_employee_sign' and status = 'in_progress' then 'EX KPI 5'

            -- KPI 5: Time from Employee signed --> EOR signed
            when contract_type = 'employee' and previous_status = 'waiting_for_eor_sign' and status = 'in_progress' then 'EX KPI 5'

            -- OTHER CONTRACTS [WIP]
        --
        --
        end as kpi,
        previous_status as previous_status,
        status as status,
        coalesce(previous_status_updated_at, created_at) as previous_status_updated_at,
        status_updated_at,
        datediff(
            hours,
            case
                when
                    previous_status is null and status in ('under_review', 'waiting_for_employee_contract', 'waiting_for_employee_sign')
                    then created_at
                else previous_status_updated_at
            end,
            status_updated_at
        ) as time_diff_hours,
        datediff(
            minutes,
            case
                when
                    previous_status is null and status in ('under_review', 'waiting_for_employee_contract', 'waiting_for_employee_sign')
                    then created_at
                else previous_status_updated_at
            end,
            status_updated_at
        ) as time_diff_minutes,
        iff(rank() over (partition by contract_id order by status_updated_at desc) = 1, true, false) as is_most_recent,
        case
            when contract_type = 'eor' and previous_status = 'waiting_for_client_sign' and status = 'under_review' then 1
        end as is_quote_ammendment
    from new_and_previous_statuses
)

select * from full_status_history
