-- stg_gainsight_deel__company.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with final as (
    select
        -- IDs
        gsid as gs_company_id,
        sfdc_account_id as sf_account_id,
        try_to_numeric(organization_id_2_gc) as organization_id,
        organization_total_workforce_gc as total_workforce,

        -- Strings
        name as organization_name,
        stage as gs_onboarding_stage,
        finance_sponsor_score_gc as stakeholder_seniority_level_finance,
        hr_sponsor_score_gc as stakeholder_seniority_level_hr,
        csm_journey_gc as csm_journey,
        collections_handover_reason_gc as collections_handover_reason,
        key_client_tier_exception_gc as key_client_tier_exception,
        key_client_tier_exception_dropdown_gc as key_client_tier_exception_dropdown,
        region_rev_ops_gc as region_rev_ops,
        hris_gc as hris,
        status as status,
        csm_manager_gc as csm_manager,
        contractor_eor_provider_gc as contractor_eor_provider,
        global_payroll_gc as global_payroll,
        domestic_payroll_gc as domestic_payroll,
        csm_pulse_gc as csm_pulse,

        -- Dates
        created_date::date as created_date,

        -- Timestamps
        created_date as created_at,
        modified_date as updated_at,
        _fivetran_synced
    from {{ source('gainsight_customer_success', 'company') }}
    where
        _fivetran_deleted = false
        and try_to_numeric(organization_id_2_gc) is not null
)

select *
from final
qualify row_number() over (partition by organization_id order by created_at desc) = 1
/*
 * Do not add the QUALIFY clause to the above CTE, as the WHERE clauses might contradict each other and create duplicates.
 * For example, organization_id = 46043, the newest record is deleted, yet the QUALIFY clause would still select it.
 * todo: check whether it makes sense to move that downstream
 */
