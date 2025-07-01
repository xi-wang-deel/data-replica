-- outbound_salesforce_lead.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'lead_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce']
) }}

{% set product_mapping = {
    'shd': 'cor',
    'pyg': 'lp',
    'mob': 'imm',
    'eng': 'hr',
    'dhr': 'hr'
    }
%}

with salesforce_leads as (
    select
        *,
        upper(mql_product_category) as mql_product_category_adjusted, -- make sure it aligns in the key
        sales_ready_at::date as sales_ready_date,
        {{ dbt_utils.generate_surrogate_key(
            ['sales_ready_date', 'mql_reason', 'mql_reason_details', 'mql_product_category_adjusted',
            'vendor_department', 'vendor_education', 'vendor_hire_date', 'vendor_job_title', 'vendor_linkedin_url',
            'vendor_location', 'vendor_phone_number', 'vendor_previous_company', 'vendor_seniority', 'vendor_skills']
        ) }} as unique_key
    from {{ ref('stg_salesforce_deel__leads') }}
),

-- Only include leads without a converted contact; those cannot be updated on Salesforce
account_users as (
    select * from {{ ref('int_account_users') }}
    where
        lead_id is not null
        and contact_id is null
),

primary_products as (
    select distinct primary_product_code from {{ ref('business_units') }}
),

mqls as (
    select * from {{ ref('int_account_user_conversions') }}
    where marketing_qualified_at is not null
),

mql_details as (
    select
        m.*,
        iff(pp.primary_product_code is null, 'general', pp.primary_product_code) as products_of_interest_adjusted,
        -- Forms a statement like replace(replace(products_of_interest, 'shd', 'cor'), ..., ...) for all products in product_mapping above
        upper({% for i in range(product_mapping|length) %}replace({% endfor %}products_of_interest_adjusted -- noqa
        {% for key, value in product_mapping.items() %}, '{{ key }}', '{{ value }}'){% endfor %}) as mql_product_category -- noqa
    from mqls as m
        left join primary_products as pp
            on m.products_of_interest = pp.primary_product_code
),

enrichment as (
    select *
    from {{ ref('int_account_user_enriched') }}
),

modified as (
    select
        -- IDs
        iau.lead_id,

        -- Strings
        e.department_enriched,
        e.education_list_enriched,
        e.hire_date_enriched,
        e.job_title_enriched,
        e.linkedin_profile_url_enriched,
        e.country_enriched,
        e.direct_phone_number_enriched,
        e.previous_accounts_list_enriched,
        e.management_level_enriched,
        e.skills_list_enriched,
        e.city_enriched,
        md.marketing_qualified_reason as last_marketing_qualified_reason,
        md.qualifying_event_category as last_marketing_qualified_reason_details,
        md.mql_product_category,

        md.marketing_qualified_at::date as account_user_last_marketing_qualified_at_ntz,
        to_varchar(md.marketing_qualified_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as last_marketing_qualified_at,
        iff(md.first_sales_activity_at >= md.marketing_qualified_at, md.first_sales_activity_at::date, null) as sales_accepted_date,
        {{ dbt_utils.generate_surrogate_key(
            ['md.marketing_qualified_at::date', 'md.marketing_qualified_reason', 'md.qualifying_event_category',
            'mql_product_category', 'e.department_enriched', 'e.education_list_enriched', 'e.hire_date_enriched', 'e.job_title_enriched',
            'e.linkedin_profile_url_enriched', 'e.country_enriched', 'e.direct_phone_number_enriched', 'e.previous_accounts_list_enriched',
            'e.management_level_enriched', 'e.skills_list_enriched']
        ) }} as unique_key
    from
        account_users as iau
        left join mql_details as md
            on iau.account_user_id = md.account_user_id
        left join enrichment as e
            on iau.lead_id = e.lead_id
    -- only take the most recent MQL for each lead
    qualify row_number() over (partition by iau.lead_id order by md.marketing_qualified_at desc) = 1
),

final as (
    select
        m.*,
        current_timestamp as updated_at
    from
        modified as m
    {% if is_incremental() %} --noqa
            left join salesforce_leads as sc
                on m.lead_id = sc.lead_id
        where m.unique_key != sc.unique_key
    {% endif %} --noqa
)

select * from final
