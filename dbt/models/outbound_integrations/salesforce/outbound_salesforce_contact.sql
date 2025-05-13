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
        sales_ready_at::timestamp_ntz(0) as sales_ready_at_ntz,
        {{ dbt_utils.generate_surrogate_key(['sales_ready_at_ntz', 'mql_reason', 'mql_reason_details', 'mql_product_category']) }}
            as last_mql_reason_key
    from {{ ref('stg_salesforce_deel__contacts') }}
),

primary_products as (
    select distinct primary_product_code from {{ ref('business_units') }}
),

mql_details as (
    select
        iaupa.*,
        iff(pp.primary_product_code is null, 'general', pp.primary_product_code) as products_of_interest_adjusted
    from
        {{ ref('int_account_user_property_assignment') }} as iaupa
        inner join primary_products as pp
            on iaupa.products_of_interest = pp.primary_product_code
),

modified as (
    select
        iau.contact_id,
        md.property_assigned_at::timestamp_ntz(0) as account_user_last_marketing_qualified_at_ntz,
        to_varchar(md.property_assigned_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as last_marketing_qualified_at,
        md.property_value as last_marketing_qualified_reason,
        md.event_category as last_marketing_qualified_reason_details,
        -- Forms a statement like replace(replace(products_of_interest, 'shd', 'cor'), ..., ...) for all products in product_mapping above
        upper({% for i in range(product_mapping|length) %}replace({% endfor %}md.products_of_interest_adjusted -- noqa
        {% for key, value in product_mapping.items() %}, '{{ key }}', '{{ value }}'){% endfor %}) as mql_product_category, -- noqa
        {{ dbt_utils.generate_surrogate_key(['account_user_last_marketing_qualified_at_ntz', 'md.property_value',
            'md.event_category', 'mql_product_category']) }} as last_mql_reason_key

    from
        {{ ref('int_account_users') }} as iau
        left join mql_details as md
            on iau.account_user_id = md.account_user_id
    qualify row_number() over (partition by iau.contact_id order by md.property_assigned_at desc) = 1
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
    {% endif %} --noqa
    where
        m.contact_id is not null
        and m.last_marketing_qualified_at is not null
    {% if is_incremental() %} --noqa
            and m.last_mql_reason_key != sc.last_mql_reason_key
    {% endif %} --noqa
)

select * from final
