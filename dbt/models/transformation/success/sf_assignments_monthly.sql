{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'sf_assignment_monthly_id',
    tags = ['daily']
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
    qualify row_number() over (partition by month, account_id order by count_rows desc) = 1 -- partition by month and organization, order by count of rows, and only grab the most frequent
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
    qualify row_number() over (partition by account_id order by month) = 1
)

select
    {{ dbt_utils.surrogate_key(['mr.month', 'mr.account_id']) }} as sf_assignment_monthly_id,
    mr.month,
    mr.organization_id,
    mr.account_id,
    fao.account_owner_id, -- pulls from CTE 'first_account_owner' - meaning this is the first account owner assigned to the account
    mr.account_manager_id,
    mr.sdr_owner_id,
    mr.ex_owner_id,
    mr.obm_id,
    mr.onboarding_status,
    mr.csm_id,
    mr.cs_tier,
    mr.company_size,
    mr.stage
from monthly_records mr
    left join first_account_owner fao
        on fao.account_id = mr.account_id
