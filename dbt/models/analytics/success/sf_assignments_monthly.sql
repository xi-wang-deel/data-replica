{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "success",
    tags = ["salesforce", "success"]
) }}

with count_per_rec as (
    -- this section will group by all distinguishing fields, and count the number of rows
    -- using qualify, we isolate the row with the highest frequency within the a given month's records
    select
        date_trunc(month, date) as month,
        organization_id,
        account_id,
        account_owner_id,
        account_manager_id,
        sdr_owner_id,
        ex_owner_id,
        obm_id,
        onboarding_status,
        csm_id,
        cs_tier,
        company_size,
        stage,
        count(*) as count_rows
    from
        transformation.dbt_salesforce.sf_assignment_history
    group by 1,2,3,4,5,6,7,8,9,10,11,12,13
    qualify row_number() over (partition by month,organization_id order by count_rows desc) = 1
)

select
    month,
    organization_id,
    account_id,
    account_owner_id,
    account_manager_id,
    sdr_owner_id,
    ex_owner_id,
    obm_id,
    onboarding_status,
    csm_id,
    cs_tier,
    company_size,
    stage
from count_per_rec
order by 2, 1