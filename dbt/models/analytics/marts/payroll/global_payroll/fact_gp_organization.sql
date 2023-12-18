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
        bo.organization_id,
        min(opps.system_modstamp)::timestamp as first_started_onboarding_at
    from
        {{ ref('sf_opportunities_snapshot') }} as opps
        inner join {{ ref('active_salesforce_opportunities_line_item') }} as r
            on opps.opportunity_id = r.opportunity_id
        inner join {{ ref('active_salesforce_opportunities') }} as o
            on o.opportunity_id = opps.opportunity_id
        inner join {{ ref('base_organization') }} as bo
            on bo.account_id = o.account_id
    where
        opps.stage_name = 'Onboarding'
        and r.product_code ilike '%GP%'
    group by 1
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

        case
            when msa.gp_msa_uploaded_at is not null and org.first_payroll_cycle_completed_at is not null
                then timestampdiff(day, msa.gp_msa_uploaded_at, org.first_payroll_cycle_completed_at)
            when msa.gp_msa_uploaded_at is not null and org.first_payroll_cycle_completed_at is null
                then timestampdiff(day, msa.gp_msa_uploaded_at, current_timestamp())
        end as time_to_onboard_client_days,

        case
            when sf.first_started_onboarding_at is not null and org.first_payroll_cycle_completed_at is not null
                then timestampdiff(day, sf.first_started_onboarding_at, org.first_payroll_cycle_completed_at)
            when sf.first_started_onboarding_at is not null and org.first_payroll_cycle_completed_at is null
                then timestampdiff(day, sf.first_started_onboarding_at, current_timestamp())
        end as time_to_onboard_client_days_new

    from
        organizations as org
        left join organization_msa_upload_timestamp as msa
            on org.organization_id = msa.organization_id
        left join sf_first_onboarding_timestamp as sf
            on sf.organization_id = org.organization_id
)

select *
from final
