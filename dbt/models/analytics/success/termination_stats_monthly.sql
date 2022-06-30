{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "success",
    tags = ["hourly", "success"]
) }}

-- this table takes the eor termination records to count the number of terminations per org, by month.
-- this will be to attribute terminations to organization churn and downsell, so we are using the end date or expected end date for the monthly truncation
-- we have bucketed the type of termination into pending/complete, as well as addressable/unaddressable
       -- based on logic within dimension: is_reason_addressable - https://deel.cloud.looker.com/projects/deel/files/looker/views/dbt_eor/fact_eor_termination_steps.view.lkml

select
    o.organization_id,
    coalesce(date_trunc(month, fet.end_date)::date,
        date_trunc(month, fet.client_desired_end_date)::date
    ) as month_end,
    count(distinct
        case
            when ets.step_0_request_data_reason = 'NO_LONGER_WISH_TO_WORK_WITH_DEEL'
                and fet.status != 'COMPLETED'
            then fet.termination_id
        end) as pending_addressable_terminations,
    count(distinct
        case
            when (ets.step_0_request_data_reason != 'NO_LONGER_WISH_TO_WORK_WITH_DEEL' or ets.step_0_request_data_reason is null)
                and fet.status != 'COMPLETED'
            then fet.termination_id
        end) as pending_unaddressable_terminations,
    count(distinct
        case
            when ets.step_0_request_data_reason = 'NO_LONGER_WISH_TO_WORK_WITH_DEEL'
                and fet.status = 'COMPLETED'
            then fet.termination_id
        end) as comp_addressable_terminations,
    count(distinct
        case
            when (ets.step_0_request_data_reason != 'NO_LONGER_WISH_TO_WORK_WITH_DEEL' or ets.step_0_request_data_reason is null)
                and fet.status = 'COMPLETED'
            then fet.termination_id
        end) as comp_unaddressable_terminations,
    count(distinct fet.termination_id ) as total_terminations
from {{ ref('fact_eor_contracts') }} fec
    left join {{ ref('fact_contracts') }} fc
        on fec.contract_id = fc.contract_id
    left join {{ ref('fact_eor_terminations') }} fet
        on fec.eor_contract_id = fet.eor_contract_id
        and fet.status != 'CANCELLED'
        and fet.deleted_at is null
    left join {{ ref('fact_eor_termination_steps') }} ets
        on ets.eor_termination_id = fet.termination_id
    left join {{ ref('dim_organization') }} o
        on o.organization_id = fc.organization_id
group by
    1, 2
having total_terminations > 0
order by 1, 2 desc