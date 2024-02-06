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
        min(opps.partition_date)::timestamp as first_started_onboarding_at
    from
        {{ ref('int_salesforce_opportunities') }} as o
        left join {{ ref('int_salesforce_opportunities_daily') }} as opps
            on o.opportunity_id = opps.opportunity_id
        left join {{ ref('stg_salesforce_deel__accounts') }} as sda
            on sda.account_id = o.account_id
    where
        opps.stage_name = 'Onboarding'
        and o.product_code_list ilike '%GP%'
    group by all
),

organizations as (
    select
        organization_id,
        min(first_payroll_cycle_generated_at) as first_payroll_cycle_generated_at,
        min(first_payroll_cycle_completed_at) as first_payroll_cycle_completed_at
    from {{ ref('dim_gp_entities_historical') }}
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

final as (
    select
        org.organization_id,

        msa.gp_msa_uploaded_at,
        sf.first_started_onboarding_at,
        org.first_payroll_cycle_generated_at,
        org.first_payroll_cycle_completed_at,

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
)

select *
from final
