-- alert_salesforce_sync_errors_opportunity_qsc.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

{% set fail_threshold = 0.95 %}

-- get the QSCs that were stamped in the last day
with stamped_qsc as (
    select
        opportunity_id,
        sales_qualified_date,
        qualifying_source_category_gtm as qsc_stamped
    from {{ ref('int_salesforce_opportunity_qualifying_source_category') }}
    where sales_qualified_date = current_date - interval '1 days'
),

-- get the QSCs that were pushed to Salesforce in the last day
pushed_sqc as (
    select
        opportunity_id,
        sales_qualified_date,
        qualifying_source_category_gtm as qsc_pushed
    from {{ ref('stg_salesforce_deel__opportunities') }}
    where sales_qualified_date = current_date - interval '1 days'
),

-- get the sync errors for opportunities
errors as (
    select
        sf__id as opportunity_id,
        max_by(sf__error, run_timestamp) as error_message,
        max_by(data, run_timestamp) as payload,
        max(run_timestamp) as last_synced_at
    from {{ source('api', 'salesforce_failures') }}
    where sf__object = 'Opportunity_opportunity'
        and sf__id != ''
    group by 1
),

-- flag if failed to sync to Salesforce
flag_failed_sync as (
    select
        s.sales_qualified_date,
        s.qsc_stamped,
        count(s.opportunity_id) as num_stamped,
        count(p.opportunity_id) as num_pushed,
        -- check at date level if the failure rate is higher than the threshold
        (num_pushed / num_stamped < {{ fail_threshold }}) as has_sync_failed
    from stamped_qsc as s
    left join pushed_sqc as p
        on s.opportunity_id = p.opportunity_id
        and s.sales_qualified_date = p.sales_qualified_date
        and s.qsc_stamped = p.qsc_pushed
    group by all
    having has_sync_failed = true
),

-- get the error details for opportunities that failed to sync to Salesforce
final as (
    select
        s.sales_qualified_date,
        s.opportunity_id,
        s.qsc_stamped,
        p.qsc_pushed,
        e.error_message,
        e.payload,
        e.last_synced_at
    from stamped_qsc as s
    inner join flag_failed_sync as ffs
        on s.sales_qualified_date = ffs.sales_qualified_date
        and s.qsc_stamped = ffs.qsc_stamped
    left join pushed_sqc as p
        on s.opportunity_id = p.opportunity_id
    left join errors as e
        on s.opportunity_id = e.opportunity_id
    where s.qsc_stamped != coalesce(p.qsc_pushed, '')
)

select * from final
