{{config({
    "schema": "salesforce",
    "tags": ["attribution_model"]
  })
}}

WITH STG_SALESFORCE_LEADS AS(
    SELECT *
    --FROM DEV_TRANSFORMATION.DBT_SALESFORCE.STG_SALESFORCE_LEADS
    FROM {{ref('stg_salesforce_leads')}}
),

 inbound_demo_form_submissions as (
    select
    DATE_TRUNC('day', SF_LEAD_CREATED_DATE) as period,
    count(*) AS inbound_demo_form_submissions
    FROM STG_SALESFORCE_LEADS
    WHERE SF_LEAD_SOURCE IN ('Inbound-Deel website','Inbound-Partnerships')
    group by 1
    order by 1 desc
),

inbound_demos_booked as (
    select
    DATE_TRUNC('day', SF_LEAD_CREATED_DATE) as period,
    count(*) AS inbound_demos_booked
    FROM STG_SALESFORCE_LEADS
    WHERE SF_LEAD_SOURCE IN ('Inbound-Deel website','Inbound-Partnerships')
    AND SF_FIRST_DEMO_DATE IS NOT NULL
    group by 1
    order by 1 desc
),

inbound_demos_completed as (
    select
    DATE_TRUNC('day', SF_LEAD_CREATED_DATE) as period,
    count(*) AS inbound_demos_completed
    FROM STG_SALESFORCE_LEADS
    WHERE SF_LEAD_SOURCE IN ('Inbound-Deel website','Inbound-Partnerships')
    AND SF_FIRST_DEMO_DATE IS NOT NULL
    AND SF_NO_SHOW_DATE IS NULL
    AND SF_FIRST_DEMO_DATE::timestamp <= current_timestamp
    group by 1
    order by 1 desc
),

inbound_demos_converted as (
    select
    DATE_TRUNC('day', SF_LEAD_CREATED_DATE) as period,
    count(*) AS inbound_demos_converted
    FROM STG_SALESFORCE_LEADS
    WHERE SF_LEAD_SOURCE IN ('Inbound-Deel website','Inbound-Partnerships')
    AND SF_IS_CONVERTED = True
    group by 1
    order by 1 desc
),

inbound_demos_closed as (
    select
    DATE_TRUNC('day', SF_LEAD_CREATED_DATE) as period,
    count(*) AS inbound_demos_closed
    FROM STG_SALESFORCE_LEADS
    WHERE SF_LEAD_SOURCE IN ('Inbound-Deel website','Inbound-Partnerships')
    AND SF_OPP_STAGE_NAME = 'Closed Won'
    group by 1
    order by 1 desc
),

whole_funnel_unioned AS(

select
    period,
    inbound_demos_booked as total,
    'attribution_demo_booked' as attribution_category,
    'inbound_demos_booked' as category
FROM inbound_demos_booked
UNION ALL
select
    period,
    inbound_demo_form_submissions,
    'attribution_demo_form_submissions',
    'inbound_demo_form_submissions'
from inbound_demo_form_submissions
UNION ALL
SELECT
    period,
    inbound_demos_completed,
    'attribution_demo_completed',
    'inbound_demos_completed'
FROM inbound_demos_completed
UNION ALL
SELECT
    period,
    inbound_demos_converted,
    'attribution_sqo',
    'inbound_demos_converted'
FROM inbound_demos_converted
UNION ALL
SELECT
    period,
    inbound_demos_closed,
    'attribution_closed_won',
    'inbound_demos_closed'
FROM inbound_demos_closed)

SELECT *
FROM whole_funnel_unioned