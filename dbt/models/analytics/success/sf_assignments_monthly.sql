{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "success",
    tags = ["salesforce", "success"]
) }}

with monthly_records as (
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
        {{ ref('sf_assignment_history') }}
    group by 1,2,3,4,5,6,7,8,9,10,11,12,13
    qualify row_number() over (partition by month,organization_id order by count_rows desc) = 1
)

select
    mr.month,
    mr.organization_id,
    mr.account_id,
    mr.account_owner_id,
    ssu_ao.user_name as account_owner_name,
    mr.account_manager_id,
    ssu_am.user_name as account_manager_name,
    mr.sdr_owner_id,
    ssu_sdr.user_name as sdr_name,
    mr.ex_owner_id,
    ssu_ex.user_name as ex_owner_name,
    mr.obm_id,
    ssu_obm.user_name as obm_name,
    mr.onboarding_status,
    mr.csm_id,
    ssu_csm.user_name as csm_name,
    mr.cs_tier,
    mr.company_size,
    mr.stage
from monthly_records mr
    left join {{ ref('active_salesforce_users') }} ssu_ao
        on ssu_ao.user_id = mr.account_owner_id
    left join {{ ref('active_salesforce_users') }} ssu_am
        on ssu_am.user_id = mr.account_manager_id
    left join {{ ref('active_salesforce_users') }} ssu_sdr
        on ssu_sdr.user_id = mr.sdr_owner_id
    left join {{ ref('active_salesforce_users') }} ssu_ex
        on ssu_ex.user_id = mr.ex_owner_id
    left join {{ ref('active_salesforce_users') }} ssu_csm
        on ssu_csm.user_id = mr.csm_id
    left join {{ ref('active_salesforce_users') }} ssu_obm
        on ssu_obm.user_id = mr.obm_id
order by 2, 1