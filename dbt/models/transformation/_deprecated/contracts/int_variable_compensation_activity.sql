-- int_variable_compensation_activity.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly'],
    enabled = False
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
    from {{ ref('int_date') }}
    where date between '2022-01-01' and current_date()

),

last_work_statement_per_contract as (

    select
        c.contract_id,
        ws.work_statement_id
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__work_statements') }} as ws
            on c.contract_id = ws.contract_id

    -- filtering for the last work statement of a given contract
    qualify row_number() over (partition by ws.contract_id order by ws.created_at desc) = 1

),

variable_compensation_info as (
    select
        vc.variable_compensation_id,
        vc.created_at,
        vc.frequency,
        vc.compensation_amount,
        vc.title,
        vc.type,
        vc.effective_date,
        vc.attachment_key,
        c.contract_id,
        c.contract_type,
        case
            -- vc has status = 'ACTIVE' and the last workstatement for a given contract has a corresponding record in the vc-ws link table
            when vc.status = 'ACTIVE' and lws.work_statement_id is not null then c.completed_at

            -- vc has status = 'ACTIVE' and the last workstatement for a given contract has no corresponding record in the vc-ws link table
            when vc.status = 'ACTIVE' and lws.work_statement_id is null then vc.updated_at
        end as deactivated_at,
        min(ws.client_signed_at) as activated_at
    from {{ ref('stg_deel_public__contract_variable_compensations') }} as vc
        left join {{ ref('stg_deel_public__variable_compensations_work_statements') }} as vcw
            on vc.variable_compensation_id = vcw.variable_compensation_id
        left join last_work_statement_per_contract as lws
            on vcw.work_statement_id = lws.work_statement_id
        left join {{ ref('stg_deel_public__work_statements') }} as ws
            on vcw.work_statement_id = ws.work_statement_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on ws.contract_id = c.contract_id

    -- removing variable compensation connected to contract tests
    where c.contract_id is not null

    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['vci.variable_compensation_id', 'd.date']) }} as unique_key,
        d.date,
        vci.variable_compensation_id,
        vci.created_at,
        vci.frequency,
        vci.compensation_amount,
        vci.title,
        vci.type,
        vci.contract_id,
        vci.effective_date,
        vci.attachment_key,
        vci.contract_type,
        vci.activated_at,
        vci.deactivated_at
    from date_base as d
        left join variable_compensation_info as vci
            on d.date between date(vci.activated_at) and coalesce(date(vci.deactivated_at), current_date())
)

select *
from final
