-- int_contract_movements.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with contracts as (
    select
        c.*,
        org.organization_id
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on teams.organization_id = org.organization_id
    where c.hris_profile_id is not null
),

int_shield_contracts as (
    select *
    from {{ ref('int_shield_contracts') }}
),

-- Ordering contracts based on activation_date that belong to the same hris_profile_id.
ordering_contracts as (
    select
        c.hris_profile_id, --common identifier
        c.organization_id,

        -- selecting all contracts that belong to each hris_profile_id.
        c.contract_id,
        iff(sa.contract_id is not null, concat('shielded ', c.contract_type_group), c.contract_type_group) as contract_type_group,
        iff(sa.contract_id is not null, 'shielded ic', c.contract_type_main) as contract_type_main,
        c.activated_at::date as activated_at,
        c.deactivated_at::date as deactivated_at,

        -- selecting the contracts that were activated after the above original (base starting point) contracts.
        lead(c.contract_id)
            over (partition by c.hris_profile_id order by c.activated_at, coalesce(c.deactivated_at, '9999-12-31')) as contract_id_next,
        lead(iff(sa.contract_id is not null, concat('shielded ', c.contract_type_group), c.contract_type_group))
            over (partition by c.hris_profile_id order by c.activated_at, coalesce(c.deactivated_at, '9999-12-31')) as contract_type_group_next,
        lead(iff(sa.contract_id is not null, 'shielded ic', c.contract_type_main))
            over (partition by c.hris_profile_id order by c.activated_at, coalesce(c.deactivated_at, '9999-12-31')) as contract_type_main_next,
        lead(c.activated_at::date)
            over (partition by c.hris_profile_id order by c.activated_at, coalesce(c.deactivated_at, '9999-12-31')) as activated_at_next,
        lead(c.deactivated_at::date)
            over (partition by c.hris_profile_id order by c.activated_at, coalesce(c.deactivated_at, '9999-12-31')) as deactivated_at_next,

        --calculating the days to activate the next contract
        datediff(day, c.deactivated_at::date, activated_at_next) as days_to_reactivate
    from contracts as c
        left join int_shield_contracts as sa
            on c.contract_id = sa.contract_id
    where
        c.contract_type_group is not null --excl. non-real contract types (agreements)
        and c.activated_at is not null -- excl. contracts that were never active
        and c.organization_id != '3536' -- excl. Deel
),


final as (
    select
        {{ dbt_utils.generate_surrogate_key(['oa.hris_profile_id', 'oa.contract_id', 'oa.contract_id_next']) }} as unique_key,
        oa.hris_profile_id,
        oa.organization_id,
        oa.contract_id,
        oa.contract_id_next,
        oa.contract_type_group,
        oa.contract_type_group_next,
        oa.contract_type_main,
        oa.contract_type_main_next,
        oa.activated_at,
        oa.activated_at_next,
        oa.deactivated_at,
        oa.deactivated_at_next,
        iff(ctr_old.old_contract_id is not null, true, false) as is_initiating_contract_of_transition_flow,
        iff(ctr_new.new_contract_id is not null, true, false) as is_created_through_contract_transition_flow,
        iff(oa.deactivated_at is null, null, datediff(day, oa.activated_at, oa.deactivated_at)) as active_duration,
        iff(oa.deactivated_at_next is null, null, datediff(day, oa.activated_at_next, oa.deactivated_at_next)) as active_duration_next,
        oa.days_to_reactivate,
        iff(abs(oa.days_to_reactivate) <= 90, true, false) as reactivation_is_within_abs90_days,
        iff(oa.activated_at_next < oa.deactivated_at::date, true, false) as is_activated_before_reactivation
    from ordering_contracts as oa
        -- official contract transition flow
        left join {{ ref('int_contract_transitions') }} as ctr_old
            on
                oa.contract_id = ctr_old.old_contract_id
                and ctr_old.transition_status != 'CANCELLED'
        left join {{ ref('int_contract_transitions') }} as ctr_new
            on oa.contract_id_next = ctr_new.new_contract_id

)

select *
from final

-- pipeline_error
qualify row_number() over (partition by unique_key order by activated_at) = 1
