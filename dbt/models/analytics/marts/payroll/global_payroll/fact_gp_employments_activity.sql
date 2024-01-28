-- fact_gp_employments_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with dim_date as (
    select distinct date as date
    from {{ ref('dim_date') }}
    where date <= current_date()
),

    -- comentario apenas para me lembra rno sabado q esse codigo esta certo e agora so push prod
    -- so ver que agora a flag is parallel nao tem nulo e portanto a soma de true + false = total
    -- corrigindo assim o dashboard
    -- qc and delta: https://docs.google.com/spreadsheets/d/11rqffhmQzAklOFOZ-1wWC5MSK2na-qd6uN5K2T4HTVY/edit#gid=1763979872
    -- looker com problemas: per country https://deel.cloud.looker.com/explore/payroll/fact_gp_employments_activity?qid=a17EBZiK07U1JG2y6QfPxc&origin_space=3571&toggle=vis
    -- per parallel flag: https://deel.cloud.looker.com/explore/payroll/fact_gp_employments_activity?qid=S0ux7AF1x9ia13TVHRk0ij&origin_space=3571&toggle=vis
gp_employments as (
    select
        employment.employment_id,
        employment.contract_oid,
        employment.payroll_legal_entity_id,
        employment.gp_contract_id,
        payroll.payroll_event_id,
        payroll.cycle_start_date,
        payroll.cycle_end_date,
        payroll.payroll_event_type,
        payroll.payroll_event_type = 'PARALLEL' as is_parallel_payroll,
        contracts.organization_id,
        contracts.contractor_profile_id,
        contracts.effective_date
    from {{ ref('int_deel_employment_payroll_events_joined') }} as payroll
--     from {{ ref('int_deel_employment_enriched') }} as employment --tem que ser a base de employment co payorll casos como https://admin.deel.network/contracts/3x2zqkp/payroll
        inner join {{ ref('int_contracts') }} as contracts
            on payroll.contract_oid = contracts.contract_oid
        left join {{ ref('int_deel_employment_enriched') }} as employment
            on payroll.contract_oid  = employment.contract_oid
--         left join {{ ref('int_deel_employment_payroll_events_joined') }} as payroll

    where
        employment.gp_contract_id is not null
        and contracts.contract_type = 'global_payroll'
        and payroll_event_type not in ('HISTORICAL')
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dim_date.date', 'gp_employments.contract_oid']) }} as unique_key,
        gp_employments.contract_oid,
        gp_employments.gp_contract_id,
        gp_employments.employment_id,
        gp_employments.payroll_legal_entity_id,
        gp_employments.payroll_event_id,
        gp_employments.organization_id,
        gp_employments.contractor_profile_id,

        -- Booleans
        gp_employments.is_parallel_payroll,

        -- Dates
        dim_date.date as activity_date,

        -- Timestamps
        gp_employments.effective_date as contract_effective_date

    from dim_date
        inner join gp_employments
            on dim_date.date between gp_employments.cycle_start_date and gp_employments.cycle_end_date
--                 and dim_date.date <= contract_with_cycle.last_payroll_end_date_no_offcycle

    --in Feb/23 there are cases of BW cycles with end date = start date of the previous payroll cycle
    qualify row_number() over (partition by unique_key order by payroll_event_type desc) = 1

)

select *
from final
