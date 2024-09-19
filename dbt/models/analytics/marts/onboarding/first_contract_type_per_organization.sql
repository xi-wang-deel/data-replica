--first_contract_type_per_organization

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "onboarding",
    tags = ["hourly", "product"]
) }}

with final as (
    select
        org.organization_id,
        min(fc.created_at) as first_contract_created,
        min(coalesce(org.deel_hr_access_status_changed_at, case when fc.contract_type = 'hris_direct_employee' then fc.created_at end))
            as hris_activated_at,
        min(case when fc.contract_type in ('hris_service_agreement', 'hris_direct_employee') then fc.created_at end) as hris_first_contract_at,
        min(case when fc.msa_type = 'gp_client_agreement' then fc.msa_created_at end) as gp_activated_at,
        min(case when fc.contract_type = 'global_payroll' then fc.created_at end) as gp_first_contract_at,
        min(case when fc.contract_type in ('eor', 'eor_one_off_management_fee', 'eor_management_fee') then fc.created_at end)
            as eor_first_contract_at,
        min(
            case
                when
                    fc.contract_type in (
                        'time_based',
                        'payg_tasks',
                        'payg_milestones',
                        'pay_as_you_go_time_based',
                        'ongoing_time_based',
                        'one_off_service_fee',
                        'milestones'
                    )
                    then fc.created_at
            end
        ) as ic_first_contract_at,
        min(case when fc.contract_type = 'hofy_standalone_payment' then fc.created_at end) as hofy_first_contract_at,
        min(case when fc.contract_type = 'benefits_admin_monthly_platform_fee' then fc.created_at end) as benefits_first_contract_at,
        min(case when fc.contract_type = 'peo' then fc.created_at end) as peo_first_contract_at,
        min(case when fc.contract_type = 'engage_monthly_subscription_fee' then fc.created_at end) as engage_first_contract_at,
        min(case when fc.msa_type = 'shield_msa' then fc.msa_created_at end) as shield_first_contract_at

    from
        {{ ref('dim_organization') }} as org
        left join {{ ref('int_contracts') }} as fc
            on org.organization_id = fc.organization_id
    group by
        1
)

select *
from
    final
