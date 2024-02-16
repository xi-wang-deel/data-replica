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
        and o.product_code_list ilike '%GP%'
    group by all
),

organizations as (
    select
        organization_id,
        min(first_payroll_cycle_generated_at) as first_payroll_cycle_generated_at,
        min(first_payroll_cycle_completed_at) as first_payroll_cycle_completed_at,
        min(created_at) as first_entity_created_at,
        min(first_parallel_payroll_cycle_generated_at) as first_parallel_payroll_cycle_generated_at,
        min(first_regular_payroll_cycle_generated_at) as first_regular_payroll_cycle_generated_at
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

organization_employees as (
    select
        organization_id,
        min(contract_created_at) as first_contract_created_at
    from {{ ref('dim_gp_employments') }}
    group by 1
),

final as (
    select
        org.organization_id,

        sf.closed_won_at,
        msa.gp_msa_uploaded_at,
        sf.first_started_onboarding_at,
        org.first_entity_created_at,
        emp.first_contract_created_at,
        org.first_payroll_cycle_generated_at,
        org.first_payroll_cycle_completed_at,
        org.first_parallel_payroll_cycle_generated_at,
        org.first_regular_payroll_cycle_generated_at,


        -- this is the new GP entity onboarding metric. Previously we used MSA upload to payroll cycle completed
        case
            when sf.first_started_onboarding_at is not null and org.first_payroll_cycle_completed_at is not null
                then timestampdiff(day, sf.first_started_onboarding_at, org.first_payroll_cycle_completed_at)
            when sf.first_started_onboarding_at is not null and org.first_payroll_cycle_completed_at is null
                then timestampdiff(day, sf.first_started_onboarding_at, current_timestamp())
        end as time_to_onboard_client_days

    from
        organizations as org
        left join organization_msa_upload_timestamp as msa
            on org.organization_id = msa.organization_id
        left join sf_first_onboarding_timestamp as sf
            on org.organization_id = sf.organization_id
        left join organization_employees as emp
            on org.organization_id = emp.organization_id
)

select *
from final
