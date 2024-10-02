-- fact_gp_organization.sql

{{ config(
    materialized = 'table',
    unique_key = 'organization_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with sf_first_onboarding_timestamp as (
    select
        sda.organization_id,
        min(case when opps.stage_name = 'Onboarding' then opps.partition_date::timestamp end) as first_started_onboarding_at,
        min(case when opps.stage_name = 'Closed Won' then opps.partition_date::timestamp end) as closed_won_at
    from
        {{ ref('int_salesforce_opportunities') }} as o
        left join {{ ref('int_salesforce_opportunities_daily') }} as opps
            on o.opportunity_id = opps.opportunity_id
        left join {{ ref('stg_salesforce_deel__accounts') }} as sda
            on o.account_id = sda.account_id
    where
        opps.stage_name in ('Onboarding', 'Closed Won')
        and o.product_code_list ilike '%gp%'
    group by all
),

organizations as (
    select
        organization_id,
        min(first_payroll_cycle_generated_at) as first_payroll_cycle_generated_at,
        min(first_payroll_cycle_completed_at) as first_payroll_cycle_completed_at,
        min(created_at) as first_entity_created_at,
        min(gp_enabled_at) as first_entity_gp_enabled_at,
        min(first_parallel_payroll_cycle_generated_at) as first_parallel_payroll_cycle_generated_at,
        min(first_parallel_payroll_cycle_completed_at) as first_parallel_payroll_cycle_completed_at,
        min(first_regular_payroll_cycle_generated_at) as first_regular_payroll_cycle_generated_at,
        min(first_regular_payroll_cycle_completed_at) as first_regular_payroll_cycle_completed_at,
        min(first_payroll_submitted_at) as first_payroll_submitted_at,
        min(first_parallel_payroll_submitted_at) as first_parallel_payroll_submitted_at,
        min(first_parallel_payroll_approved_at) as first_parallel_payroll_approved_at,
        min(first_regular_payroll_submitted_at) as first_regular_payroll_submitted_at,
        min(first_regular_payroll_approved_at) as first_regular_payroll_approved_at,
        count(distinct payroll_legal_entity_id) as count_entity,
        count(distinct case when is_gp_soft_churn then payroll_legal_entity_id end) as count_entity_soft_churn,
        count(distinct case when is_gp_hard_churn then payroll_legal_entity_id end) as count_entity_hard_churn,
        max(gp_soft_churn_date) as last_gp_entity_soft_churn_date,
        max(gp_hard_churn_date) as last_gp_entity_hard_churn_date
    from {{ ref('dim_gp_entities') }}
    where organization_id is not null
    group by 1
),

organization_msa_upload_timestamp as ( -- note: msa is signed at organization / client level, not entity
    select
        organization_id,
        min(created_at) as gp_msa_uploaded_at
    from {{ ref('dim_public_files') }}
    where
        process_type = 'msa'
        and organization_id is not null
    group by 1
),

organization_contracts as (
    select
        organization_id,
        min(case when contract_type_main = 'eor' then created_at end) as first_eor_contract_created_at,
        min(case when contract_type_main = 'gp' then created_at end) as first_gp_contract_created_at
    from {{ ref('int_contracts') }}
    group by 1
),

gainsight_projects as (
    select
        organization_id,
        min(created_at) as first_gainsight_project_created_at
    from {{ ref('gainsight_success_plan') }}
    where
        success_plan_type = 'GP'
    group by all
),

--1st regular gp cycles
first_regular_cycles as (
    select
        pc.organization_id,
        pc.cycle_start_date as first_regular_cycle_start_date,
        count(distinct pc.payroll_legal_entity_id) as count_gp_entity_onboarded,
        sum(pc.g2n_total_employees) as count_gp_employees_onboarded
    from {{ ref('fact_payroll_cycles') }} as pc
    where
        pc.payroll_event_type = 'REGULAR'
        and pc.experience_type = 'GP'
        --removes future regular cycles
        and pc.cycle_start_date <= current_date
    group by all
    -- gets first regular cycle: rank to capture where multiple entities onboarded
    qualify rank() over (partition by pc.organization_id order by pc.cycle_start_date asc) = 1
),

final as (
    select
        org.organization_id,

        sf.closed_won_at,
        msa.gp_msa_uploaded_at,
        sf.first_started_onboarding_at,
        gain.first_gainsight_project_created_at,
        org.first_entity_created_at,
        iff(
            gain.first_gainsight_project_created_at > org.first_regular_payroll_cycle_completed_at,
            org.first_entity_created_at,
            greatest_ignore_nulls(org.first_entity_created_at, gain.first_gainsight_project_created_at)
        ) as first_entity_created_at_adj,
        org.first_entity_gp_enabled_at,
        con.first_gp_contract_created_at,
        con.first_eor_contract_created_at,
        org.first_payroll_cycle_generated_at,
        org.first_payroll_cycle_completed_at,
        org.first_payroll_submitted_at,
        org.first_parallel_payroll_cycle_generated_at,
        org.first_parallel_payroll_cycle_completed_at,
        org.first_parallel_payroll_submitted_at,
        org.first_parallel_payroll_approved_at,
        org.first_regular_payroll_cycle_generated_at,
        org.first_regular_payroll_cycle_completed_at,
        org.first_regular_payroll_submitted_at,
        org.first_regular_payroll_approved_at,
        frc.count_gp_entity_onboarded,
        frc.count_gp_employees_onboarded,
        org.count_entity_soft_churn as count_gp_entity_soft_churn,
        org.count_entity_hard_churn as count_gp_entity_hard_churn,
        --all entities are is_gp_soft_churn
        org.count_entity = org.count_entity_soft_churn as is_gp_soft_churn,
        --all entities are is_gp_hard_churn
        org.count_entity = org.count_entity_hard_churn as is_gp_hard_churn,
        case when is_gp_soft_churn then org.last_gp_entity_soft_churn_date end as gp_soft_churn_date,
        case when is_gp_hard_churn then org.last_gp_entity_hard_churn_date end as gp_hard_churn_date,

        /*
        -- this is the new GP client onboarding metric:
            -- 1st entity created to 1st regular cycle end date
            -- excluding clients where 1st entity was created before July 2023
        -- Previously we used salesforce onboarding start timestamp to payroll cycle completed
        */
        case
            when org.first_entity_created_at::date < '2023-07-01' then null
            when org.first_entity_created_at is not null and org.first_regular_payroll_cycle_completed_at is not null
                then timestampdiff(day, first_entity_created_at_adj, org.first_regular_payroll_cycle_completed_at)
        end as time_to_onboard_client_days,

        --onboarding milestones
        case
            when org.first_entity_created_at::date < '2023-07-01' then null
            when sf.first_started_onboarding_at is not null and org.first_entity_created_at is not null
                then timestampdiff(day, sf.first_started_onboarding_at, org.first_entity_created_at)
        end as days_sf_onboarding_to_first_entity_created,
        case
            when org.first_entity_created_at::date < '2023-07-01' then null
            when org.first_entity_created_at is not null and org.first_entity_gp_enabled_at is not null
                then timestampdiff(day, org.first_entity_created_at, org.first_entity_gp_enabled_at)
        end as days_first_entity_created_to_first_entity_gp_enabled

    from
        organizations as org
        left join organization_msa_upload_timestamp as msa
            on org.organization_id = msa.organization_id
        left join sf_first_onboarding_timestamp as sf
            on org.organization_id = sf.organization_id
        left join organization_contracts as con
            on org.organization_id = con.organization_id
        left join gainsight_projects as gain
            on org.organization_id = gain.organization_id
        left join first_regular_cycles as frc
            on org.organization_id = frc.organization_id
)

select *
from final
