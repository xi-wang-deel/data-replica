{{ config(
    materialized = "table",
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
        {{ ref('sf_assignments_daily') }}
    group by 1,2,3,4,5,6,7,8,9,10,11,12,13
    qualify row_number() over (partition by month,organization_id order by count_rows desc) = 1
),

first_account_owner as (
    -- this CTE will pull the first record we have records for an account owner - CS will use first assigned AE for this value
    select
        month,
        organization_id,
        account_id,
        account_owner_id
    from
        monthly_records
    where account_owner_id is not null
    qualify row_number() over (partition by organization_id order by month) = 1
),

am_assignment_date as (
    select
        organization_id,
        account_id,
        account_manager_id,
        min(month) as month
    from
        monthly_records
    group by 1,2,3
),

sdr_assignment_date as (
    select
        organization_id,
        account_id,
        sdr_owner_id,
        min(month) as month
    from
        monthly_records
    group by 1,2,3
),

ex_assignment_date as (
    select
        organization_id,
        account_id,
        ex_owner_id,
        min(month) as month
    from
        monthly_records
    group by 1,2,3
),

csm_assignment_date as (
    select
        organization_id,
        account_id,
        csm_id,
        min(month) as month
    from
        monthly_records
    group by 1,2,3
),

obm_assignment_date as (
    select
        organization_id,
        account_id,
        obm_id,
        min(month) as month
    from
        monthly_records
    group by 1,2,3
)

select
    mr.month,
    mr.organization_id,
    mr.account_id,
    fao.account_owner_id,
    ssu_ao.user_name as account_owner_name,
    fao.month as account_owner_start,
    mr.account_manager_id,
    ssu_am.user_name as account_manager_name,
    aad.month as account_manager_start,
    mr.sdr_owner_id,
    ssu_sdr.user_name as sdr_name,
    sad.month as sdr_owner_start,
    mr.ex_owner_id,
    ssu_ex.user_name as ex_owner_name,
    ead.month as ex_owner_start,
    mr.obm_id,
    ssu_obm.user_name as obm_name,
    ssu_obm.user_email as obm_email, -- needed for linking to external sources (vitally)
    oad.month as obm_start,
    mr.onboarding_status,
    mr.csm_id,
    ssu_csm.user_name as csm_name,
    ssu_csm.user_email as csm_email, -- needed for linking to external sources (vitally)
    cad.month as csm_start,
    mr.cs_tier,
    mr.company_size,
    mr.stage
from monthly_records mr
    left join first_account_owner fao
        on fao.account_id = mr.account_id
    left join am_assignment_date aad
        on aad.account_manager_id = mr.account_manager_id
        and aad.account_id = mr.account_id
    left join sdr_assignment_date sad
        on sad.sdr_owner_id = mr.sdr_owner_id
        and sad.account_id = mr.account_id
    left join ex_assignment_date ead
        on ead.ex_owner_id = mr.ex_owner_id
        and ead.account_id = mr.account_id
    left join csm_assignment_date cad
        on cad.csm_id = mr.csm_id
        and cad.account_id = mr.account_id
    left join obm_assignment_date oad
        on oad.obm_id = mr.obm_id
        and oad.account_id = mr.account_id
    left join {{ ref('active_salesforce_users') }} ssu_ao
        on ssu_ao.user_id = fao.account_owner_id
    left join {{ ref('active_salesforce_users') }} ssu_am
        on ssu_am.user_id = aad.account_manager_id
    left join {{ ref('active_salesforce_users') }} ssu_sdr
        on ssu_sdr.user_id = sad.sdr_owner_id
    left join {{ ref('active_salesforce_users') }} ssu_ex
        on ssu_ex.user_id = ead.ex_owner_id
    left join {{ ref('active_salesforce_users') }} ssu_csm
        on ssu_csm.user_id = cad.csm_id
    left join {{ ref('active_salesforce_users') }} ssu_obm
        on ssu_obm.user_id = oad.obm_id
order by 2, 1