-- gainsight_onboarding_projects

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'gainsight',
    tags = ['gainsight'],
) }}


with unioned_monday_boards as (
    select
        *,
        1 as source
    from {{ ref('int_monday_onboarding_board') }}
    union all
    select
        *,
        2 as source
    from {{ ref('int_monday_onboarding_subitems') }}
),

final as (
    select *
    from unioned_monday_boards
    qualify row_number() over (partition by gsid order by source desc) = 1
)

select
    -- ids
    unique_key,
    board_plan_id,
    workspace_id,
    company_organization_id,
    -- strings
    plan_name,
    company_admin_link,
    company_client_csm_segment,
    company_name,
    company_region,
    gsid,
    description,
    lead_pim,
    pim_manager,
    pim,
    manager_name,
    obm,
    obm_manager,
    obm_pulse,
    owner,
    owner_manager_name,
    owner_manager,
    prm,
    payroll_implementation_manager_name,
    segment,
    status_name,
    subitems,
    monday_com_board,
    migration_batch,
    -- milestone status
    kick_off_status,
    payroll_activation_status,
    discovery_cmilestone_status,
    ee_onboarding_status,
    document_submission_status,
    deel_training_status,
    internal_handover_status,
    pim_first_payroll_status,
    benefit_deductions_status,
    ytd_parallel_status,
    poa_tpas_employer_set_up_status,
    deposit_payment_status,
    -- timestamps
    created_at,
    last_updated_at
from final
