{{ config(
    materialized = 'incremental',
    schema = 'success',
    unique_key = 'sf_assignment_monthly_id',
    tags = ['daily', 'adhoc']
) }}

with monthly_records as ( -- group data by month and utilize count_rows field to find most frequent combination of records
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
    from {{ ref('sf_assignments_daily') }}

    {% if is_incremental() %}
      where date_trunc(month, date) >= (select max(month) from {{ this }})
    {% endif %}

    group by 1,2,3,4,5,6,7,8,9,10,11,12,13
    qualify row_number() over (partition by month, account_id order by count_rows desc) = 1
)

select
    {{ dbt_utils.surrogate_key(['month', 'account_id']) }} as sf_assignment_monthly_id,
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
from monthly_records
