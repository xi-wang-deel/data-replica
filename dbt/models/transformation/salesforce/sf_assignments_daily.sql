{{ config(
    materialized = 'incremental',
    schema = 'salesforce',
    unique_key = 'sf_assignment_daily_id',
    tags = ['daily', 'adhoc']
  )
}}

select
    {{ dbt_utils.surrogate_key(['d.date', 'a.account_id']) }} as sf_assignment_daily_id,
    d.date as date,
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
    left join {{ ref('stg_salesforce__accounts') }} ao
        on a.account_id = ao.sf_account_id
    left join {{ ref('dim_date') }} d
        on d.date >= a.dbt_valid_from
        and d.date <= coalesce(a.dbt_valid_to, current_date)
where
    d.date is not null
    and a.is_deleted = false
    and a.account_id is not null

    {% if is_incremental() %}
      and d.date >= (select max(date) from {{ this }})
    {% endif %}

qualify row_number() over (partition by a.account_id, d.date order by a.dbt_valid_to nulls first) = 1 -- use qualify to remove any duplicates in a given day
