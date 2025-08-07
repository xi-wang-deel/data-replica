-- outbound_salesforce_lead_marketing_qualification.sql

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

-- noqa: disable=ST03
with salesforce_leads as (
    select
        *,
        upper(mql_product_category) as mql_product_category_adjusted, -- make sure it aligns in the key
        {{ dbt_utils.generate_surrogate_key(
            ['sales_ready_date', 'mql_reason', 'mql_reason_details', 'mql_product_category_adjusted', 'mql_type']
        ) }} as mql_key
    from {{ ref('stg_salesforce_deel__leads') }}
),
-- noqa: enable=ST03

-- Only include leads without a converted contact; those cannot be updated on Salesforce
account_users as (
    select * from {{ ref('int_account_users') }}
    where
        lead_id is not null
        and contact_id is null
),

mqls as (
    select
        *,
        -- formatting as in Salesforce picklist options e.g. New_logo, Cross_sell
        coalesce(initcap(replace(lifecycle_status, 'existing_business_', ''), ' '), 'General') as mql_type,
        -- Forms a statement like replace(replace(products_of_interest, 'shd', 'cor'), ..., ...) for all products in product_mapping above
        upper(coalesce({% for i in range(product_mapping|length) %}replace({% endfor %} products_of_interest -- noqa
        {% for key, value in product_mapping.items() %}, '{{ key }}', '{{ value }}'){% endfor %}, 'general')) as mql_product_category -- noqa
    from {{ ref('int_account_user_conversions') }}
    where marketing_qualified_at is not null
),

-- Get the last MQL details for each lead
last_mql_details as (
    select
        au.lead_id,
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

leads_base as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(
            ['lmd.last_marketing_qualified_at::date', 'lmd.last_marketing_qualified_reason', 'lmd.last_marketing_qualified_reason_details', 'lmd.last_mql_product_category', 'lmd.last_mql_type']
        ) }} as mql_key,
        iau.lead_id,

        -- Strings
        lmd.last_marketing_qualified_reason,
        lmd.last_marketing_qualified_reason_details,
        lmd.last_mql_product_category,
        lmd.last_mql_type,

        -- Timestamps
        lmd.last_marketing_qualified_at,
        to_varchar(lmd.last_marketing_qualified_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as last_marketing_qualified_at_formatted
    from
        account_users as iau
        left join last_mql_details as lmd
            on iau.lead_id = lmd.lead_id
),

final as (
    select
        lb.*,
        current_timestamp as updated_at
    from
        leads_base as lb
    {% if is_incremental() %} --noqa
            left join salesforce_leads as sl
                on lb.lead_id = sl.lead_id
        where lb.mql_key != sl.mql_key
    {% endif %} --noqa
)

select * from final
