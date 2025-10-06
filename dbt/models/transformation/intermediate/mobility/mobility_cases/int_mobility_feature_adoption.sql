-- int_mobility_feature_adoption

{{ 
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'mobility',
    tags = ['daily', 'mobility']
  ) 
}}

with feature_events as (
    select
        lower(resource || '_' || action) as event_name,
        created_at::date as reporting_date,
        process_id,
        count(distinct activity_event_id) as event_count
    from {{ ref('int_mobility_activity_events') }}
    group by
        reporting_date,
        event_name,
        process_id
),

distinct_features as (
    select distinct event_name
    from feature_events
),

dates as (
    select date
    from {{ ref('int_date') }}
    where date >= '2025-01-01' and date < dateadd(day, 1, current_date)
),

case_status as (
    select
        p.process_id,
        p.case_id,
        c.created_at::date as created_date,
        c.closed_at::date as closed_date
    from {{ ref('stg_deel_mobility__processes') }} as p
        inner join {{ ref('stg_deel_mobility__cases') }} as c
            on p.case_id = c.case_id
),

cross_join as (
    select
        d.date,
        f.event_name
    from distinct_features as f
        cross join dates as d
),

first_adoption_date as (
    select
        process_id,
        event_name,
        min(reporting_date) as first_adoption_date
    from feature_events
    where event_count > 0
    group by process_id, event_name
),

joined as (
    select
        cj.event_name,
        cj.date as reporting_date,
        c.process_id,
        c.case_id,
        iff(c.case_id is not null and c.closed_date is null or c.closed_date > cj.date, true, false) as is_active_case_on_date,
        coalesce(f.event_count, 0) as event_count,
        fad.first_adoption_date

    from cross_join as cj

        left join case_status as c
            on
                cj.date >= c.created_date
                and (c.closed_date is null or cj.date <= c.closed_date)
        left join feature_events as f
            on
                cj.event_name = f.event_name
                and cj.date = f.reporting_date
                and c.process_id = f.process_id
        left join first_adoption_date as fad
            on
                c.process_id = fad.process_id
                and cj.event_name = fad.event_name
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['event_name', 'reporting_date', 'process_id']) }} as unique_key,
        reporting_date,
        event_name,
        process_id,
        case_id,
        is_active_case_on_date,
        event_count,
        iff(reporting_date >= first_adoption_date, 1, 0) as adoption_status,
        first_adoption_date,
        iff(first_adoption_date is not null, 1, 0) as overall_adoption_status
    from joined
)

select * from final
