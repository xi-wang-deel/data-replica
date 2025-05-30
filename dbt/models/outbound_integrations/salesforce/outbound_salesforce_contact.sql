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
            ['sales_ready_at_ntz', 'sales_accepted_date', 'mql_reason', 'mql_reason_details', 'mql_product_category_adjusted']
        ) }} as last_mql_reason_key
    from {{ ref('stg_salesforce_deel__contacts') }}
),

account_users as (
    select * from {{ ref('int_account_users') }}
    where contact_id is not null
),

primary_products as (
    select distinct primary_product_code from {{ ref('business_units') }}
),

mqls as (
    select * from {{ ref('int_account_user_conversions') }} as iauc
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

modified as (
    select
        iau.contact_id,
        md.marketing_qualified_at::timestamp_ntz(0) as account_user_last_marketing_qualified_at_ntz,
        to_varchar(md.marketing_qualified_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as last_marketing_qualified_at,
        iff(md.first_sales_activity_at >= md.marketing_qualified_at, md.first_sales_activity_at::date, null) as sales_accepted_date,
        md.marketing_qualified_reason as last_marketing_qualified_reason,
        md.qualifying_event_category as last_marketing_qualified_reason_details,
        md.mql_product_category,
        {{ dbt_utils.generate_surrogate_key(
            ['account_user_last_marketing_qualified_at_ntz', 'sales_accepted_date', 'md.marketing_qualified_reason', 'md.qualifying_event_category', 'mql_product_category']
        ) }} as last_mql_reason_key

    from
        account_users as iau
        inner join mql_details as md
            on iau.account_user_id = md.account_user_id
    -- only take the most recent MQL for each contact
    qualify row_number() over (partition by iau.contact_id order by md.marketing_qualified_at desc) = 1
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
    where m.last_mql_reason_key != sc.last_mql_reason_key
    {% endif %} --noqa
)

select * from final
