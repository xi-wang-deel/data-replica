-- fact_gp_organization.sql

{{ config(
    materialized = 'table',
    unique_key = 'organization_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly'],
) }}

with organizations as (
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
        org.first_payroll_cycle_generated_at,

        case
            when msa.gp_msa_uploaded_at is not null and org.first_payroll_cycle_completed_at is not null
                then timestampdiff(day, msa.gp_msa_uploaded_at, org.first_payroll_cycle_completed_at)
            when msa.gp_msa_uploaded_at is not null and org.first_payroll_cycle_completed_at is null
                then timestampdiff(day, msa.gp_msa_uploaded_at, current_timestamp())
        end as time_to_onboard_client_days

    from
        organizations as org
        left join organization_msa_upload_timestamp as msa
            on org.organization_id = msa.organization_id
)

select *
from final
