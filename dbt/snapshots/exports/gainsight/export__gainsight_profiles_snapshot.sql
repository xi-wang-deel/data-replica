{% snapshot export__gainsight_profiles_snapshot %}

{{ config(
    tags = ['daily'],
    target_schema = 'export_gainsight',
    unique_key = 'profile_key',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true
    )
}}

with active_contract_stats as (
    select
        ca.client_id as profile_id,
        ca.organization_id,
        'client' as profile_type,
        ca.count_total_contracts_active,
        ca.count_eor_contracts_active,
        ca.count_milestone_contracts_active,
        ca.count_fixed_contracts_active,
        ca.count_payg_contracts_active,
        ca.count_active_shielded_contracts as count_shielded_contracts_active
    from {{ ref('fact_client_activity') }} ca
    where
        to_char(ca.day, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and ca.is_month_last_day_or_now = 1
),

users as ( -- keeping legacy code from vitally - need to revisit our internal mapping tables
    select
        p.profile_id,
        p.profile_type,
        ifnull(m.organization_id, p.last_organization_id) as organization_id,
        p.name
    from
        {{ ref('dim_profile') }} p
        left join {{ ref('base_profile_organization_mapping') }} m
            on p.profile_id = m.profile_id
            and p.profile_type = m.profile_type
    where p.profile_type = 'client'
),

final as (
    select
        {{ dbt_utils.surrogate_key(['u.profile_id','u.organization_id','u.profile_type']) }} as profile_key,
        u.profile_id,
        u.profile_type,
        u.organization_id,
        u.name as profile_name,
        acs.count_total_contracts_active,
        acs.count_eor_contracts_active,
        acs.count_milestone_contracts_active,
        acs.count_fixed_contracts_active,
        acs.count_payg_contracts_active,
        acs.count_shielded_contracts_active
    from
        users u
        left join {{ ref('dim_organization') }} org
            on org.organization_id = u.organization_id
        left join active_contract_stats acs
            on acs.profile_id = u.profile_id
            and acs.profile_type = u.profile_type
            and acs.organization_id = u.organization_id
    where u.organization_id is not null

)

select *
from final

{% endsnapshot %}
