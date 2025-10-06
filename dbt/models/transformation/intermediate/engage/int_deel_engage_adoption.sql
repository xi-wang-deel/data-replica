-- int_deel_engage_adoption

{{ config(
    materialized = 'table',
    schema = 'engage',
    unique_key = 'organization_id',
    tags = ['daily', 'engage']
) }}


with first_assignments as (
    select
        organization_id,
        hris_organization_user_id,
        min(created_at) as first_assignment_time
    from {{ ref('int_deel_engage_assignments') }}
    group by 1, 2


),

joined_with_workers as (
    select
        fa.organization_id,
        fa.hris_organization_user_id,
        fa.first_assignment_time,
        r.total_active_worker_users_count,
        ceil(0.3 * r.total_active_worker_users_count) as adoption_threshold
    from first_assignments as fa
        inner join {{ ref('int_organization_engage_daily') }} as r
            on
                fa.organization_id = r.organization_id
                and date(fa.first_assignment_time) = r.reporting_date

),

base as (
    select
        organization_id,
        hris_organization_user_id,
        first_assignment_time,
        total_active_worker_users_count,
        adoption_threshold,
        row_number() over (partition by organization_id order by first_assignment_time) as assignment_rank
    from joined_with_workers
    qualify assignment_rank = adoption_threshold

),

final as (

    select
        organization_id,
        first_assignment_time as adopted_date,
        assignment_rank as workers_when_adopted,
        total_active_worker_users_count
    from base
    qualify row_number() over (partition by organization_id order by first_assignment_time asc) = 1  --- take the first adoption

)

select *
from final
