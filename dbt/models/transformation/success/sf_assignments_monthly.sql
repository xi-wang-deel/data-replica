{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'sf_assignment_monthly_id',
    tags = ['hourly', 'success']
) }}

-- Description:
-- This table is designed to track changes in the salesforce accounts snapshot by month. We take the most frequent combination of records in a given month.
-- The purpose of this table is to attribute account values and assignments to historical dates. We can use the monthly aggregation to join to our churn metrics

with monthly_records as (
    select
        date_trunc(month, date) as month, -- group date by month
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
        count(*) as count_rows -- count rows per combination
    from
        {{ ref('sf_assignments_daily') }}
    group by 1,2,3,4,5,6,7,8,9,10,11,12,13 -- group by all fields and count rows per combination of all dimensions
    qualify row_number() over (partition by month,organization_id order by count_rows desc) = 1 -- partition by month and organization, order by count of rows, and only grab the most frequent
),

first_account_owner as ( -- this CTE will pull the first record we have records for an account owner - CS will use FIRST ASSIGNED AE for the account owner value
    select
        month,
        organization_id,
        account_id,
        account_owner_id
    from
        monthly_records
    where account_owner_id is not null
    qualify row_number() over (partition by organization_id order by month) = 1
)

select
    {{ dbt_utils.surrogate_key(['mr.month', 'mr.organization_id']) }} as sf_assignment_monthly_id,
    mr.month,
    mr.organization_id,
    mr.account_id,
    fao.account_owner_id, -- pulls from CTE 'first_account_owner' - meaning this is the first account owner assigned to the accountZ
    ssu_ao.user_name as account_owner_name,
    mr.account_manager_id,
    ssu_am.user_name as account_manager_name,
    mr.sdr_owner_id,
    ssu_sdr.user_name as sdr_name,
    mr.ex_owner_id,
    ssu_ex.user_name as ex_owner_name,
    mr.obm_id,
    ssu_obm.user_name as obm_name,
    ssu_obm.user_email as obm_email, -- needed for linking to external sources (vitally)
    mr.onboarding_status,
    mr.csm_id,
    ssu_csm.user_name as csm_name,
    ssu_csm.user_email as csm_email, -- needed for linking to external sources (vitally)
    mr.cs_tier,
    mr.company_size,
    mr.stage
from monthly_records mr
    left join first_account_owner fao
        on fao.account_id = mr.account_id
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