-- int_salesforce_accounts_daily.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'account_date_id',
    schema = 'salesforce',
    tags = ['daily', 'weekly_full_refresh']
) }}

with accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts_daily') }}
    {% if is_incremental() %}
        where partition_date >= (select max(partition_date) from {{ this }}) -- noqa
    {% endif %}
),

deel_public_mapping as (
    select
        sf_account_id as account_id,
        max(organization_id) as organization_id
    from {{ ref('stg_deel_public__salesforce_accounts') }}
    group by 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['a.id', 'a.partition_date']) }} as account_date_id,
        a.partition_date,
        a.id as account_id,
        a.owner_id as account_owner_id,
        a.onboarding_manager_account_owner_c as account_onboarding_manager_id,
        a.user_c as account_csm_id,
        dpm.organization_id,
        a.stage_c as stage,
        a.partner_lead_source_c as partner_ref_code,
        a.created_date as account_created_date,
        a.type as account_type,
        a.ae_territory_designation_c as ae_territory_designation,
        a.sdr_territory_designation_c as sdr_territory_designation,
        a.main_poc_c as account_main_poc_contact_id,
        a.global_payroll_solutions_consultant_c as global_payroll_solutions_consultant_id,
        a.hris_solutions_consultant_c as hris_solutions_consultant_id,
        a.expected_csm_client_segment_c as expected_csm_client_segment
    from
        accounts as a
        left join deel_public_mapping as dpm
            on a.id = dpm.account_id
)

select * from final
