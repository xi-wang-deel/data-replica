{{ config(
    materialized = 'table',
    schema = 'salesforce',
    unique_key = 'sf_assignment_daily_id',
    tags = ['daily']
  )
}}

-- Description:
-- This table is designed to track changes in the salesforce accounts snapshot by day.
-- The purpose of this table is to attribute account values and assignments to historical dates.

select
    {{ dbt_utils.surrogate_key(['coalesce(d.date,dd.date)', 'a.account_id']) }} as sf_assignment_daily_id,
    coalesce(d.date,dd.date) as date,
    ao.organization_id,
    a.account_id,
    a.owner_id as account_owner_id,
    a.am_account_owner_c as account_manager_id,
    a.sdr_owner_user_c as sdr_owner_id,
    a.ex_owner_c as ex_owner_id,
    a.onboarding_manager_account_owner_c as obm_id,
    a.onboarding_status_c as onboarding_status,
    a.user_c as csm_id,
    a.cs_customer_tier_c as cs_tier,
    a.company_size_c as company_size,
    a.stage_c as stage,
    a.dbt_valid_from,
    a.dbt_valid_to
from
    {{ ref('sf_accounts_snapshot') }} a
    left join {{ active_snapshot('salesforce_accounts_snapshot') }} ao
        on a.account_id = ao.sf_account_id
    left join {{ ref('dim_date') }} d
        on d.date >= a.dbt_valid_from
        and d.date < a.dbt_valid_to -- this will not include any null dbt_valid_to
    left join {{ ref('dim_date') }} dd -- create a second join solely for the current date
        on a.dbt_valid_to is null
        and dd.date = current_date
where coalesce(d.date,dd.date) is not null
    and a.is_deleted = false -- remove salesforce records with is_deleted = true
    and a.account_id is not null
qualify row_number() over (partition by a.account_id, coalesce(d.date,dd.date) order by a.dbt_valid_to nulls first) = 1 -- use qualify to remove any duplicate for the current date
