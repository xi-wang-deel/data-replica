{{ config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

with inp_per_opp as (
    select OPPORTUNITY_ID,
           STAGE_NAME,
           DBT_VALID_FROM,
           DBT_VALID_TO,
           datediff('days', DBT_VALID_FROM, DBT_VALID_TO) as diff
    from   TRANSFORMATION.DBT_SALESFORCE.SF_OPPORTUNITIES_SNAPSHOT

    where  STAGE_NAME not in ('Closed Lost', 'Closed Won')
    order by OPPORTUNITY_ID, DBT_VALID_FROM
)
select OPPORTUNITY_ID,
       STAGE_NAME,
       min(DBT_VALID_FROM) as first_stage_date,
       sum(diff) as days_in_stage
from inp_per_opp
group by OPPORTUNITY_ID, STAGE_NAME
order by OPPORTUNITY_ID,first_stage_date