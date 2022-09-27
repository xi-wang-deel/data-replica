{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    unique_key = 'termination_stat_monthly_id',
    tags = ['hourly', 'success']
) }}

select
    o.organization_id,
    coalesce(date_trunc(month, fet.end_date)::date,date_trunc(month, fet.client_desired_end_date)::date) as month_end,
    count(distinct case when fet.termination_addressable = true and fet.status != 'COMPLETED' then fet.termination_id end) as pending_addressable_terminations,
    count(distinct case when fet.termination_addressable = false and fet.status != 'COMPLETED' then fet.termination_id end) as pending_unaddressable_terminations,
    count(distinct case when fet.termination_addressable = true and fet.status = 'COMPLETED' then fet.termination_id end) as comp_addressable_terminations,
    count(distinct case when fet.termination_addressable = false and fet.status = 'COMPLETED' then fet.termination_id end) as comp_unaddressable_terminations,
    count(distinct fet.termination_id ) as total_terminations
from {{ ref('fact_eor_contracts') }} fec
    left join {{ ref('fact_contracts') }} fc
        on fec.contract_id = fc.contract_id
    left join {{ ref('fact_eor_terminations') }} fet
        on fec.eor_contract_id = fet.eor_contract_id
    left join {{ ref('dim_organization') }} o
        on o.organization_id = fc.organization_id
where fet.status != 'CANCELLED'
    and fet.deleted_at is null
group by
    1, 2
having total_terminations > 0