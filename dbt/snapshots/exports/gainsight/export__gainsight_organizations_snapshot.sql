{% snapshot export__gainsight_organizations_snapshot %}

{{ config(
    tags = ['daily'],
    target_schema = 'export_gainsight',
    unique_key = 'organization_id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true
  )
}}

with organizations as (
    select
           organization_id,
           'https://admin.deel.network/organizations/' || organization_id || '/overview' as admin_link,
           name as organization_name
    from {{ ref('dim_organization') }}
),

clients_stats as (
    select
        organization_id,
        sum(count_total_contracts_active) as count_total_contracts_active,
        sum(count_eor_contracts_active) as count_eor_contracts_active,
        sum(count_milestone_contracts_active) as count_milestone_contracts_active,
        sum(count_fixed_contracts_active) as count_fixed_contracts_active,
        sum(count_payg_contracts_active) as count_payg_contracts_active,
        sum(count_active_shielded_contracts) as count_shielded_contracts_active
    from {{ ref('fact_client_activity') }}
    where
        to_char(day, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and is_month_last_day_or_now = 1
    group by 1
),

final as (
    select
           o.organization_id,
           o.admin_link,
           o.organization_name,
           cs.count_total_contracts_active,
           cs.count_eor_contracts_active,
           cs.count_milestone_contracts_active,
           cs.count_fixed_contracts_active,
           cs.count_payg_contracts_active,
           cs.count_shielded_contracts_active
    from
        organizations as o
        left join clients_stats as cs
            on cs.organization_id = o.organization_id
)

select *
from final

{% endsnapshot %}
