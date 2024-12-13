-- braze_organizations_contracts.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily']
) }}

with base_contracts as (
    select * from {{ ref('int_contracts') }}
),

final as (
    select
        organization_id,
        min(case
            when
                is_active_now
                then effective_date::date
        end) as first_contract_start_date,
        min(case
            when
                is_shielded
                and contract_type in ('payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones')
                then created_at
        end) as first_shield_contractor_start_date,
        max(contract_type = 'eor') as has_active_eor,
        max(contract_type in ('payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones')
        ) as has_active_ic,
        max(contract_type = 'global_payroll') as has_active_gp,
        max(
            is_shielded and contract_type in (
                'payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones'
            )
        ) as has_active_shield,
        max(coalesce(has_mobility_management_fee_subscription, false)) as has_active_immigration,
        listagg(distinct case when contract_type = 'eor' then contract_country end, ', ')
        within group (order by case when contract_type = 'eor' then contract_country end) as active_eor_country_list,
        listagg(
            distinct case
                when contract_type in ('payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones')
                    then contract_country
            end, ', '
        )
        within group (order by case
            when contract_type in ('payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones')
                then contract_country
        end) as active_ic_country_list,
        listagg(distinct case when contract_type = 'global_payroll' then contract_country end, ', ')
        within group (order by case when contract_type = 'global_payroll' then contract_country end) as active_gp_country_list,
        listagg(distinct case when coalesce(has_mobility_management_fee_subscription, false) = true then contract_country end, ', ')
        within group (order by case when coalesce(has_mobility_management_fee_subscription, false) = true then contract_country end)
            as active_immigration_country_list,
        max(contract_type = 'peo') as has_active_peo,
        max(is_hourly_compensation = true) as has_hourly_compensated_worker,
        count(*) as num_active_contracts
    from base_contracts
    where
        is_active_now
    group by 1
    having num_active_contracts > 0
)

select * from final
