-- stg_gainsight_deel__company_history.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    on_schema_change='sync_all_columns',
    schema = 'gainsight_deel',
    tags = ['daily'],
    full_refresh = false
  )
}}

-- This table is for building a daily perspective into Gainsight Company API data over time
-- We append each day so that we can track things like churn reasons historically

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['organization_id_2_gc', 'current_date()']) }} as unique_key,
        sfdc_account_id as account_id,
        organization_id_2_gc as organization_id,
        slack_channel_id_gc as slack_channel_id,
        -- timestamps
        current_date() as partition_date,
        max_churn_month_gc as last_churn_month,
        onboarding_completed_at_gc as onboarding_completed_at,
        -- strings
        lower(status) as status,
        slack_channel_name_gc as slack_channel_name,
        lower(csm_journey_gc) as csm_journey,
        lower(csm_client_segment_gc) as csm_segment,
        lower(hris_gc) as hris_provider_main,
        lower(hris_other_gc) as hris_provider_other,
        lower(contractor_eor_provider_gc) as contractor_eor_provider,
        lower(global_payroll_gc) as global_payroll_provider_main,
        lower(global_payroll_other_gc) as global_payroll_provider_other,
        lower(domestic_payroll_gc) as domestic_payroll_provider_main,
        lower(domestic_payroll_other_gc) as domestic_payroll_provider_other,
        lower(applicant_tracking_software_gc) as applicant_tracking_provider,
        lower(churn_main_reason_gc) as churned_reason,
        lower(churn_subreason_gc) as churned_sub_reason,
        churn_subreason_addressable_gc as churned_addressable,
        -- numerics
        last_month_saas_revenue_gc as last_month_saas_revenue
        -- booleans
    from {{ source('gainsight_customer_success', 'company') }}
    where
        organization_id_2_gc != '46043'
        and _fivetran_deleted = false
        and try_to_numeric(organization_id_2_gc) is not null -- remove salesforce accounts that are filtered from gainsight
    qualify row_number() over (partition by organization_id_2_gc order by created_date desc) = 1
)

select *
from final
{% if is_incremental() %}
    where partition_date > (select max(partition_date) from {{ this }}) -- add this condition to avoid duplicates on consecutive runs for the daily DAG
{% endif %}
