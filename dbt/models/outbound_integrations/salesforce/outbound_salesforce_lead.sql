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
            'vendor_location', 'vendor_phone_number', 'vendor_seniority', 'marketing_engaged_at::date']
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

marketing_conversions as (
    select
        el.lead_id,
        max(iauc.marketing_qualified_at) as marketing_qualified_at
    from {{ ref('int_account_user_conversions') }} as iauc
        inner join enrichment_leads as el
            on iauc.account_user_id = el.account_user_id
    group by 1
),

marketing_events as (
    select *
    from {{ ref('int_lead_scoring_events') }}
),

most_recent_event as (
    select
        el.lead_id,
        max(me.event_at) as marketing_engaged_at
    from marketing_events as me
        inner join enrichment_leads as el
            on me.account_user_id = el.account_user_id
        left join
            marketing_conversions as mc
            on
                el.lead_id = mc.lead_id
    where
        me.event_at < coalesce(mc.marketing_qualified_at, current_timestamp)
    group by 1
),

all_properties as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(
            ['el.department_enriched', 'el.job_title_enriched', 'el.linkedin_profile_url_enriched',
            'el.country_enriched', 'el.direct_phone_number_enriched', 'el.management_level_enriched', 'mre.marketing_engaged_at::date']
        ) }} as unique_key,
        el.lead_id,

        -- Strings
        el.department_enriched,
        el.education_list_enriched,
        el.hire_date_enriched,
        el.job_title_enriched,
        el.linkedin_profile_url_enriched,
        el.country_enriched,
        el.direct_phone_number_enriched,
        el.previous_accounts_list_enriched,
        el.management_level_enriched,
        el.skills_list_enriched,
        el.city_enriched,

        -- Timestamps
        to_varchar(mre.marketing_engaged_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as marketing_engaged_at_formatted
    from enrichment_leads as el
        left join
            most_recent_event as mre
            on
                el.lead_id = mre.lead_id
),

final as (
    select
        ap.*,
        current_timestamp as updated_at
    from
        all_properties as ap
    {% if is_incremental() %} --noqa
            left join salesforce_leads as sl
                on ap.lead_id = sl.lead_id
        where ap.unique_key != sl.unique_key
    {% endif %} --noqa
)

select * from final
