-- outbound_salesforce_opportunity

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'opportunity_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce'],
) }}

{% set start_date = '2025-07-01' %}
{% set key_fields = ['qualifying_source_category', 'qualifying_horseman', 'opportunity_type_gtm', 'solution_consultant_referral_source_category'] %}

with opportunities as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(key_fields) }} as qsc_key
    from {{ ref('stg_salesforce_deel__opportunities') }}
    where
        sales_qualified_date >= '{{ start_date }}'
        or (sales_qualified_date is null and opportunity_created_at >= '{{ start_date }}')
),

qualifying_source_category_stamped as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(key_fields) }} as qsc_key
    from {{ ref('int_salesforce_opportunities') }}
    where
        sales_qualified_date >= '{{ start_date }}'
        or (sales_qualified_date is null and opportunity_created_at >= '{{ start_date }}')
),

final as (
    select
        qsc.account_id,
        qsc.opportunity_id,
        qsc.sales_qualified_date,
        qsc.qualifying_source_category,
        -- pikclist option doesn't support no_qualifying_horseman_attributed, need to null
        nullif(qsc.qualifying_horseman, 'no_qualifying_horseman_attributed') as horseman,
        qsc.solution_consultant_referral_source_category,
        qsc.opportunity_type_gtm,
        current_timestamp as updated_at
    from qualifying_source_category_stamped as qsc
    {% if is_incremental() %} --noqa
            left join opportunities as o
                on qsc.opportunity_id = o.opportunity_id
        where qsc.qsc_key != o.qsc_key
    {% endif %} --noqa
)

select *
from final
order by account_id desc
