-- outbound_salesforce_lead.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'lead_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['daily']
) }}

with salesforce_leads as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(
            ['vendor_department', 'vendor_job_title', 'vendor_linkedin_url',
            'vendor_location', 'vendor_phone_number', 'vendor_seniority']
        ) }} as unique_key
    from {{ ref('stg_salesforce_deel__leads') }}
),

-- Only include leads without a converted contact; those cannot be updated on Salesforce
enrichment_leads as (
    select * from {{ ref('int_account_user_enriched') }}
    where
        lead_id is not null
        and contact_id is null
),

enrichment_base as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(
            ['department_enriched', 'job_title_enriched', 'linkedin_profile_url_enriched',
            'country_enriched', 'direct_phone_number_enriched', 'management_level_enriched']
        ) }} as unique_key,
        lead_id,

        -- Strings
        department_enriched,
        education_list_enriched,
        hire_date_enriched,
        job_title_enriched,
        linkedin_profile_url_enriched,
        country_enriched,
        direct_phone_number_enriched,
        previous_accounts_list_enriched,
        management_level_enriched,
        skills_list_enriched,
        city_enriched
    from enrichment_leads
),

final as (
    select
        eb.*,
        current_timestamp as updated_at
    from
        enrichment_base as eb
    {% if is_incremental() %} --noqa
            left join salesforce_leads as sl
                on eb.lead_id = sl.lead_id
        where eb.unique_key != sl.unique_key
    {% endif %} --noqa
)

select * from final
