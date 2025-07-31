-- outbound_salesforce_contact_marketing_qualification.sql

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
        {{ dbt_utils.generate_surrogate_key(
            ['sales_ready_date', 'mql_reason', 'mql_reason_details', 'mql_product_category_adjusted', 'mql_type']
        ) }} as mql_key
    from {{ ref('stg_salesforce_deel__contacts') }}
),

account_users as (
    select * from {{ ref('int_account_users') }}
    where contact_id is not null
    -- In cases with multiple leads on the same contact, keep the last lead
    qualify row_number() over (partition by contact_id order by account_user_created_at desc, lead_created_at desc) = 1
),

mqls as (
    select
        *,
        -- formatting as in Salesforce picklist options e.g. New_logo, Cross_sell
        initcap(replace('expansion', 'existing_business_', ''), ' ') as mql_type,
        -- Forms a statement like replace(replace(products_of_interest, 'shd', 'cor'), ..., ...) for all products in product_mapping above
        upper(coalesce({% for i in range(product_mapping|length) %}replace({% endfor %} products_of_interest -- noqa
        {% for key, value in product_mapping.items() %}, '{{ key }}', '{{ value }}'){% endfor %}, 'general')) as mql_product_category -- noqa
    from {{ ref('int_account_user_conversions') }}
    where marketing_qualified_at is not null
),

-- Get the last MQL details for each contact
last_mql_details as (
    select
        au.contact_id,
        max(m.marketing_qualified_at) as last_marketing_qualified_at,
        max_by(m.marketing_qualified_reason, m.marketing_qualified_at) as last_marketing_qualified_reason,
        max_by(m.qualifying_event_category, m.marketing_qualified_at) as last_marketing_qualified_reason_details,
        max_by(m.mql_product_category, m.marketing_qualified_at) as last_mql_product_category,
        max_by(m.mql_type, m.marketing_qualified_at) as last_mql_type
    from mqls as m
        inner join account_users as au
            on m.account_user_id = au.account_user_id
    group by all
),

with_mql_key as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['last_marketing_qualified_at::date', 'last_marketing_qualified_reason', 'last_marketing_qualified_reason_details', 'last_mql_product_category', 'last_mql_type']
        ) }} as mql_key,
        *
    from last_mql_details
),

contacts_base as (
    select
        -- IDs
        wmk.mql_key,
        iau.contact_id,

        -- Strings
        wmk.last_marketing_qualified_reason,
        wmk.last_marketing_qualified_reason_details,
        wmk.last_mql_product_category,
        wmk.last_mql_type,
        
        -- Timestamps
        wmk.last_marketing_qualified_at,
        to_varchar(wmk.last_marketing_qualified_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as last_marketing_qualified_at_formatted,

    from
        account_users as iau
        left join with_mql_key as wmk
            on iau.contact_id = wmk.contact_id
),

final as (
    select
        cb.*,
        current_timestamp as mql_updated_at
    from
        contacts_base as cb
    {% if is_incremental() %} --noqa
            left join salesforce_contacts as sc
                on cb.contact_id = sc.contact_id
        where cb.mql_key != sc.mql_key
    {% endif %} --noqa
)

select * from final
