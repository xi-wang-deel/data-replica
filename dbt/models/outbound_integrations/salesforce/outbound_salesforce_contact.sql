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

-- sqlfluff: disable=LT02
with salesforce_contacts as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(
            ['vendor_department', 'vendor_job_title', 'vendor_linkedin_url', 'vendor_location',
            'vendor_phone_number', 'vendor_seniority', 'vendor_city', 'marketing_engaged_at::date']) }} as unique_key
    from {{ ref('stg_salesforce_deel__contacts') }}
),
-- sqlfluff: enable=LT02

enrichment_contacts as (
    select *
    from {{ ref('int_account_user_enriched') }}
    where contact_id is not null
    -- In cases with multiple leads on the same contact, arbitrarily keep the last row
    qualify row_number() over (partition by contact_id order by account_user_created_at desc, lead_created_at desc) = 1
),

marketing_conversions as (
    select
        ec.contact_id,
        max(iauc.marketing_qualified_at) as marketing_qualified_at
    from {{ ref('int_account_user_conversions') }} as iauc
        inner join enrichment_contacts as ec
            on iauc.account_user_id = ec.account_user_id
    group by 1
),

marketing_events as (
    select *
    from {{ ref('int_lead_scoring_events') }}
),

most_recent_event as (
    select
        ec.contact_id,
        max(me.event_at) as marketing_engaged_at
    from marketing_events as me
        inner join enrichment_contacts as ec
            on me.account_user_id = ec.account_user_id
        left join
            marketing_conversions as mc
            on
                ec.contact_id = mc.contact_id
    where
        me.event_at < coalesce(mc.marketing_qualified_at, current_timestamp)
    group by 1
),

all_properties as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(
            ['ec.department_enriched', 'ec.job_title_enriched', 'ec.linkedin_profile_url_enriched', 'ec.country_enriched',
            'ec.direct_phone_number_enriched', 'ec.management_level_enriched', 'ec.city_enriched', 'mre.marketing_engaged_at::date']
        ) }} as unique_key,
        ec.contact_id,

        -- Strings
        ec.department_enriched,
        ec.education_list_enriched,
        ec.hire_date_enriched,
        ec.job_title_enriched,
        ec.linkedin_profile_url_enriched,
        ec.country_enriched,
        ec.direct_phone_number_enriched,
        ec.previous_accounts_list_enriched,
        ec.management_level_enriched,
        ec.skills_list_enriched,
        ec.city_enriched,

        -- Timestamps
        to_varchar(mre.marketing_engaged_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as marketing_engaged_at_formatted
    from enrichment_contacts as ec
        left join
            most_recent_event as mre
            on
                ec.contact_id = mre.contact_id
),

final as (
    select
        ap.*,
        current_timestamp as updated_at
    from
        all_properties as ap
    {% if is_incremental() %} --noqa
            left join salesforce_contacts as sc
                on ap.contact_id = sc.contact_id
        where ap.unique_key != sc.unique_key
    {% endif %} --noqa
)

select * from final
