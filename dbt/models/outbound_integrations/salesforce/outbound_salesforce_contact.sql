-- outbound_salesforce_contact.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'contact_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['daily']
) }}

with salesforce_contacts as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(
            ['vendor_department', 'vendor_job_title', 'vendor_linkedin_url', 'vendor_location',
            'vendor_phone_number', 'vendor_seniority', 'vendor_city']) }} as unique_key
    from {{ ref('stg_salesforce_deel__contacts') }}
),

enrichment_contacts as (
    select *
    from {{ ref('int_account_user_enriched') }}
    -- In cases with multiple leads on the same contact, arbitrarily keep the last row
    qualify row_number() over (partition by contact_id order by account_user_created_at desc, lead_created_at desc) = 1
),

enrichment_base as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(
            ['department_enriched', 'job_title_enriched', 'linkedin_profile_url_enriched',
            'country_enriched', 'direct_phone_number_enriched', 'management_level_enriched', 'city_enriched']
        ) }} as unique_key,
        contact_id,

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
    from enrichment_contacts
),

final as (
    select
        eb.*,
        current_timestamp as updated_at
    from
        enrichment_base as eb
    {% if is_incremental() %} --noqa
            left join salesforce_contacts as sc
                on eb.contact_id = sc.contact_id
        where eb.unique_key != sc.unique_key
    {% endif %} --noqa
)

select * from final
