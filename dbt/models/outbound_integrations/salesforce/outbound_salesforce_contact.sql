-- outbound_salesforce_contact.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'contact_id',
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

with salesforce_contacts as (
    select
        *,
        upper(mql_product_category) as mql_product_category_adjusted, -- make sure it aligns in the key
        sales_ready_at::timestamp_ntz(0) as sales_ready_at_ntz,
        {{ dbt_utils.generate_surrogate_key(
            ['sales_ready_at_ntz', 'sales_accepted_date', 'mql_reason', 'mql_reason_details', 'mql_product_category_adjusted',
            'vendor_department', 'vendor_education', 'vendor_hire_date', 'vendor_job_title', 'vendor_linkedin_url', 'vendor_location',
            'vendor_phone_number', 'vendor_previous_company', 'vendor_seniority', 'vendor_skills', 'vendor_city']) }} as unique_key
    from {{ ref('stg_salesforce_deel__contacts') }}
),

account_users as (
    select * from {{ ref('int_account_users') }}
    where contact_id is not null
    -- In cases with multiple leads on the same contact, arbitrarily keep the last row
    qualify row_number() over (partition by contact_id order by account_user_created_at desc) = 1
),

primary_products as (
    select distinct primary_product_code from {{ ref('business_units') }}
),

mqls as (
    select
        iauc.*,
        au.contact_id
    from
        {{ ref('int_account_user_conversions') }} as iauc
        inner join account_users as au
            on iauc.account_user_id = au.account_user_id
    where iauc.marketing_qualified_at is not null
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
    -- only take the most recent MQL for each contact
    qualify row_number() over (partition by m.contact_id order by m.marketing_qualified_at desc) = 1
),

enrichment as (
    select *
    from {{ ref('int_account_user_enriched') }}
    -- In cases with multiple leads on the same contact, arbitrarily keep the last row
    qualify row_number() over (partition by contact_id order by account_user_created_at desc) = 1
),

modified as (
    select
        -- IDs
        iau.contact_id,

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

        -- Timestamps
        md.marketing_qualified_at::timestamp_ntz(0) as account_user_last_marketing_qualified_at_ntz,
        to_varchar(md.marketing_qualified_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as last_marketing_qualified_at,
        iff(md.first_sales_activity_at >= md.marketing_qualified_at, md.first_sales_activity_at::date, null) as sales_accepted_date,
        {{ dbt_utils.generate_surrogate_key(
            ['account_user_last_marketing_qualified_at_ntz', 'sales_accepted_date', 'md.marketing_qualified_reason', 'md.qualifying_event_category', 'mql_product_category',
            'e.department_enriched', 'e.education_list_enriched', 'e.hire_date_enriched', 'e.job_title_enriched', 'e.linkedin_profile_url_enriched',
            'e.country_enriched', 'e.direct_phone_number_enriched', 'e.previous_accounts_list_enriched', 'e.management_level_enriched',
            'e.skills_list_enriched', 'e.city_enriched']
        ) }} as unique_key

    from
        account_users as iau
        left join mql_details as md
            on iau.contact_id = md.contact_id
        left join enrichment as e
            on iau.contact_id = e.contact_id
),

final as (
    select
        m.*,
        current_timestamp as updated_at
    from
        modified as m
    {% if is_incremental() %} --noqa
            left join salesforce_contacts as sc
                on m.contact_id = sc.contact_id
        where m.unique_key != sc.unique_key
    {% endif %} --noqa
)

select * from final
