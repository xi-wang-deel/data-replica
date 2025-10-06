-- int_entity_features_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_data_hub'],
    enabled = false,
  )
}}

-- ideal schema > unique_key | date | organization_id | entity_id | feature_category | feature_name | metric_name | metric_result
-- all metric_results represented as integers

with daily_entity_spine as ( -- import date / contract_id values for date spine
    select distinct
        date::date as date,
        payroll_legal_entity_id,
        payroll_organization_id as organization_id
    from {{ ref('int_payroll_entity_activity') }}
),

gp_payroll_report_item_template__entities_using as ( -- CTE for the entities_creating_payroll_report_items metric
    select
        t.template_created_at::date as start_date,
        t.template_created_at::date as end_date, -- measuring occurrence as instance in time
        t.payroll_legal_entity_id,
        'gp' as feature_category,
        'payroll_report_item_template' as feature_name,
        'count_payroll_item_templates_created' as metric_name,
        count(distinct t.payroll_report_item_template_id) as metric_result
    from {{ ref('int_gp_report_template_rows') }} as t
    group by all
),

entity_feature_union as ( -- Union all contract feature CTE's into one table
    select *
    from gp_payroll_report_item_template__entities_using
),

final as ( -- Join daily_contract_spine to the contract features union cte
    select
        {{ dbt_utils.generate_surrogate_key(
            ['spine.date', 'spine.payroll_legal_entity_id', 'efu.feature_category', 'efu.feature_name', 'efu.metric_name']
        ) }} as unique_key,

        spine.date,
        spine.payroll_legal_entity_id,
        spine.organization_id,

        efu.feature_category,
        efu.feature_name,
        efu.metric_name,
        efu.metric_result

    from daily_entity_spine as spine
        left join entity_feature_union as efu
            on
                spine.date between efu.start_date and efu.end_date
                and spine.payroll_legal_entity_id = efu.payroll_legal_entity_id
)

select *
from final
