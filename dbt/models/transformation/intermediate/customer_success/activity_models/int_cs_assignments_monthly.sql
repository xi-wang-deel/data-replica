-- int_cs_assignments_monthly.sql

{{ config(
    materialized = 'view',
    schema = 'customer_success',
    tags = ['daily']
) }}

with salesforce_accounts_monthly as ( -- bring in the salesforce account history table as a base
    select
        {{ dbt_utils.generate_surrogate_key(['date_trunc(month, partition_date)', 'organization_id', 'account_id', 'account_onboarding_manager_id', 'account_csm_id']) }} -- noqa
            as unique_key,
        date_trunc(month, partition_date) as date,
        organization_id,
        account_id,
        account_onboarding_manager_id,
        account_csm_id,
        count(*) as count_rows -- aggregate for a count of rows, this will be used to grab the most frequent assignment per month
    from {{ ref('int_salesforce_accounts_daily') }}
    where organization_id is not null
    group by all
),

account_monthly_assignment_count as ( -- label ors with multiple assignments in a single month - this will be used to exclude mixed assignments for comp reporting
    select
        date,
        organization_id,
        count(*) as count_assignments,
        count(*) > 1 as has_multiple_assignments
    from salesforce_accounts_monthly
    group by 1, 2
),

final as (
    select
        sam.unique_key,
        sam.date,
        sam.organization_id,
        sam.account_id,
        sam.account_onboarding_manager_id,
        sam.account_csm_id,
        sam.account_csm_id is not null as is_csm_assigned,
        sam.account_onboarding_manager_id is not null as is_obm_assigned,
        sam.count_rows,
        amac.has_multiple_assignments
    from salesforce_accounts_monthly as sam
        left join account_monthly_assignment_count as amac
            on
                sam.date = amac.date
                and sam.organization_id = amac.organization_id
    -- utilize a qualify to grab the most frequent combinations in a month
    qualify row_number() over (partition by sam.date, sam.account_id order by sam.count_rows desc) = 1 -- noqa
)

select *
from final
