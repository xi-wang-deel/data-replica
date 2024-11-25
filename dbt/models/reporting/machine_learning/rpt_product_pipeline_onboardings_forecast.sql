-- rpt_product_pipeline_onboardings_forecast.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['ml'],
    persist_docs={"relation": true, "columns": true}
) }}

select
    co.*,
    so.account_id,
    case
        when so.opportunity_type = 'Existing Business' then co.employees_onboarded
        when (co.employees_onboarded - co.activated_contracts) < 0 then 0
        else co.employees_onboarded - co.activated_contracts
    end as adjusted_quantity,
    (co.employees_onboarded > 0 and co.activated_contracts = 0) as is_new_entity,
    coalesce(co.actual_go_live_date, co.planned_go_live_date) as coalesced_go_live_date
from {{ ref('cs_onboarding') }} as co
    left join {{ ref('salesforce_opportunities') }} as so
        on co.sf_opportunity_id = so.opportunity_id
