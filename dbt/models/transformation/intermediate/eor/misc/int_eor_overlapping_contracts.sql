-- int_eor_overlapping_contracts.sql

{{ config(
    materialized = "view",
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with snap_sample as (

    select
        contract_id,
        contract_oid,
        status,
        country,
        effective_date,
        dbt_updated_at
    from {{ ref('contract_snapshot') }}
    where contract_type = 'eor'

),

-- Obtain each contract's first and last snapshot timestamps while in-progress
first_in_progress as (

    select
        contract_oid,
        min(dbt_updated_at) as min_in_progress,
        max(dbt_updated_at) as max_in_progress
    from snap_sample
    where status = 'in_progress'
    group by 1

),

-- Obtain each contract's last snapshot timestamp wherein status changed from in_progress to something else
first_out_of_progress as (

    select
        snap.contract_oid,
        min(snap.dbt_updated_at) as min_out_of_progress,
        min_by(snap.status, snap.dbt_updated_at) as out_status
    from snap_sample as snap
        left join first_in_progress as fip
            on snap.contract_oid = fip.contract_oid
    where
        snap.dbt_updated_at >= fip.max_in_progress
        and snap.status != 'in_progress'
    group by 1

),

-- Window functions to obtain each employee's next contract snapshot
windows as (
    select
        c.employee_profile_id,
        snap.*,
        fip.min_in_progress,
        lead(snap.contract_id) over (partition by c.employee_profile_id order by snap.dbt_updated_at) as second_contract_id,
        lead(snap.contract_oid) over (partition by c.employee_profile_id order by snap.dbt_updated_at) as second_contract_oid,
        lead(snap.status) over (partition by c.employee_profile_id order by snap.dbt_updated_at) as second_status,
        lead(snap.country) over (partition by c.employee_profile_id order by snap.dbt_updated_at) as second_country,
        lead(snap.effective_date) over (partition by c.employee_profile_id order by snap.dbt_updated_at) as second_effective_date,
        lead(snap.dbt_updated_at) over (partition by c.employee_profile_id order by snap.dbt_updated_at) as second_dbt_updated_at,
        lead(fip.min_in_progress) over (partition by c.employee_profile_id order by snap.dbt_updated_at) as second_min_in_progress
    from snap_sample as snap
        left join first_in_progress as fip
            on snap.contract_oid = fip.contract_oid
        left join {{ ref('int_eor_contracts') }} as c
            on snap.contract_oid = c.contract_oid
    where
        snap.dbt_updated_at >= fip.min_in_progress
        and c.employee_profile_id is not null
),

final as (
    select
        w.employee_profile_id,
        w.contract_id as first_contract_id,
        w.contract_oid as first_contract_oid,
        w.country as first_contract_country,
        teams.hrx_country_owners as first_contract_hrx_owners,
        w.second_contract_id,
        w.second_contract_oid,
        w.second_country as second_contract_country,
        second_teams.hrx_country_owners as second_contract_hrx_owners,
        array_to_string(array_distinct(array_cat(split(first_contract_hrx_owners, ', '), split(second_contract_hrx_owners, ', '))), ', ')
            as all_hrx_owners,
        w.effective_date as first_contract_start_at,
        w.second_effective_date as second_contract_start_at,
        w.min_in_progress as first_contract_in_progress_at,
        w.second_min_in_progress as second_contract_in_progress_at,
        fop.min_out_of_progress as first_contract_out_of_progress_at,
        fop.out_status as first_contract_resolution_status,
        second_fop.min_out_of_progress as second_contract_out_of_progress_at,
        second_fop.out_status as second_contract_resolution_status,
        array_min([c.termination_requested_at, second_c.termination_requested_at])::timestamp as soonest_termination_requested_at,
        array_min([c.contract_anticipated_or_realized_end_date, second_c.contract_anticipated_or_realized_end_date])::timestamp
            as soonest_contract_end_at,
        c.termination_requested_at as first_contract_termination_requested_at,
        c.contract_anticipated_or_realized_end_date as first_contract_end_at,
        second_c.termination_requested_at as second_contract_termination_requested_at,
        second_c.contract_anticipated_or_realized_end_date as second_contract_end_at,
        first_contract_resolution_status is not null or second_contract_resolution_status is not null as is_resolved,
        iff(
            is_resolved,
            array_min([soonest_termination_requested_at, first_contract_out_of_progress_at, second_contract_out_of_progress_at])::timestamp,
            null
        )
            as resolved_at,
        datediff(day, second_contract_in_progress_at, soonest_termination_requested_at) as days_to_resolution_via_termination,
        datediff(day, second_contract_in_progress_at, resolved_at) as days_to_resolution,
        soonest_termination_requested_at is not null as is_termination_in_progress_or_completed,
        array_max([first_contract_start_at, second_contract_start_at])::timestamp
        < array_min([soonest_contract_end_at, first_contract_out_of_progress_at, second_contract_out_of_progress_at, '2100-01-01'])::timestamp
            as is_true_overlap
    from windows as w
        left join {{ ref('int_eor_contracts') }} as c
            on w.contract_oid = c.contract_oid
        left join {{ ref('int_eor_contracts') }} as second_c
            on w.second_contract_oid = second_c.contract_oid
        left join first_out_of_progress as fop
            on w.contract_oid = fop.contract_oid
        left join first_out_of_progress as second_fop
            on w.second_contract_oid = second_fop.contract_oid
        left join {{ ref('stg_google_sheets_deel__master_country_teams') }} as teams
            on w.country = teams.country_code
        left join {{ ref('stg_google_sheets_deel__master_country_teams') }} as second_teams
            on w.second_country = second_teams.country_code
    where
        w.status = 'in_progress'
        and w.second_status = 'in_progress'
        and w.contract_oid != w.second_contract_oid
    qualify row_number() over (partition by array_sort(array_construct(w.contract_oid, w.second_contract_oid)) order by w.dbt_updated_at) = 1
)

select
    -- IDs
    employee_profile_id,
    first_contract_id,
    first_contract_oid,
    second_contract_id,
    second_contract_oid,

    -- Strings
    first_contract_country,
    second_contract_country,
    first_contract_hrx_owners,
    second_contract_hrx_owners,
    all_hrx_owners,
    first_contract_resolution_status,
    second_contract_resolution_status,

    -- Numerics
    days_to_resolution_via_termination,
    days_to_resolution,

    -- Booleans
    is_resolved,
    is_termination_in_progress_or_completed,
    is_true_overlap,

    --Timestamps
    resolved_at,
    first_contract_in_progress_at,
    second_contract_in_progress_at,
    first_contract_start_at,
    second_contract_start_at,
    first_contract_out_of_progress_at,
    second_contract_out_of_progress_at,
    soonest_termination_requested_at,
    soonest_contract_end_at,
    first_contract_termination_requested_at,
    first_contract_end_at,
    second_contract_termination_requested_at,
    second_contract_end_at

from final
